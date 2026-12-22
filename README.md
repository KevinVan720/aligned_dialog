# aligned_dialog

[![pub package](https://img.shields.io/pub/v/aligned_dialog.svg)](https://pub.dev/packages/aligned_dialog)
[![CI](https://github.com/KevinVan720/aligned_dialog/actions/workflows/ci.yml/badge.svg)](https://github.com/KevinVan720/aligned_dialog/actions/workflows/ci.yml)

Show a dialog right next to the widget that opens it, instead of in the center of the screen.

| | |
| --- | --- |
| ![A menu below the button that opened it](https://raw.githubusercontent.com/KevinVan720/aligned_dialog/main/screenshots/menu.png) | ![The same menu above a button at the bottom of the screen](https://raw.githubusercontent.com/KevinVan720/aligned_dialog/main/screenshots/flip.png) |
| ![A form below the button that opened it](https://raw.githubusercontent.com/KevinVan720/aligned_dialog/main/screenshots/form.png) | ![A drawer that slides in from the left](https://raw.githubusercontent.com/KevinVan720/aligned_dialog/main/screenshots/drawer.png) |

* **Any alignment** between the dialog and its target, or the screen.
* **Stays on the screen:** it can move to the other side of its target, or shift to fit.
* **Stays above the keyboard**, and with its target when the window is resized or the device is rotated.
* **Drawers** from any edge, without a `Scaffold`.
* **Returns a result**, like `showDialog`.
* **No dependency on a design library:** use it with `package:flutter/material.dart`, `package:material_ui` or your own widgets.

## Getting started

Call `showAlignedDialog` with the `context` of the widget that opens the dialog. A `Builder` around a button provides that context:

```dart
import 'package:aligned_dialog/aligned_dialog.dart';

Builder(
  builder: (context) => ElevatedButton(
    onPressed: () => showAlignedDialog<void>(
      context: context,
      followerAnchor: Alignment.topLeft,
      targetAnchor: Alignment.bottomLeft,
      builder: (context) => const Material(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Right below the button'),
        ),
      ),
    ),
    child: const Text('Open'),
  ),
)
```

The `followerAnchor` point of the dialog goes on the `targetAnchor` point of the widget. Here, the top left corner of the dialog goes on the bottom left corner of the button. Both are the center by default.

The dialog only shows what your `builder` returns. Wrap it in a `Material` or a `Card` to give it a background.

## Recipes

### A menu that returns the choice

```dart
final order = await showAlignedDialog<String>(
  context: context,
  followerAnchor: Alignment.topLeft,
  targetAnchor: Alignment.bottomLeft,
  offset: const Offset(0, 4), // A gap below the button.
  flipOnOverflow: true,
  avoidOverflow: true,
  barrierColor: Colors.transparent,
  builder: (context) => Material(
    elevation: 4,
    child: SizedBox(
      width: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final order in ['Name', 'Date', 'Size'])
            ListTile(
              title: Text(order),
              onTap: () => Navigator.of(context).pop(order),
            ),
        ],
      ),
    ),
  ),
);
```

The result is null if the dialog was dismissed.

### Keep the dialog on the screen

* `flipOnOverflow` shows the dialog on the other side of its target if it does not fit on the preferred side. A menu that opens below a button then opens above it near the bottom of the screen. The anchors and the offset are mirrored for this. If it fits on neither side, the one with more space is used.
* `avoidOverflow` shifts the dialog as little as possible to keep it on the screen, and out of areas covered by system UI like the status bar.

Use both for menus. They are off by default.

### A form with a text field

The dialog always stays above the software keyboard. While the keyboard is open, the dialog is at most as tall as the space above it, so put the content in a scroll view if it may not fit:

```dart
showAlignedDialog<String>(
  context: context,
  followerAnchor: Alignment.topLeft,
  targetAnchor: Alignment.bottomLeft,
  avoidOverflow: true,
  builder: (context) => Material(
    child: SizedBox(
      width: 280,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: TextField(
          autofocus: true,
          onSubmitted: (note) => Navigator.of(context).pop(note),
        ),
      ),
    ),
  ),
);
```

### A dialog aligned to the screen

With `isGlobal`, the `followerAnchor` is used for the screen as well, and the `targetAnchor` is ignored. This shows a message at the bottom of the screen, inside its safe area:

```dart
showAlignedDialog<void>(
  context: context,
  isGlobal: true,
  followerAnchor: Alignment.bottomCenter,
  offset: const Offset(0, -24),
  builder: (context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text('A new version is available.'),
    ),
  ),
);
```

### A drawer

`showGlobalDrawer` slides in from an edge of the screen. Give the drawer a size that matches the `direction`:

```dart
showGlobalDrawer<void>(
  context: context,
  direction: AxisDirection.right,
  builder: (context) => const Drawer(child: Text('Drawer')),
);
```

### A custom transition

The default is a fade. `transitionsBuilder` replaces it, and `duration` sets how long it takes. The `child` is the whole page that contains the dialog, so this slides the dialog up by 20% of the height of the screen:

```dart
showAlignedDialog<void>(
  context: context,
  duration: const Duration(milliseconds: 250),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      SlideTransition(
    position: animation.drive(
      Tween(begin: const Offset(0, 0.2), end: Offset.zero),
    ),
    child: child,
  ),
  builder: ...,
);
```

To animate the dialog relative to its own size, use the animation of the route in the `builder`. This dialog grows from its top left corner while it fades in:

```dart
showAlignedDialog<void>(
  context: context,
  followerAnchor: Alignment.topLeft,
  targetAnchor: Alignment.bottomLeft,
  builder: (context) => ScaleTransition(
    scale: ModalRoute.of(context)!.animation!,
    alignment: Alignment.topLeft,
    child: const Card(child: Text('Hello')),
  ),
);
```

## Parameters

These are the parameters that `showDialog` does not have:

| Parameter | Default | |
| --- | --- | --- |
| `followerAnchor` | `Alignment.center` | The point of the dialog that goes on the `targetAnchor` |
| `targetAnchor` | `Alignment.center` | The point of the target |
| `offset` | `Offset.zero` | Moves the dialog after it was aligned |
| `flipOnOverflow` | `false` | Shows the dialog on the other side of the target if it does not fit |
| `avoidOverflow` | `false` | Shifts the dialog to keep it on the screen |
| `isGlobal` | `false` | Aligns the dialog to the screen instead of the target |
| `transitionsBuilder` | a fade | Shows and hides the dialog |
| `duration` | 200 ms | How long the transition takes |

`barrierColor`, `barrierDismissible`, `barrierLabel`, `useRootNavigator` and `routeSettings` work like the ones of `showDialog`.

## Good to know

* **Translations:** the `barrierLabel` for screen readers is 'Dismiss' in every language. If your app supports other languages, pass your own, for example `MaterialLocalizations.of(context).modalBarrierDismissLabel`.
* **Scrolling:** the dialog does not follow its target if it scrolls while the dialog is open.
* **Right-to-left:** the anchors are not mirrored in right-to-left layouts.

## More

* The [example](https://github.com/KevinVan720/aligned_dialog/tree/main/example) has a runnable demo of each recipe.
* The [API reference](https://pub.dev/documentation/aligned_dialog/latest/) describes all parameters.
* Issues and pull requests are welcome on [GitHub](https://github.com/KevinVan720/aligned_dialog/issues).
