# LiveBoot Magisk & KernelSU & APatch Module

## Description

- A Magisk, KernelSU and APatch module that enables unix-style (verbose) boot animation for Android devices
- Magisk, KernelSU and APatch module of [Chainfire](https://github.com/Chainfire)'s [LiveBoot](https://github.com/Chainfire/liveboot) app without any app or UI

Preview: https://www.youtube.com/watch?v=N0tqzVWxpJk

## Supported devices & ROMs

It has been successfully tested on many Android 17, 16, 15, 14, 13 and 12 based ROMs. Should work all rooted devices via Magisk, KernelSU and APatch.

## Logs / privacy

Nothing is written to storage by default: the verbose log only exists on screen.
The module does not save logcat, and the loader does not keep a log file.

For troubleshooting, create an empty file and reboot (or press the action button):

```sh
touch /data/local/tmp/liveboot.debug
```

That re-enables `/data/cache/liveboot.loader.log` and
`/data/cache/liveboot.crash.log`; delete the marker to go back to no logging.
Logs left behind by older versions are removed automatically at boot.

## Test without rebooting

KernelSU / APatch users can press the module **action** button: it runs the
animation for about 5 seconds on top of the current screen. Logs are written to
`/data/cache/liveboot.loader.log` and `/data/cache/liveboot.diag.log`.

## Troubleshooting

- `/data/cache/liveboot.loader.log` - what the boot script did (SurfaceFlinger
  wait, app_process used, return code)
- `/data/cache/liveboot.diag.log` - what the animation did (surface size, first
  log lines, boot signal, exceptions)
- `/data/cache/liveboot.crash.log` - copy of the crash logcat buffer taken
  30 seconds after the animation started

If the screen stays black on a HyperOS/MIUI ROM, the animation process probably
crashed while resolving the system font; v6.1.0 falls back to a built-in bitmap
font in that case.

## Download

[Releases](https://github.com/symbuzzer/livebootmodule/releases)

## Changelog

[CHANGELOG.md](https://github.com/symbuzzer/livebootmodule/blob/main/CHANGELOG.md)

## LiveBoot Customization Guide

> [!NOTE]
> `loader.sh`, `config` and `liveboot.apk` are in the directory `/data/adb/modules/livebootmagisk`.

1. Open `config` file using a text editor.
2. Modify the settings as per your requirements (listed below). **⚠️Warning: don't add anything else (even a comment line) to the file!⚠️**
3. Save the files and reboot your device to apply the changes.

#### Manual Customization Options

- Background colors: ` ` (no character, it's the default LiveBoot app's gray-ish background color), `dark`, `transparent`
- Logcat levels: `V` (Verbose), `D` (Debug), `I` (Info), `W` (Warning), `E` (Error), `F` (Fatal), `S` (Silent)
- Logcat buffers: `M` (Main), `S` (System), `R` (Radio), `E` (Events), `C` (Crash)
- Logcat formats: `brief`, `process`, `tag`, `thread`, `time`, `threadtime`
- Logcat colors: `colors`, `logcatnocolors`
- DMESG: `0--1` (off), `0-99` (on)
- Lines: any value you want
- Wordwrap: `wordwrap`, ` ` (no character)
- Save logs: `save` (saves log in `/data/cache`, just like in the app), ` ` (no character)
- Suicide delay: wait this many milliseconds before LiveBoot exits after boot is considered complete. Useful to cover black gaps after the stock boot animation disappears. 0 disables
- Fallback width and fallback height: usually your device's screen resolution, but you can put other values to spoof another screen size

#### Example Configuration

```sh
transparent
logcatlevels=VDIWEFS
logcatbuffers=MSREC
logcatformat=threadtime
colors
dmesg=0-99
lines=80
wordwrap
save
suicidedelay=0
fallbackwidth=1080
fallbackheight=2340
```

## Licenses

- loader.sh (originally 0000liveboot), liveboot.apk, libdaemonize.so files* are licensed under the [GPLv3](https://github.com/Chainfire/liveboot/blob/master/LICENSE) by [Jorrit "Chainfire" Jongma](https://github.com/Chainfire).
- For detailed licenses: [COPYING](https://github.com/Chainfire/liveboot/blob/master/COPYING), [LICENSE](https://github.com/Chainfire/liveboot/blob/master/LICENSE)
- Other parts of this project are licensed under [GPLv3](https://github.com/symbuzzer/livebootmagisk/blob/main/LICENSE) too.

**Source: https://github.com/Chainfire/liveboot/tree/master/liveBootAni2/src/main/java/eu/chainfire/liveboot*
