# Desktop Cat

A lightweight always-on-top desktop pet for macOS. The cat floats above all
other windows, survives Space switches and full-screen apps, and reacts when
you drag it.

v1 scope: persistent overlay + drag-to-irritate. See the PRD for full details.

## Building & running

Requires Xcode (macOS 13 Ventura+ deployment target).

```
open DesktopCat.xcodeproj
```

Press Cmd+R to build and run, or from the command line:

```
xcodebuild -project DesktopCat.xcodeproj -target DesktopCat -configuration Release build
open build/Release/DesktopCat.app
```

The app has no Dock icon or Cmd+Tab entry (it runs as a background agent).
Look for the cat icon in the menu bar to quit it.

## Installing from a shared build (unsigned)

This app is not signed with a paid Apple Developer ID, so macOS Gatekeeper
will initially refuse to open it with a "can't be opened" warning. To run it:

1. Right-click (or Control-click) `DesktopCat.app`.
2. Choose **Open** from the menu.
3. Click **Open** again in the dialog that appears.

You only need to do this once — after that, it opens normally.

## Placeholder art

The idle/irritated sprites are simple programmer art, not final artwork.
Real sprite sheets can replace them by adding same-named images
(`idle_0`, `idle_1`, `irritated_0`, `irritated_1`, ...) to
`DesktopCat/Resources/Assets.xcassets` — no code changes needed.

## Manual QA checklist

**Persistent overlay**
- [ ] No Dock icon; app absent from Cmd+Tab
- [ ] Menu bar icon present; Quit fully terminates the app
- [ ] Window has no titlebar/shadow, is transparent, and is sized tightly to the sprite
- [ ] Cat persists across Space switches (Ctrl+Left/Right)
- [ ] Cat persists over a full-screen app
- [ ] Quit and relaunch: cat reappears at its last position
- [ ] `defaults delete com.kshitijstudio.desktopcat` then relaunch: cat appears on the primary display
- [ ] Multi-display: drag to a secondary display, relaunch, confirm it restores there; disconnect that display while running, confirm it repositions to a remaining display
- [ ] Dragging to every screen edge/corner keeps the cat fully on-screen (clamped)
- [ ] Launching while a full-screen app is already active shows the cat correctly
- [ ] Sleep/wake the display: cat still present and responsive afterward

**Drag reaction**
- [ ] Mouse down instantly shows the irritated sprite
- [ ] Dragging follows the cursor 1:1 with no lag
- [ ] Mouse up instantly reverts to idle
- [ ] A plain click (no movement) still cycles irritated -> idle correctly
