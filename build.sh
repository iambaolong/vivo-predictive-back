#!/bin/sh
# 打包 release zip：只包含模块运行时需要的文件
set -e
cd "$(dirname "$0")"
OUT="../vivo_predictive_back_v1.1.zip"
rm -f "$OUT"
# watch.sh 被 inotifyd 直接 exec，zip 内必须保留可执行位（chmod 在先确保不丢 +x）
chmod 755 service.sh watch.sh
chmod 644 module.prop
zip -X "$OUT" module.prop service.sh watch.sh
unzip -Zl "$OUT" | grep -E "service.sh|watch.sh" | grep -q "^-rwxr-xr-x" || {
  echo "ERROR: zip 丢失可执行位" >&2
  exit 1
}
unzip -l "$OUT"
