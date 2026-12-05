#!/system/bin/sh
# LiveBoot module loader
# Magisk / KernelSU / APatch
# Tested on Android 8 - 17
#
# usage: loader.sh [boot|test]
#   boot - normal boot animation mode (default)
#   test - show the animation for a few seconds, no boot state needed
#
# Diagnostics are DISABLED by default: nothing is written to storage.
# To enable them for troubleshooting:  touch /data/local/tmp/liveboot.debug
# (then the loader log and the crash buffer go to /data/cache again)

MODDIR="${0%/*}"
MODE="$1"
case "$MODE" in
    test) ;;
    *) MODE="boot" ;;
esac

DEBUG=0
if [ -f /data/local/tmp/liveboot.debug ]; then
    DEBUG=1
fi

if [ "$DEBUG" = "1" ]; then
    LOG=/data/cache/liveboot.loader.log
    if ! : >> "$LOG" 2>/dev/null; then
        LOG=/dev/null
    fi
else
    LOG=/dev/null
    # Remove logs written by this module or by earlier versions.
    # (The animation itself is built without disk logging.)
    rm -f /data/cache/liveboot.loader.log 2>/dev/null
    rm -f /data/cache/liveboot.crash.log 2>/dev/null
    rm -f /data/cache/liveboot.diag.log 2>/dev/null
    rm -f /data/cache/liveboot.log 2>/dev/null
    rm -f /data/local/tmp/liveboot.diag.log 2>/dev/null
fi
exec >> "$LOG" 2>&1

echo "=== loader start mode=$MODE script=$0 debug=$DEBUG ==="
echo "sdk=$(getprop ro.build.version.sdk) release=$(getprop ro.build.version.release)"

# Optional override config, so settings can be changed without reinstalling the
# module (the module directory itself is read-only for most tools):
#   cp /sdcard/Download/liveboot.conf /data/local/tmp/liveboot.conf
CONFIG="$MODDIR/config"
if [ -f /data/cache/liveboot.conf ]; then
    CONFIG=/data/cache/liveboot.conf
elif [ -f /data/local/tmp/liveboot.conf ]; then
    CONFIG=/data/local/tmp/liveboot.conf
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

if [ "$DEBUG" = "1" ]; then
    (
        sleep 3
        echo "running instance: $(ps -A 2>/dev/null | grep '[e]u.chainfire.liveboot' | head -n 1)"
    ) &
    (
        sleep 30
        /system/bin/logcat -d -b crash > /data/cache/liveboot.crash.log 2>&1
    ) &
fi

exit 0
