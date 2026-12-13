#!/system/bin/sh
# 由 inotifyd 调用：事件、被监听文件、目录子文件（可能没有）
export PATH=/system/bin:/system/xbin:$PATH

KEY=predict_back_enable
LOG=/data/local/tmp/vivo_predictive_back.log

# 只处理 settings_secure.xml 相关事件
case "$*" in
  *settings_secure.xml*) ;;
  *) exit 0 ;;
esac

# 等 vivo 把这一批设置写完
sleep 1
[ "$(settings get secure $KEY)" = "1" ] && exit 0

settings put secure "$KEY" 1
echo "$(date '+%F %T') restored $KEY -> $(settings get secure $KEY)" >> "$LOG"

# 再确认一次，防止后续写入把它覆盖
sleep 1
[ "$(settings get secure $KEY)" = "1" ] || {
  settings put secure "$KEY" 1
  echo "$(date '+%F %T') restored again" >> "$LOG"
}
