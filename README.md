# garnet-platform-appkit

First-party macOS AppKit implementation of the `garnet-platform` desktop
windowing contract (`Garnet::Platform::AppKitWindow` and
`Garnet::Platform::AppKitHost`), built on `appkit.cr` with zero external C
windowing dependencies.

Provides native `NSWindow` + `CAMetalLayer` presentation, full keyboard/mouse
and tablet pen (pressure/tilt/eraser) translation, file drag-and-drop,
cursors, clipboard, focus/modifier resync, and thread-safe event wakeups.
