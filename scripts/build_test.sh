#!/usr/bin/env bash
set -e

if [ $# -lt 1 ] || [ -z "$1" ]; then
    echo "[错误] 用法: bash build_test.sh <platform_arch> [build_flags]"
    exit 2
fi
PFX="$1"
CC_BUILD_CFLAGS="${2:-}"

# 定位项目根并切换（本脚本位于 scripts/ 下）
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "${ROOT}"

CC_BIN="${CC:-gcc}"
BIN_DIR="${CC_BIN_DIR:-out/${PFX}_bin}"
LIB="${BIN_DIR}/libCrystalStd.a"
SRC="tests/test.c"
EXE_SUFFIX=""
EXTRA_LIBS="-pthread"

case "${PFX}" in
    windows_*)
        EXE_SUFFIX=".exe"
        EXTRA_LIBS="-lws2_32 -liphlpapi"
        ;;
    android_*_termux)
        EXTRA_LIBS="-ldl -lm"
        ;;
    android_*)
        EXTRA_LIBS="-ldl -lm -llog"
        ;;
esac

if [ ! -f "${LIB}" ]; then
    echo "[错误] 找不到静态库: ${LIB}，请先执行 build_lib"
    exit 1
fi
if [ ! -f "${SRC}" ]; then
    echo "[错误] 找不到测试源文件: ${SRC}"
    exit 1
fi

# 收集源码
SRCS=()
while IFS= read -r f; do
    [ -n "${f}" ] || continue
    SRCS+=("${f}")
done < <(find ./tests -name '*.c' | LC_ALL=C sort)

"${CC_BIN}" "${SRCS[@]}" -o "${BIN_DIR}/test${EXE_SUFFIX}" -Iinclude -Isrc ${CC_BUILD_CFLAGS} \
    -Wl,--whole-archive "${LIB}" -Wl,--no-whole-archive ${EXTRA_LIBS}
echo "已生成测试程序：${BIN_DIR}/test${EXE_SUFFIX}"
