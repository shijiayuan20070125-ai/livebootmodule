#!/system/bin/sh
# LiveBoot module loader
# Magisk / KernelSU / APatch
# Tested on Android 8 - 17
#
# usage: loader.sh [boot|test]
#   boot - normal boot animation mode (default)
#   test - show the animation for a few seconds, no boot state needed

MODDIR="${0%/*}"
MODE="$1"
case "$MODE" in
    test) ;;
    *) MODE="boot" ;;
esac

LOG=/data/cache/liveboot.loader.log
if ! : >> "$LOG" 2>/dev/null; then
    LOG=/dev/null
fi
exec >> "$LOG" 2>&1

echo "=== loader start mode=$MODE script=$0 ==="
echo "sdk=$(getprop ro.build.version.sdk) release=$(getprop ro.build.version.release)"

# Optional override config, so settings can be changed without reinstalling the
# module (the module directory itself is read-only for most tools):
#   cp /sdcard/Download/liveboot.conf /data/cache/liveboot.conf
CONFIG="$MODDIR/config"
if [ -f /data/cache/liveboot.conf ]; then
    CONFIG=/data/cache/liveboot.conf
fi
echo "config=$CONFIG"

APPPROC=/system/bin/app_process64
if [ ! -x "$APPPROC" ]; then
    APPPROC=/system/bin/app_process
fi
echo "app_process=$APPPROC"

# Do not start a second instance when both post-fs-data and service run
# Note: the bracket in "[e]u..." keeps grep from matching its own command line
if [ "$MODE" = "boot" ]; then
    if ps -A 2>/dev/null | grep -q "[e]u.chainfire.liveboot"; then
        echo "another liveboot instance is already running, skipping"
        exit 0
    fi
fi

# Wait (bounded, 5s max) for the display stack. post-fs-data can run before
# SurfaceFlinger is ready on recent Android releases, in which case surface
# creation fails immediately and nothing is drawn at all.
i=0
while [ "$i" -lt 25 ]; do
    if [ "$(getprop init.svc.surfaceflinger)" = "running" ]; then
        break
    fi
    if [ "$(getprop init.svc.bootanim)" = "running" ]; then
        break
    fi
    sleep 0.2
    i=$((i + 1))
done
echo "surfaceflinger=$(getprop init.svc.surfaceflinger) waited_ticks=$i"

LIBPATH="/system/lib64:/system/lib64/drm:/system/lib64/hwasan:/vendor/lib64:/vendor/lib64/camera:/vendor/lib64/egl:/vendor/lib64/hw:/vendor/lib64/mediacas:/vendor/lib64/mediadrm:/vendor/lib64/soundfx:/system_ext/lib64:/system/lib:/vendor/lib:/system/bin"

NO_ADDR_COMPAT_LAYOUT_FIXUP=1 ANDROID_ROOT=/system LD_LIBRARY_PATH="$LIBPATH" CLASSPATH="$MODDIR/liveboot.apk" "$MODDIR/libdaemonize.so" "$APPPROC" /system/bin --nice-name=eu.chainfire.liveboot:root eu.chainfire.liveboot.shell.Runner "$MODDIR/liveboot.apk" "$MODE" $(cat "$CONFIG")
echo "launch returned rc=$?"

# Report whether the daemonized animation process actually came up
(
    sleep 3
    echo "running instance: $(ps -A 2>/dev/null | grep '[e]u.chainfire.liveboot' | head -n 1)"
) &

# Keep a copy of the crash buffer around for troubleshooting. The animation
# itself writes /data/cache/liveboot.diag.log.
if [ "$MODE" = "boot" ]; then
    (
        sleep 30
        /system/bin/logcat -d -b crash > /data/cache/liveboot.crash.log 2>&1
    ) &
fi

exit 0
