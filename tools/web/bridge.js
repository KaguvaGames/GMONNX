/* GMONNX for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js or the C++ sources, not GMONNX.js.
 *
 * - GameMaker's functions pass numbers, strings and ArrayBuffers (buffer_get_address). Numbers go straight in, strings and
 *   buffers are copied into WebAssembly's memory and results out of it.
 * - The models run in onnxruntime-web (onnx/web/, fetched with the first model), in a worker: the game goes on.
 * - A model that asks for the graphics card gets another build of it, with WebGPU, fetched only then. What doesn't work there
 *   goes to the processor, also later on when the browser loses the graphics card.
 * - The C++ asks for work to be done (gox_web_wake), pump() does it and tells the C++.
 */
var GMONNX_wasm = (function () {
    'use strict';
    var RET = 8192; // bytes copied back for a returned struct
    var E = null, u8 = null, dv = null, error = '';
    var args = 0, argsSize = 0, ret = 0, text = 0, textSize = 0;
    var queued = []; // [ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    function put(b) { var p = E.malloc(Math.max(1, b.length)); mem().set(b, p); return p; }
    function putText(s) { var b = enc.encode(s), p = E.malloc(b.length + 1); mem().set(b, p); u8[p + b.length] = 0; return p; }
    function i32(p) { mem(); return dv.getInt32(p, true); }
    function set32(p, v) { mem(); dv.setInt32(p, v, true); }
    function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }

    // The folder this file is in (GameMaker's html5game folder): the included files are beside it
    var folder = (function () {
        var d = document, src = d.currentScript && d.currentScript.src;
        if (!src) { var all = d.getElementsByTagName('script'); for (var i = 0; i < all.length; i++) if (/GMONNX\.js/.test(all[i].src)) src = all[i].src; }
        return src ? src.replace(/[?#].*$/, '').replace(/[^\/]*$/, '') : new URL('html5game/', d.baseURI).href;
    })();

    // ---- ONNX Runtime ---------------------------------------------------------------------------------------------
    // Its own copy is in onnx/web/. A page that has one already (window.ort, for example from GMPiper) shares it
    var library = null;
    function script(url) {
        return new Promise(function (done, failed) {
            var s = document.createElement('script');
            s.src = url;
            s.onload = function () { if (window.ort) done(window.ort); else failed(new Error('onnxruntime-web did not start')); };
            s.onerror = function () { s.remove(); failed(new Error('onnx/web/ort.wasm.min.js could not be loaded (tools/fetch_onnxruntime.py web)')); };
            document.head.appendChild(s);
        });
    }
    function ort() {
        if (library) return library;
        function setup(where) {
            return function (o) {
                o.env.wasm.wasmPaths = folder + where;
                o.env.wasm.proxy = true; // in a worker: the game goes on
                o.env.wasm.numThreads = threads();
                o.env.logLevel = 'error';
                return o;
            };
        }
        if (window.ort && window.ort.InferenceSession) library = Promise.resolve(window.ort);
        else library = script(folder + 'onnx/web/ort.wasm.min.js').then(setup('onnx/web/'), function (e) {
            return script(folder + 'piper/web/ort.wasm.min.js').then(setup('piper/web/'), function () { library = null; throw e; });
        });
        return library;
    }
    // The build with WebGPU is another copy with another worker. window.ort stays what it was: the processor's copy, or GMPiper's
    var gpuLibrary = null, gpuLost = '';
    function gpuOrt() {
        if (gpuLibrary) return gpuLibrary;
        gpuLibrary = new Promise(function (done, failed) {
            var s = document.createElement('script'), before = window.ort;
            s.src = folder + 'onnx/web/ort.webgpu.min.js';
            // onload comes right after the script has run: no other script can be between them
            s.onload = function () {
                var o = window.ort;
                if (o === before || !o) { failed(new Error('onnxruntime-web with WebGPU did not start')); return; }
                window.ort = before;
                o.env.wasm.wasmPaths = folder + 'onnx/web/';
                o.env.wasm.proxy = true;
                o.env.wasm.numThreads = threads();
                o.env.logLevel = 'error';
                o.env.webgpu.powerPreference = 'high-performance'; // Windows' browsers don't listen to it yet
                done(o);
            };
            s.onerror = function () { s.remove(); gpuLibrary = null; failed(new Error('onnx/web/ort.webgpu.min.js could not be loaded (tools/fetch_onnxruntime.py webgpu)')); };
            before = window.ort;
            document.head.appendChild(s);
        });
        return gpuLibrary;
    }
    // That build does one thing at a time: a second model that loads meanwhile, for example, is refused
    var gpuTurn = Promise.resolve();
    function inTurn(f) {
        var p = gpuTurn.then(f);
        gpuTurn = p.catch(function () { });
        return p;
    }
    // '' or why there is no graphics card to use. Asked before anything is downloaded
    async function gpuProblem() {
        if (gpuLost) return gpuLost;
        if (!navigator.gpu) return 'this browser has no WebGPU';
        var a = await navigator.gpu.requestAdapter({ powerPreference: 'high-performance' }).catch(function () { return null; });
        if (!a) return 'this browser gives no graphics card to WebGPU';
        if (a.isFallbackAdapter || a.info && a.info.isFallbackAdapter) return 'WebGPU would run on the processor here, which is slower';
        return '';
    }
    // Threads need a page with the COOP and COEP headers, which game portals don't send
    function threads() { return self.crossOriginIsolated ? Math.min(4, Math.max(1, (navigator.hardwareConcurrency || 2) >> 1)) : 1; }

    // ---- sessions -------------------------------------------------------------------------------------------------
    var OK = 0, NOT_FOUND = -3, LOAD_FAILED = -4, MISSING = -5, RUN_FAILED = -7;
    var TYPES = { float32: 1, uint8: 2, int8: 3, uint16: 4, int16: 5, int32: 6, int64: 7, bool: 9, float16: 10, float64: 11, uint32: 12, uint64: 13 };
    var NAMES = {}, ARRAYS = { 1: Float32Array, 2: Uint8Array, 3: Int8Array, 4: Uint16Array, 5: Int16Array, 6: Int32Array, 7: BigInt64Array, 9: Uint8Array, 10: Uint16Array, 11: Float64Array,
        12: Uint32Array, 13: BigUint64Array };
    for (var t in TYPES) NAMES[TYPES[t]] = t;
    var sessions = {}; // number -> { model, busy, again, closed }

    function wake(id) {
        if (!sessions[id]) sessions[id] = { model: null, busy: false, again: false, closed: false };
        setTimeout(function () { pump(id); }, 0);
    }
    async function pump(id) {
        var s = sessions[id];
        if (!s || E === null) return;
        s.again = true;
        if (s.busy) return;
        s.busy = true;
        while (s.again && !s.closed) {
            s.again = false;
            for (var kind; !s.closed && (kind = E.gox_web_next(id)) !== 0;) {
                if (kind === 1) await load(id, s); else await run(id, s);
            }
        }
        s.busy = false;
        if (s.closed) release(id, s);
    }
    function release(id, s) {
        if (sessions[id] === s) delete sessions[id];
        if (s.model) free(s.model, s.gpu);
        s.model = null;
    }
    function info(n, f) { // f(pointer) fills n numbers of 4 bytes
        var p = E.malloc(4 * n);
        f(p);
        mem();
        var out = [];
        for (var i = 0; i < n; i++) out.push(dv.getInt32(p + 4 * i, true));
        E.free(p);
        return out;
    }
    function tell(text, f) { var p = putText(text); f(p); E.free(p); }

    async function load(id, s) {
        var start = clock(), status = LOAD_FAILED, report = '', why = '';
        try {
            var q = info(7, function (p) { E.gox_web_load_info(id, p); }), path = string(q[0]), bytes = null, fixed = {}, o;
            for (var i = 0; i < q[4]; i++) { var d = info(2, function (p) { E.gox_web_dimension(id, i, p); }); fixed[string(d[0])] = d[1]; }
            if (q[1]) bytes = mem().slice(q[1], q[1] + q[2]);
            else {
                status = NOT_FOUND;
                var url = /^(https?:|blob:|data:)/.test(path) ? path : folder + path.replace(/^\/+/, '');
                var r = await fetch(url).catch(function () { return null; });
                if (!r || !r.ok) throw new Error(path + ' was not found' + (r ? ' (' + r.status + ')' : ''));
                bytes = new Uint8Array(await r.arrayBuffer());
            }
            var about = describe(bytes), m = null, fallback = '';
            s.fixed = q[4] ? fixed : null;
            s.source = null;
            if (q[5]) {
                fallback = await gpuProblem();
                var copy = bytes.slice(); // the first one goes to the worker
                if (!fallback) try { o = await gpuOrt(); m = await inTurn(function () { return create(o, 'webgpu', copy, s.fixed); }); }
                catch (e) { fallback = reason(e); }
                if (fallback && !q[6]) { status = LOAD_FAILED; throw new Error(fallback); }
                // for the day when the graphics card is gone. A file can be fetched again, the browser keeps it
                if (m) s.source = q[1] ? function () { return Promise.resolve(bytes.slice()); } : function () { return fetch(url).then(function (r) { return r.arrayBuffer(); }).then(function (b) { return new Uint8Array(b); }); };
            }
            if (!m) {
                status = MISSING;
                o = await ort();
                status = LOAD_FAILED;
                m = await create(o, 'wasm', bytes, s.fixed);
            }
            s.model = m;
            s.gpu = s.source !== null;
            var took = clock() - start, warm = 0;
            if (q[3] && !s.closed) warm = await (s.gpu ? inTurn(function () { return zeros(o, m); }) : zeros(o, m));
            var lines = [['model', about.producer, about.graph, about.text, about.version, took, warm, o.env.wasm.numThreads || 1, s.gpu ? 1 : 0, fallback.replace(/[\x1d-\x1f]/g, ' ')]];
            [['in', m.inputMetadata], ['out', m.outputMetadata]].forEach(function (x) {
                x[1].forEach(function (v) {
                    var shape = v.isTensor ? v.shape : [];
                    lines.push([x[0], v.name, v.isTensor && TYPES[v.type] || 0, shape.map(function (n) { return typeof n === 'number' && n >= 0 ? n : -1; }).join(','),
                        shape.map(function (n) { return typeof n === 'string' ? n : ''; }).join('\x1d')]);
                });
            });
            about.meta.sort().forEach(function (x) { lines.push(['meta', x[0], x[1]]); });
            report = lines.map(function (x) { return x.join('\x1f'); }).join('\x1e');
            status = OK;
        } catch (e) { why = String(e && e.message || e); }
        tell(why, function (p) { tell(report, function (q) { E.gox_web_loaded(id, status, p, q); }); });
    }
    function free(m, gpu) { (gpu ? inTurn(function () { return m.release(); }) : m.release()).catch(function () { }); }
    function reason(e) { return String(e && e.message || e).replace(/^no available backend found\. ERR: /, '').slice(0, 300); }
    function create(o, where, bytes, fixed) {
        var options = { executionProviders: [where], graphOptimizationLevel: 'all' };
        if (fixed) options.freeDimensionOverrides = fixed;
        return o.InferenceSession.create(bytes, options);
    }
    // The graphics card failed: the same run on the processor, which keeps the model when it can do it
    async function rescue(id, s, e, names, fresh) {
        var why = reason(e), m = null, r;
        if (/lost|destroyed/i.test(why)) gpuLost = 'the browser lost the graphics card';
        try {
            var o = await ort();
            m = await create(o, 'wasm', await s.source(), s.fixed);
            if (s.closed) throw e; // freed meanwhile: its inputs are gone
            r = await m.run(fresh(o), names);
        } catch (_) { if (m) m.release().catch(function () { }); throw e; } // the processor can't either: the model or its input is wrong
        var old = s.model;
        s.model = m; s.gpu = false; s.source = null;
        free(old, true);
        if (s.closed) return r; // pump() frees the model
        tell('stopped on the graphics card: ' + why, function (p) { E.gox_web_fell_back(id, p); });
        return r;
    }
    // A run with zeros: how long it takes, or 0 when the model doesn't like them
    async function zeros(o, m) {
        var feeds = {}, start = 0;
        try {
            m.inputMetadata.forEach(function (v) {
                var dims = v.shape.map(function (n) { return typeof n === 'number' && n >= 0 ? n : 1; });
                feeds[v.name] = new o.Tensor(v.type, new ARRAYS[TYPES[v.type]](dims.reduce(function (a, b) { return a * b; }, 1)), dims);
            });
            start = clock();
            await m.run(feeds, m.outputMetadata.filter(function (v) { return v.isTensor && TYPES[v.type]; }).map(function (v) { return v.name; }));
            return clock() - start;
        } catch (e) { return 0; }
    }
    async function run(id, s) {
        var status = RUN_FAILED, why = '', ms = 0;
        try {
            var o = await (s.gpu ? gpuOrt() : ort()), q = info(3, function (p) { E.gox_web_run_info(id, p); }), names = [], k;
            var fresh = function (o) { var feeds = {}; for (var k = 0; k < q[1]; k++) {
                var v = info(21, function (p) { E.gox_web_input(id, k, p); });
                var copy = mem().slice(v[2], v[2] + v[3]).buffer; // it goes to the worker
                feeds[string(v[0])] = new o.Tensor(NAMES[v[1]], new ARRAYS[v[1]](copy), v.slice(5, 5 + v[4]));
            } return feeds; };
            for (k = 0; k < q[2]; k++) names.push(string(E.gox_web_output_name(id, k)));
            var start = clock(), r;
            var feeds = fresh(o), go = function () { start = clock(); return s.model.run(feeds, names); };
            try { r = await (s.gpu ? inTurn(go) : go()); }
            catch (e) { if (!s.gpu || s.closed) throw e; start = clock(); r = await rescue(id, s, e, names, fresh); }
            ms = clock() - start;
            if (s.closed) return;
            status = OK;
            if (E.gox_web_wanted(q[0])) names.forEach(function (n) {
                var t = r[n], b = new Uint8Array(t.data.buffer, t.data.byteOffset, t.data.byteLength), dims = put(new Uint8Array(new Int32Array(t.dims).buffer));
                var p = E.gox_web_output(id, TYPES[t.type] || 0, t.dims.length, dims);
                if (p) mem().set(b, p);
                E.free(dims);
            });
        } catch (e) { why = String(e && e.message || e); }
        tell(why, function (p) { E.gox_web_finished(id, status, p, ms); });
    }
    // The texts in an .onnx file, which onnxruntime-web doesn't tell: the outer fields of its protobuf message
    function describe(b) {
        var out = { producer: '', graph: '', text: '', version: 0, meta: [] };
        function fields(i, end, f) {
            function number() { var v = 0, k = 1, c; do { c = b[i++]; v += (c & 127) * k; k *= 128; } while (c > 127 && i < end); return v; }
            while (i < end) {
                var tag = number(), kind = tag & 7, field = Math.floor(tag / 8), n;
                if (kind === 0) f(field, number(), 0);
                else if (kind === 2) { n = number(); f(field, i, i + n); i += n; }
                else if (kind === 1) i += 8;
                else if (kind === 5) i += 4;
                else return;
            }
        }
        function text(a, z) { return dec.decode(b.subarray(a, z)).replace(/[\x1d-\x1f]/g, ' '); }
        try {
            fields(0, b.length, function (n, a, z) {
                if (n === 2) out.producer = text(a, z);
                if (n === 5) out.version = a;
                if (n === 6) out.text = text(a, z);
                if (n === 7) fields(a, z, function (m, c, y) { if (m === 2) out.graph = text(c, y); });
                if (n === 14) { var pair = ['', '']; fields(a, z, function (m, c, y) { if (m === 1 || m === 2) pair[m - 1] = text(c, y); }); out.meta.push(pair); }
            });
        } catch (e) { }
        return out;
    }

    var known = {
        gox_web_wake: wake,
        gox_web_close: function (id) { var s = sessions[id]; if (!s) return; s.closed = true; if (!s.busy) release(id, s); },
        gox_web_clock: clock,
        gox_web_has_gpu: function () { return typeof navigator !== 'undefined' && navigator.gpu && !gpuLost ? 1 : 0; },
        emscripten_notify_memory_growth: function () { u8 = null; },
        emscripten_get_now: clock,
        clock_time_get: function (id, precision, out) { mem(); dv.setBigUint64(out, BigInt(Math.round(clock() * 1e6)), true); return 0; },
        fd_write: function (fd, iov, n, out) {
            mem(); var s = '', total = 0;
            for (var i = 0; i < n; i++) { var p = dv.getUint32(iov + i * 8, true), l = dv.getUint32(iov + i * 8 + 4, true); s += dec.decode(u8.subarray(p, p + l)); total += l; }
            dv.setUint32(out, total, true); if (s.trim() !== '') console.log('GMONNX: ' + s); return 0;
        },
        proc_exit: function (c) { throw new Error('GMONNX: the WebAssembly module stopped with code ' + c); }
    };
    // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
    function imports(module) {
        var o = {};
        WebAssembly.Module.imports(module).forEach(function (i) {
            if (!o[i.module]) o[i.module] = {};
            if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
        });
        return o;
    }
    function start(instance) {
        E = instance.exports;
        if (E._initialize) E._initialize();
        ret = E.malloc(RET + 64);
        for (var id in sessions) wake(+id);
    }
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMONNX: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function begin(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)));
        } catch (e) {
            // Some browsers refuse to compile on the main thread: onnx_get_availability() turns to Ok a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(start); }).catch(failed);
        }
    }

    return {
        load: begin,
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            queued.push([ab, Math.min(size, ab.byteLength), 0]);
            return 1;
        },
        // f(args, length[, result, length]): a packed call. The game's buffers are copied in, and out again when f writes to them
        packed: function (f, writes, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            var list = queued;
            queued = [];
            list.forEach(function (q) { q[2] = put(new Uint8Array(q[0], 0, q[1])); E.__EXT_NATIVE__GMONNX_queue_buffer(q[2], q[1]); });
            var v = rab ? f(args, n, ret, rn) : f(args, n);
            if (rab) this.result(rab, rn);
            list.forEach(function (q) { if (writes) new Uint8Array(q[0], 0, q[1]).set(mem().subarray(q[2], q[2] + q[1])); E.free(q[2]); });
            return v;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        text: function (s, slot) {
            // two at a time
            var b = enc.encode(s === undefined || s === null ? '' : String(s)), need = 2 * (b.length + 64);
            if (textSize < need || text === 0) {
                if (slot) throw new Error('GMONNX: text buffer');
                if (text) E.free(text);
                textSize = need * 2 + 8192; text = E.malloc(textSize);
            }
            var p = text + slot * (textSize >> 1), m = mem();
            m.set(b, p); m[p + b.length] = 0;
            return p;
        }
    };
})();

// Two faults of GameMaker's HTML5 runner (seen in 2024.14, and in the source of 2026.1) put right, for every sound of audio_create_buffer_sound:
// 1. The sound made after an audio_free_buffer_sound is silent. It gets the number of a playing sound (300000 and more) in place of its own
//    (100000 and more), and its samples are stored under that number, where nobody looks. It can't be freed either: after 128 such there are no
//    more sounds. Here the samples go to the first place without any, and the sound gets that place's number.
// 2. 16-bit samples are read as v / 32768 - 1: the sound is moved down by 1 and its lower half is cut off. Here 1 is added.
// A runner without these faults is left alone.
(function () {
    var mark = '__gm_buffer_sounds_fixed', text = 'audio_create_buffer_sound - ' + 'unhandled _bufferFormat'; // in two parts: this script must not find itself
    if (window[mark]) return; // another extension did it
    window[mark] = true;
    function find(fits) { // the runner's names are different in every game
        var names = Object.getOwnPropertyNames(window);
        for (var i = 0; i < names.length; i++) {
            var p = Object.getOwnPropertyDescriptor(window, names[i]);
            if (p && p.writable && p.value && fits(p.value)) return names[i];
        }
        return null;
    }
    function lost(what) {
        console.warn('Buffer sounds: ' + what + ' was not found in GameMaker\'s script (is it wrapped or changed by another tool?). '
            + 'Sounds made after audio_free_buffer_sound can be silent, and 16-bit ones distorted.');
    }
    var name = find(function (v) { return typeof v === 'function' && v.length === 6 && Function.prototype.toString.call(v).indexOf(text) >= 0; });
    if (name === null) { lost('audio_create_buffer_sound'); return; }
    var create = window[name], sounds = null, moved = 0; // moved: 1 = this runner has fault 2, -1 = it has not, 0 = not known yet
    function up(b) {
        var c, i, d, low = 0, high = -2;
        if (moved === 0) {
            for (c = 0; c < b.numberOfChannels; c++) for (d = b.getChannelData(c), i = 0; i < d.length; i++) { if (d[i] < low) low = d[i]; if (d[i] > high) high = d[i]; }
            if (high >= 0) moved = -1; else if (low < -1) moved = 1; // from -1 to below 0 can be both: more likely silence moved down
        }
        if (moved >= 0) for (c = 0; c < b.numberOfChannels; c++) for (d = b.getChannelData(c), i = 0; i < d.length; i++) d[i] += 1;
    }
    window[name] = function (buffer, format) {
        var Real = window.AudioBuffer, made = null, id;
        window.AudioBuffer = function (options) { return made = new Real(options); };
        window.AudioBuffer.prototype = Real.prototype;
        try { id = create.apply(this, arguments); } finally { window.AudioBuffer = Real; }
        if (made === null) return id;
        if (id >= 300000) {
            var at = id - 100000, i = 0, list = sounds === null ? find(function (v) { return Array.isArray(v) && v[at] && v[at].buffer === made; }) : '';
            if (list === null) { window[name] = create; lost('the list of sounds'); return id; }
            if (list !== '') sounds = window[list];
            while (i < at && sounds[i]) i++;
            if (i < at) { sounds[i] = sounds[at]; delete sounds[at]; }
            id = 100000 + i;
        }
        if (Number(format) === 4) up(made); // buffer_s16
        return id;
    };
})();

