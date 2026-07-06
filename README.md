# Desktop Cat

A lightweight always-on-top desktop pet for macOS. The pet floats above all
other windows, survives Space switches and full-screen apps, and walks in the
direction you drag it.

v1 scope: persistent overlay + drag-to-walk. See the PRD for full details.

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

The idle/walk/sleep sprites are placeholder art, not final artwork. Real
sprite sheets can replace them by adding same-named images (`cat_idle_0`,
`cat_idle_1`, `cat_walk_left_0`, `cat_walk_right_0`, `cat_sleep_0`, ...) to
`DesktopCat/Resources/Assets.xcassets` — no code changes needed.

## Battery-aware sleep

When the battery is below 10% and not plugged in, the pet switches to a
sleep animation until charged or the battery recovers. This is driven by
`BatteryMonitor` (`DesktopCat/Power/BatteryMonitor.swift`), which uses
IOKit's `IOPSNotificationCreateRunLoopSource` to react to power source
change notifications — there's no polling timer, so it costs nothing when
the power state isn't changing.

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
- [ ] Dragging follows the cursor 1:1 with no lag
- [ ] Dragging right shows the walk-right animation; dragging left shows walk-left
- [ ] Reversing direction mid-drag switches the animation immediately
- [ ] Mouse up instantly reverts to idle (or sleep, if the battery is currently low)
- [ ] A plain click (no movement) has no effect (no state change)

**Battery-aware sleep**
- [ ] Unplug the charger with battery below 10%: pet switches to sleep almost immediately (no noticeable delay/polling lag)
- [ ] Plug in the charger while battery is below 10%: pet wakes back to idle immediately
- [ ] Battery recovers above 10% while unplugged: pet wakes back to idle
- [ ] Dragging a sleeping pet still shows the walk animation; releasing returns to sleep (not idle) if still low+unplugged
- [ ] Changing pet via "Change Pet..." while low battery keeps the sleep animation for the newly selected pet (if it has sleep art)
