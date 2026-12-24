# garnet-platform-appkit

First-party macOS AppKit implementation of the `garnet-platform` desktop
windowing contract (`Garnet::Platform::AppKitWindow` and
`Garnet::Platform::AppKitHost`), built on `appkit.cr` with zero external C
windowing dependencies.

Provides native `NSWindow` + `CAMetalLayer` presentation, full keyboard/mouse
and tablet pen (pressure/tilt/eraser) translation, file drag-and-drop,
cursors, clipboard, focus/modifier resync, and thread-safe event wakeups.

While a field has focus, set `text_input_rect` to its caret in window
points. Native composition updates arrive as `WindowEvent.text_editing`
with an empty string on clear. Only `WindowEvent.text` inserts characters.
Set the rectangle to `nil` to leave text editing. `UIInput` manages this
automatically.

`AppKitWindow#poll_gamepads` samples extended controllers through Apple's
Game Controller framework. Focus loss or minimization gates held buttons,
and a missing device releases its player assignment on the next poll.
