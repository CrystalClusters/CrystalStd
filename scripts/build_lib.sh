#!/usr/bin/env bash
set -e

if [ $# -lt 1 ] || [ -z "$1" ]; then
    echo "[错误] 用法: bash build_lib.sh <platform_arch> [build_flags]"
    exit 2
fi
PFX=$1
CC_BUILD_CFLAGS="${2:-}"

# 定位项目根并切换（本脚本位于 scripts/ 下）
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "${ROOT}"

CC_BIN="${CC:-gcc}"
AR_BIN="${AR:-ar}"
OBJ_DIR="${CC_OBJ_DIR:-out/obj}"
BIN_DIR="${CC_BIN_DIR:-out/${PFX}_bin}"

# 创建输出目录（中间目标文件）
mkdir -p "${OBJ_DIR}"
mkdir -p "${BIN_DIR}"

# 逐个编译obj
OBJ_FILES=()
while IFS= read -r src; do
    [ -n "${src}" ] || continue
    name="${src#./}"             # 去 ./ 前缀
    name="${name%.c}.o"          # 扩展名 .c -> .o
    name="${name//\//_}"         # 路径前缀：/ -> _
    obj="${OBJ_DIR}/${name}"
    echo "编译 ${src} -> ${obj}"
    if ! "${CC_BIN}" -c "${src}" -o "${obj}" -Iinclude -Isrc ${CC_BUILD_CFLAGS}; then
        echo "[错误] 编译失败：${src}"
        exit 1
    fi
    OBJ_FILES+=("${obj}")
done < <(find ./src -name '*.c' | LC_ALL=C sort)

if [ "${#OBJ_FILES[@]}" -eq 0 ]; then
    echo "[错误] 未扫描到目标文件(.o)，中止打包。"
    exit 1
fi
rm -f "${BIN_DIR}/libCrystalStd.a"
"${AR_BIN}" rcs "${BIN_DIR}/libCrystalStd.a" "${OBJ_FILES[@]}"
echo "已生成静态库：${BIN_DIR}/libCrystalStd.a"
