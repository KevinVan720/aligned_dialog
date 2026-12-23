## 0.0.1

Initial release.

## 0.0.2

Update README and example.

## 0.0.3

Update README and example.

## 0.0.4

Global drawer

## 0.0.5

Update dependence

## 0.0.6

Update license

## 0.0.7

Update dependence

## 0.0.8

* Require Dart 3.6 / Flutter 3.27 or newer, and support the latest Flutter stable.
* Fix the position of dialogs opened from a widget inside a nested `Navigator` (for example a go_router `ShellRoute`) that does not start at the top left corner of the screen: the dialog is now aligned to the target widget instead of being shifted by the position of the nested navigator.
* `isGlobal` dialogs and `showGlobalDrawer` are now aligned inside the safe area. Before, they were shifted by the top/left safe area padding, which for example pushed bottom drawers partially off the screen and moved centered dialogs down on devices with a status bar or notch.
* `isGlobal` dialogs and `showGlobalDrawer` are now aligned to the whole screen (the navigator they are pushed onto) also when opened from a nested navigator, and stay aligned when the screen size changes (for example on rotation).
* `isGlobal` dialogs no longer need the `context` of a laid out box.
* Fix `CurvedAnimation`s of the default and drawer transitions not being disposed.
* Throw a descriptive error when `showAlignedDialog` is called with a `BuildContext` that is no longer valid.
* Add API documentation, tests and lints, and update the example.

## 0.0.9

* The package no longer depends on the Material library, so it works in apps that use `package:material_ui`, `package:flutter/material.dart` or neither. Before, opening a dialog in a `material_ui` app threw a "No MaterialLocalizations found" error.
* The default `barrierLabel` is now always 'Dismiss'. Before, it was `MaterialLocalizations.modalBarrierDismissLabel`. If your app supports other languages, pass a translated `barrierLabel`.
* `avoidOverflow` now keeps the dialog out of the parts of the screen that are covered by the keyboard and by system UI such as the status bar or a notch, and limits its size to the space that is left. The `MediaQuery` padding and view insets are removed for the content of the dialog, so that it does not avoid them twice.
* Fix dialogs of a target on the right or bottom screen of a foldable device: they could not be tapped, and were moved to the other screen by `avoidOverflow`.

## 0.0.10

* Dialogs now always stay above the keyboard. Before, the keyboard covered them unless `avoidOverflow` was true. This includes `isGlobal` dialogs and `showGlobalDrawer`. While the keyboard is open, a dialog is at most as tall as the space above it, so use a scroll view if the content may not fit. The bottom view inset is removed from the `MediaQuery` of the content, so that it does not avoid the keyboard twice.
* Dialogs now stay with their target when it moves because the keyboard opens or closes, the window is resized or the device is rotated. Before, a dialog that was opened while typing was left behind when the keyboard closed.

## 0.0.11

* Add `flipOnOverflow` to `showAlignedDialog`. If it is true, a dialog that does not fit on the preferred side of its target is shown on the other side, for example above a button instead of below it. It is false by default.

## 0.0.12

* New README with pictures and a recipe for each use case, and a new example.
* Document that the child of a `transitionsBuilder` is as large as the screen, and how to animate only the dialog. The package itself did not change.

## 1.0.0

The first stable release. From now on, only a new major version can break your
code.

* To upgrade from 0.0.x, change the version in your `pubspec.yaml` to `^1.0.0`.
  Nothing else changes.
* The `context` of `AlignedDialogRoute` is optional. It was not used anymore.
