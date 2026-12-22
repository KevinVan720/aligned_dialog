import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Shows the gallery on a screen that is tall enough for all examples.
  Future<void> pumpGallery(WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
  }

  Finder buttonWith(String text) => find.ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate((Widget w) => w is ButtonStyleButton),
      );

  testWidgets('the menu opens below the button and returns the choice', (
    WidgetTester tester,
  ) async {
    await pumpGallery(tester);
    final Rect button = tester.getRect(buttonWith('Name').first);
    await tester.tap(find.text('Name').first);
    await tester.pumpAndSettle();

    final Rect menu = tester.getRect(find.byType(DialogSurface));
    expect(menu.topRight, button.bottomRight + const Offset(0, 4));
    // The items are on one line.
    expect(tester.getSize(find.text('Date')).height, lessThan(30));

    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    expect(find.byType(DialogSurface), findsNothing);
    expect(buttonWith('Date'), findsOneWidget);
  });

  testWidgets('the menu opens above a button at the bottom of the screen', (
    WidgetTester tester,
  ) async {
    await pumpGallery(tester);
    tester.view.physicalSize = const Size(700, 760);
    await tester.pumpAndSettle();
    final Finder last = buttonWith('Name').last;
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();

    final Rect button = tester.getRect(last);
    await tester.tap(last);
    await tester.pumpAndSettle();
    final Rect menu = tester.getRect(find.byType(DialogSurface));
    expect(menu.bottomRight, button.topRight - const Offset(0, 4));
  });

  testWidgets('the form stays above the keyboard', (WidgetTester tester) async {
    await pumpGallery(tester);
    tester.view.physicalSize = const Size(400, 700);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 420);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(DialogSurface)).bottom,
      lessThanOrEqualTo(280),
    );

    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved: Buy milk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the profile and the global dialog can be dismissed', (
    WidgetTester tester,
  ) async {
    await pumpGallery(tester);
    await tester.tap(find.text('AL'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // It grows out of the avatar.
    final Offset corner = tester.getTopRight(find.byType(DialogSurface));
    final double width = tester.getRect(find.byType(DialogSurface)).width;
    await tester.pumpAndSettle();
    expect(
      tester.getTopRight(find.byType(DialogSurface)),
      offsetMoreOrLessEquals(corner),
    );
    expect(
      tester.getRect(find.byType(DialogSurface)).width,
      greaterThan(width),
    );
    expect(find.text('Ada Lovelace'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Ada Lovelace'), findsNothing);

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    final Rect dialog = tester.getRect(find.byType(DialogSurface));
    expect(dialog.center.dx, 350);
    expect(dialog.bottom, 976);
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.byType(DialogSurface), findsNothing);
  });

  const Map<AxisDirection, Rect> drawers = <AxisDirection, Rect>{
    AxisDirection.up: Rect.fromLTWH(0, 0, 700, 220),
    AxisDirection.right: Rect.fromLTWH(440, 0, 260, 1000),
    AxisDirection.down: Rect.fromLTWH(0, 780, 700, 220),
    AxisDirection.left: Rect.fromLTWH(0, 0, 260, 1000),
  };
  for (final MapEntry<AxisDirection, Rect>(:AxisDirection key, :Rect value)
      in drawers.entries) {
    testWidgets('opens and closes the ${key.name} drawer', (
      WidgetTester tester,
    ) async {
      await pumpGallery(tester);
      await tester.tap(find.text(key.name));
      await tester.pumpAndSettle();
      final Finder drawer = find
          .ancestor(of: find.text('Inbox'), matching: find.byType(SizedBox))
          .last;
      expect(tester.getRect(drawer), value);

      await tester.tap(find.text('Inbox'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox'), findsNothing);
    });
  }
}
