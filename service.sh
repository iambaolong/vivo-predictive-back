#!/system/bin/sh
# 开机启动：先补写一次，再监听 settings_secure.xml 变化做实时补回
export PATH=/system/bin:/system/xbin:$PATH

MODDIR=${0%/*}
KEY=predict_back_enable
LOG=/data/local/tmp/vivo_predictive_back.log

# 等待系统启动完成
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 3; done
sleep 3

# 开机先写一次（防止关机前开发者选项是关闭状态）
[ "$(settings get secure $KEY)" = "1" ] || settings put secure "$KEY" 1

# 某些打包/解压流程会丢可执行位，inotifyd 无法 exec 非可执行脚本，兜底补一次
[ -x "$MODDIR/watch.sh" ] || chmod 755 "$MODDIR/watch.sh" 2>/dev/null

echo "$(date '+%F %T') inotifyd start" >> "$LOG"

# 目录监听覆盖原子替换（.new -> rename），文件监听覆盖直接写入
exec inotifyd "$MODDIR/watch.sh" /data/system/users/0:mn /data/system/users/0/settings_secure.xml:w 2>>"$LOG"
