// GMONNX: finding and reading the game's files on every platform
#pragma once

#include <string>

namespace gox::files
{
    // A path as GML gives it: an included file ("models/cat.onnx"), or a full path (game_save_id + ...)
    bool locate(const std::string& path, std::string& real); // the real file. Included files on Android have none
    bool read(const std::string& path, std::string& out);
#ifdef _WIN32
    std::wstring wide(const std::string& utf8);
#endif
}
