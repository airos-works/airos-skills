---
name: airos-native-ui
description: Design, implement, or review native air/OS and Haiku application windows using the Be APIs. Use for desktop UI consistency, controls, layout, keyboard interaction, and adapting existing custom-drawn interfaces.
---

# Build a native air/OS interface

Start with the task a person opens the window to do. Identify the first fact they need, the action they take most often, and the information they consult on demand. Pick a shipping system window with a similar task. ActivityMonitor is a good reference for live plots, Screen preferences for grouped controls, and Tracker for list selection and keyboard interaction. Inspect its implementation in the target Haiku tree and, when available, open it beside the app.

## Compose the window

- Give the decorator responsibility for the window title. Put commands in a native menu bar. Use a short verb on each action and an ellipsis when more input is required. Put frequent actions within easy reach, and reflect their availability and checked state in every entry point.
- Choose controls by interaction. Use BTextControl for an editable filter, BMenuField for a named choice, BListView in a BScrollView for selectable rows, and BTabView for distinct views of the same subject. A live plot, map, or weather glyph is a good use of a custom BView. Keep the surrounding controls, labels and scrollbars native. Verify the classes and link libraries in the build's actual SDK, especially for column lists and fork extensions.
- Lay out related labels and values on shared baselines. Use BLayoutBuilder groups or grids, B_USE_DEFAULT_SPACING for related controls and B_USE_WINDOW_SPACING for outer margins. Give spare space to the content that benefits from it. Use a heading, a BBox or whitespace when a group needs a name. Keep the primary reading and units visible at a glance.
- Start with be_plain_font and be_bold_font. Measure text, including translated labels and real values, before setting minimum sizes. Derive plot labels and hit regions from font metrics. Use the control's preferred size, constrain long status text and make its full value accessible. At small widths, stack, scroll or switch detail panes while keeping primary actions reachable. A plain BView can take its current bounds as its implicit minimum. Give a plot with its own scrolling or reflow a deliberate minimum. Check that a window can shrink again after growing or returning from Mobile Kit.
- Reserve enough width for day names, column headings, numbers and units in the font each view actually draws. With BStringView, fractional StringWidth() values can exceed the final pixel-rounded Bounds().Width() and trigger an ellipsis. Round required widths up and give expanding labels an unlimited maximum width. In a toolbar, give the status or host label the spare group weight. A glue item can absorb that space while the text beside it clips.
- Take every icon, symbol and sidebar badge from the `$airos-icons` skill: a vector that is sharp at each display scale. Never ship PNG glyphs or draw them with view calls.
- Let controls draw with the current BControlLook. Pair panel, document, list and selection background roles with their corresponding text roles. Custom views can use SetViewUIColor and SetHighUIColor or query ui_color() when drawing. On B_COLORS_UPDATED refresh cached colors and bitmaps, forward system messages, and check the result while the window is open. Reserve series colors for data and supply names, units or distinct marks so color alone carries no meaning.

## Native 3D views

Use `BScene3D::SceneView` from `<SceneView.h>` for a spatial plot, mesh or
panorama. Keep controls, legends and status text native. Check the SDK with
`__has_include(<SceneView.h>)` and the runtime with `SceneView::Available()`.
Keep the ordinary workflow usable without the feature. Clean-build the app
after changing scene headers, including when the SDK marks them as system
headers.

Edit `Graph()` on the view's window looper and call `Refresh()`. Share
meshes and textures and increment their revision after in-place edits.
Use `Play(true)` only for continuous motion and stop it when idle. Test
picking, Reset, keyboard operation, resizing and fractional display scale.
The GLES path reads back a device-resolution frame. Check `BackendName()`
and measure the complete frame before reporting hardware acceleration.
See `docs/airos/SCENE-3D.md` and `compositor_scene_view_test --demo`.

## Composited desktops

- For a translucent window, check `is_composited_desktop()` once at startup.
  Use `B_TRANSPARENT_WINDOW` with straight alpha when available and provide
  an opaque fallback. Fully clear pixels pass clicks through to the window
  behind them. Test text contrast and hit targets over light and dark content.
- To draw a `BDirectWindow` entirely through its views, pass
  `B_NO_DIRECT_CONNECTION` to the constructor. This skips direct callbacks
  for the window's lifetime.
- An app that produces frames (video, games, its own renderer) draws them
  through the window when the desktop is composited, without a direct
  connection: a connected window costs a screen-sized buffer that
  `app_server` compares at every blank, and gets no GPU copies. Make the
  frame `DeviceScale()` times the view's size in `B_RGB32`, draw it with
  `B_DEVICE_PIXEL_BITMAP` in `B_OP_COPY`, and don't wait for the retrace.
  Compositing is optional, so keep the other path. For OpenGL, pass
  `BGL_DEVICE_PIXELS`. See "Programs on a composited desktop" in
  `docs/airos/COMPOSITOR.md`.
- For presentation-only color changes, submit up to four `window_effect`
  rectangles with `set_window_effects()` from `<WindowEffects.h>`. Use
  window coordinates, update them after layout, and clear them with
  `set_window_effects(window, NULL, 0)` when switching pages. Supply both
  frames for an animated change. Keep a fallback for `B_NOT_SUPPORTED`.
  These effects leave the source intact and cannot redact data. See
  “Window color effects” in `docs/airos/COMPOSITOR.md`.
- For a cursor-free capture at device resolution, call
  `BScreen::ReadDeviceBitmap()` with an exact-size `B_RGB32` bitmap.
  Recheck dimensions if the mode changes. See `docs/airos/COMPOSITOR.md`
  in the OS source for the supported capture paths.

## Wire and verify behavior

For actionable notifications, use `BNotification::SendWithReply()` when the target air/OS SDK and runtime support it. Pass a reachable messenger and a stable ID in your activation and close messages. Read `button` (0 for the body, 1 and up for actions) and `by_user` on close. A replacement sends no close reply. See `docs/airos/NOTIFICATIONS.md`. Desktop banner timeout closes the reply contract. Provide an ordinary on-click destination for later use from Notification Center. Test quiet delivery there with Do Not Disturb enabled.

Banner previews may be hidden and a persistent banner can outlive the requested timeout. Keep reply targets valid until closure. Check that an hour-long pause keeps its deadline when preferences reopen.

For a costly live filter on air/OS, use `BTextControl::SetModificationDelay(200000)` to wait 200 ms after typing. Read `Text()` on the window looper. An invocation flushes pending edits. Keep immediate delivery for cheap feedback. Check the target SDK and runtime for this API.

Use a BMessage command for each operation and send menu items, buttons and shortcuts to the same handler. Set targets after attachment where the kit sets a default target. Preserve native text editing and Tab navigation. Set initial focus deliberately. In dialogs, make the safe primary action invokable with Return and honor Escape where dismissal is expected. Keep selection by stable identity when a live list refreshes.

Keep network and sampling work off the window looper. Deliver results through a message or a synchronized snapshot. Distinguish loading, missing, stale and valid zero values. Keep visible units, timestamps, selection, and command state consistent across refreshes. Where the app also serves a mobile shell or auxiliary panel, inspect its presentation-switching and shared model before changing the desktop.

Build against the supported SDK. On air/OS hardware or QEMU, exercise the main task with real controls, restore a saved window on a smaller screen, and inspect normal and narrow widths, larger fonts, and live appearance changes where supported. After layout, compare each required label’s StringWidth(Text()) to its actual Bounds().Width(). Exercise the longest populated day, bold heading, summary and host or CPU count. Inspect the rendered result at the user's display scale and saved window width. Tooltips can reveal genuinely long values, but a normal label should read in full when space permits. Compare a screenshot with the chosen system window. Inspect an empty or failed result as well as populated data. Recheck impacted mobile transitions, live sampling or auxiliary rendering when code is shared.

Haiku’s Human Interface Guidelines cover task frequency, feedback, menu organization and safe defaults. The Be Book describes control invocation, focus and keyboard handling. Haiku's Layout API adds the layout and spacing conventions used by current system windows. Consult the matching fork headers for signatures. [Haiku Human Interface Guidelines](https://www.haiku-os.org/docs/HIG/index.xml) · [Be Book, Interface Kit](https://www.haiku-os.org/legacy-docs/bebook/TheInterfaceKit_Overview.html) · [Responding to the User](https://www.haiku-os.org/legacy-docs/bebook/TheInterfaceKit_Responding.html) · [Creating UIs using the Layout API](https://www.haiku-os.org/files/CreatingUIsusingtheLayoutAPI.pdf)
