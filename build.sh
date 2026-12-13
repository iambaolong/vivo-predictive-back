#!/bin/sh
# 打包 release zip：只包含模块运行时需要的文件
set -e
cd "$(dirname "$0")"
OUT="../vivo_predictive_back_v1.zip"
rm -f "$OUT"
zip -X "$OUT" module.prop service.sh watch.sh
unzip -l "$OUT"
