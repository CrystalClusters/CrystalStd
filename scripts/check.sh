#!/usr/bin/env bash

CC_BIN="${CC:-gcc}"
AR_BIN="${AR:-ar}"

echo "[检测] 正在检测工具链..."

# 1) 编译器是否存在
if ! command -v "${CC_BIN}" >/dev/null 2>&1; then
    echo "[错误] 未找到编译器 '${CC_BIN}'，请先安装编译器并将其加入 PATH。"
    exit 1
fi

# 2) ar 是否存在（用于静态库打包）
if ! command -v "${AR_BIN}" >/dev/null 2>&1; then
    echo "[错误] 未找到归档器 '${AR_BIN}'，请先安装 binutils/llvm 并将其加入 PATH。"
    exit 2
fi

echo "[检测] 编译器版本：$(${CC_BIN} --version 2>/dev/null | head -n 1)"
echo "[检测] 归档器版本：$(${AR_BIN} --version 2>/dev/null | head -n 1)"

echo [检测] 工具链检测通过。

exit 0
