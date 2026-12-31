---
name: airos-mobile-ui
description: Build, adapt, review and test native air/OS phone and tablet interfaces with Haiku Mobile Kit, MobileShell and Be APIs. Use for a mobile layout in an existing app, responsive navigation, touch gestures, onboarding a vendored MobileKit.h, or checking visual regressions in MobilePlayground.
---

# Build a mobile air/OS app

Start with one end-to-end user task. Find its desktop command, model and error path. Keep those authoritative when adding touch controls. Read the app's own AGENTS.md and build instructions, then locate the exact header used by its compiler. In a Haiku checkout read `docs/airos/MOBILE-KIT.md` and `docs/airos/MOBILE-DESIGN.md`. The public API is in `headers/os/MobileKit.h`. Search that version for each constructor and message field before using it.

Run `python3 scripts/audit_mobile.py APP --kit HAIKU/headers/os/MobileKit.h` from this skill directory. It lists declarations, adoption and navigation hooks, plus the versions and hashes of app copies. Treat it as discovery. A resource in a source file still needs to be compiled into the executable. Check the final file with `BMobileKit::SupportsMobileView`.

## Connect the window

1. Include `<MobileKit.h>` or the app's pinned copy. To refresh a pin, copy the whole canonical file, update its revision and licenses, check package revisions and any attribution hash, then run `tools/mobile-kit/check-vendored.sh APP` in the kit tree. Keep app extensions outside the copy.
2. Declare `resource(1, "Mobile Kit") #'MOBV' $"01";` in the app's compiled resource definition. The byte is the launcher protocol version. Keep it at 01 for Kit 6 through 8.
3. Build the desktop layout first. Call `BMobileKit::PrepareWindow` once in each primary window, before Show. Reapply the presentation in response to `B_MOBILE_VIEW_CHANGED` on the window looper. Use the boolean field `mobile`. Handle repeated values, desktop restoration, detached roots and size limits. See `assets/ReaderWindow.cpp` for a compilable pattern.
4. Call `WatchIdiom`, respond to `B_MOBILE_IDIOM_CHANGED`, and use `WindowIdiom` or `IsCompactWidth`. Let the focused field scroll into view when the available height changes. Preserve the selected record, scroll position, draft and navigation stack through keyboard, rotation and mode changes.
5. Bind controls after attachment when they need a custom target. Send commands via BMessenger to the model owner. Keep blocking I/O off the looper. Discard stale replies by stable record ID and generation.

## Choose controls for the task

Use `BNotification::SendWithReply()` for system notification actions on current air/OS. The banner can expire while the notification stays in the drawer. Check activation, swipe dismissal and Undo before treating an item as closed. Test drawer actions with Do Not Disturb on and with Show banners off for the app. Both paths should retain actions without showing a banner. Respect the system sound setting.

When banner previews are hidden, keep titles, details and action labels out of the banner and Undo prompt. Verify that a persistent banner can still be swiped away. Check that an hour-long pause keeps its deadline when preferences reopen.

Kit 8 offers delayed live search when `B_MOBILE_KIT_DELAYED_SEARCH` is defined. Call `SearchField::SetModificationDelay(150000)` or the same method on `SearchBar` to wait 150 ms after typing. Enter and Cancel act immediately. `SetText()` silently discards pending edits.

- Use NavigationController and NavigationPage for a hierarchy. Let the stack handle Back and Escape. In a wide layout, SplitView can keep the list beside its detail. Give each tab its own navigation history.
- Put high-frequency commands on MetalBar. Use a labelled prominent MetalButton for the primary action and give icon-only buttons accessible names. Use ActionSheet::OpenFrom for anchored choices, BottomSheet for longer content, and ContextMenu for secondary actions with a visible equivalent.
- Use Scroll for a TableView, and ScrollView for content that needs kinetic scrolling or pull to refresh. Avoid two scroll owners for one axis. Reserve SetDirectTouch for actual drag surfaces. Test inside MobileShell, which converts many finger drags into pixel wheel events.
- Use Switch for immediate settings, Checkbox for independent choices, RadioGroup or SegmentedControl for alternatives, Chip for filters and RangeSlider for intervals. A chip's remove request has `remove=true`. RangeSlider commits `lower` and `upper`. Space switches handles.
- Use the kit's B_GLYPH_* glyphs for icons. For another one, make a vector with the `$airos-icons` skill (its symbol catalog says which symbol fits which action) and pass it with `BMobileKit::Icon::SetVector`. Keep the symbol the same as in the desktop layout. Never ship PNG glyphs or draw them with view calls.
- Give slow data a SkeletonView, completed empty results an EmptyState, and actionable persistent errors an InlineBanner. Include text with severity. ShowToast confirms completion. Its overload with a target and message offers Undo.
- Enable TableRow::SetSwipeToDismiss only for reversible operations. Stage the change by stable ID, and distinguish a new row or replacement from an old timer. Recheck that the target is still eligible. Preserve explicit confirmation for permanent deletion.

## Interactive 3D surfaces

For an optional `BScene3D::SceneView`, check for `<SceneView.h>` in the SDK
and `SceneView::Available()` at runtime. Keep selection, camera state and
the data model across changes of idiom and orientation. Keep native
controls outside the scene. Provide visible Reset and zoom controls and a
text equivalent for values that depend on picking or color.

When dragging rotates the scene, call `BMobileKit::SetDirectTouch(view, true)`
on the attached scene view with the window locked. Turn it off before
removing that view. Leave the surrounding scroll view and navigation
gestures available. Check `BMobileKit::ReduceMotion()` before starting
automatic motion. Retain direct manipulation and stop playback offscreen.
Test a real finger drag, cancellation, Back, rotation, and return to desktop.
See `docs/airos/SCENE-3D.md` and the direct touch section of
`docs/airos/MOBILE-KIT.md`.

## Review the result

Use Metrics and TargetSize, the skin, semantic tones and SetTint. Keep visible artwork centered in a full touch target. Test reduced motion, high contrast, large fonts, long translations, right-to-left navigation and keyboard-only operation. Use the native desktop skill for the desktop half.

Build the actual app and affected kit consumers. Launch the built binary under MobileShell in a phone and a tablet QEMU guest, then stop and restart the shell with the app open. Exercise normal and cancelled presses, drag thresholds, long hold, focus order, disabled states, Back at the root, Undo and timeout, empty and failure states. Inspect screenshots at native scale with the pointer moved away. Check desktop restoration and the app log for layout or ownership errors.

For shared drawing changes run `mobile_kit_visual_test` on a clean air/OS x86_64 image. Run `MobilePlayground --visual-test OUTPUT_DIRECTORY` in a separate process to export the fixtures. Compare changed cases with reviewed images before updating references. Save evidence outside the source tree. Report what was built and exercised, exact revisions, and any limits to verification.
