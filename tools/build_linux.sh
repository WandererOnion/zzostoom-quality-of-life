#!/bin/bash
# Cross-compiles zzostoom_qol.dll on Linux with mingw-w64 (GCC). Used by the GitHub Actions workflow.
# The original build (build.py, llvm-mingw, Windows) is unchanged and still works.
#
#   sudo apt-get install g++-mingw-w64-x86-64-posix
#   bash tools/build_linux.sh <output.dll>
set -u -o pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(realpath -m "${1:-$ROOT/build/zzostoom_qol.dll}")
mkdir -p "$(dirname "$OUT")"
CXX=x86_64-w64-mingw32-g++-posix
CC=x86_64-w64-mingw32-gcc-posix
OBJ=$(mktemp -d)
trap 'rm -rf "$OBJ"' EXIT

DEF="-DUNICODE -D_UNICODE -DNOMINMAX -DNDEBUG -D_WIN32_WINNT=0x0A00 -DWIDL_EXPLICIT_AGGREGATE_RETURNS -DIMGUI_IMPL_WIN32_DISABLE_GAMEPAD"
IM=$ROOT/third_party/imgui
MH=$ROOT/third_party/minhook
INC="-I$ROOT/src -I$IM -I$IM/backends -I$MH/include"
SRCS="$(ls "$ROOT"/src/*.cpp "$ROOT"/src/generated/*.cpp) $IM/imgui.cpp $IM/imgui_draw.cpp $IM/imgui_tables.cpp $IM/imgui_widgets.cpp $IM/backends/imgui_impl_dx12.cpp $IM/backends/imgui_impl_win32.cpp"
CSRCS="$MH/src/buffer.c $MH/src/hook.c $MH/src/trampoline.c $MH/src/hde/hde64.c"

compile() {
    local f=$1 o
    o=$OBJ/$(echo "${f#$ROOT/}" | tr '/' '_').o
    case $f in
        *.c) $CC -c "$f" -o "$o" $DEF $INC -std=c11 -O2 -w ;;
        *) $CXX -c "$f" -o "$o" $DEF $INC -std=c++20 -O2 -Wall -Wno-unknown-pragmas -Wno-missing-braces ;;
    esac || { echo "FAILED: $f"; return 1; }
}
export -f compile
export OBJ ROOT CXX CC DEF INC

printf '%s\n' $SRCS $CSRCS | xargs -P "$(nproc)" -I{} bash -c 'compile {}' || { echo "compile failed"; exit 1; }

$CXX -shared -o "$OUT" "$OBJ"/*.o -static -s -Wl,--gc-sections -Wl,--exclude-all-symbols \
    -ld3d12 -ldxgi -ld3dcompiler -ldinput8 -ldxguid -luser32 -lgdi32 -lshell32 -lole32 -luuid \
    -limm32 -ldwmapi -lversion -lwinmm || { echo "link failed"; exit 1; }
ls -la "$OUT"
