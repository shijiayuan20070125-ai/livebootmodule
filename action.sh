#!/system/bin/sh
# KernelSU / APatch module action: show the LiveBoot screen for ~5 seconds
# so the module can be tested without rebooting.

MODDIR="${0%/*}"

echo "LiveBoot test run starting (screen will be covered for ~5 seconds)"
"$MODDIR/loader.sh" test
echo "Test run finished. Logs:"
echo "  /data/cache/liveboot.loader.log"
echo "  /data/cache/liveboot.diag.log"
