# aligned_dialog example

A gallery with one card per feature of
[aligned_dialog](https://pub.dev/packages/aligned_dialog). Run it with:

```sh
flutter run
```

| Example | Shows |
| --- | --- |
| Menu | `followerAnchor`, `targetAnchor`, `offset`, `flipOnOverflow` and the result of the dialog |
| Form | A text field that stays above the keyboard |
| Profile card | An animation of the dialog itself, and `duration` |
| Global dialog | `isGlobal` and `transitionsBuilder` |
| Drawers | `showGlobalDrawer` |

The code is in [lib/main.dart](lib/main.dart).

The example uses `package:flutter/material.dart`, so that it also runs on the
oldest version of Flutter that the package supports. The package works the same
with `package:material_ui`.
