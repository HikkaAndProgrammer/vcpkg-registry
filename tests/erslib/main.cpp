#include <erslib/core/type/version.hpp>
#include <erslib/core/type/uuid.hpp>
#include <erslib/core/filesystem.hpp>
#include <erslib/core/enum.hpp>
#include <erslib/core/async/runtime.hpp>
int main() { u32 x = 1; fs::path p = "a"; return x == 1 && !p.empty() ? 0 : 1; }
