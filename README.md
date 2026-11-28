# stayfrosty

Menu bar eye for macOS. Open eye = Mac stays awake (no display or idle sleep). Closed eye = normal.

- Left-click toggles; right-click for menu.
- Uses an IOKit `PreventUserIdleDisplaySleep` assertion (same as `caffeinate -d`); released on toggle-off, quit, or crash.

## Build

```sh
./build.sh && open stayfrosty.app
```

Requires Xcode command line tools, macOS 13+.
