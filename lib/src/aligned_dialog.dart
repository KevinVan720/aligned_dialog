import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'defaults.dart';

/// Shows a dialog that is aligned to the widget that opens it.
///
/// The dialog is positioned relative to the render box of [context], so
/// [context] should be the [BuildContext] of the widget the dialog is attached
/// to (for example, obtained with a [Builder] around a button), not the
/// context of a whole page.
///
/// The [followerAnchor] and [targetAnchor] tell how the dialog and the widget
/// of [context] are aligned, similar to [CompositedTransformFollower]: the
/// [followerAnchor] point of the dialog is placed on the [targetAnchor] point
/// of the target widget. For example, `followerAnchor: Alignment.topLeft` and
/// `targetAnchor: Alignment.bottomLeft` open the dialog right below the
/// target, with their left edges aligned. Both anchors are physical
/// [Alignment]s, so they are not mirrored in right-to-left layouts.
///
/// The [offset] is added to the dialog position after aligning it, for
/// additional fine control over how the dialog is positioned.
///
/// If [avoidOverflow] is true, the dialog is shifted as little as possible to
/// keep it inside the bounds of the navigator it is shown in, instead of being
/// painted (partially) outside of the screen. The dialog also stays out of the
/// parts of the screen that are covered by system UI like the status bar, and
/// is at most as large as the space that is left. On a foldable device, it stays
/// on the same side of the hinge as its target.
///
/// If [flipOnOverflow] is true, the dialog moves to the other side of the target
/// when it does not fit on the preferred side. For example, a dialog that opens
/// below a button opens above it if there is not enough space below, and a
/// dialog that is aligned with the left edges of a button is aligned with the
/// right edges instead. To do this, the [followerAnchor], [targetAnchor] and
/// [offset] are mirrored, separately for the horizontal and vertical direction.
/// If the dialog fits on neither side, the side where less of it overflows is
/// used. The parts of the screen that are covered by the keyboard or by system
/// UI do not count as available space. This has no effect if [isGlobal] is
/// true.
///
/// Combine [flipOnOverflow] with [avoidOverflow] to also shift a dialog that
/// fits on neither side.
///
/// The dialog always stays above the keyboard, whether [avoidOverflow] is true
/// or not. While the keyboard is open, the dialog is at most as tall as the
/// space above it, so use a scroll view if its content may not fit. The content
/// does not have to avoid [MediaQueryData.viewInsets] itself.
///
/// If [isGlobal] is true, the dialog is aligned relative to the whole screen
/// (more precisely, to the safe area of the navigator the dialog is pushed
/// onto) instead of the target widget. In that case [followerAnchor] is used
/// for both the dialog and the screen, and [targetAnchor] is ignored. For
/// example, `followerAnchor: Alignment.bottomCenter` shows the dialog at the
/// bottom center of the screen.
///
/// The [transitionsBuilder] tells how the dialog shows up and dismisses. The
/// default is a fade transition with an ease-out curve. The [duration]
/// specifies how long this transition takes, and defaults to 200
/// milliseconds.
///
/// The child of the [transitionsBuilder] is the page that contains the dialog,
/// which is as large as the screen. This means that a [SlideTransition] moves
/// the dialog by a fraction of the screen, and that a [ScaleTransition] scales
/// it around a point of the screen. To animate the dialog relative to its own
/// size, for example to scale it around one of its corners, wrap the widget
/// returned by [builder] in a transition that uses the [ModalRoute.animation]
/// of `ModalRoute.of(context)`.
///
/// The [barrierDismissible], [barrierColor] and [barrierLabel] arguments
/// configure the [ModalBarrier] that is shown behind the dialog. By default,
/// tapping the barrier dismisses the dialog, the barrier is a translucent black
/// and its semantic label is 'Dismiss'. This label is not translated, so pass a
/// [barrierLabel] if your app supports other languages, for example
/// `MaterialLocalizations.of(context).modalBarrierDismissLabel`.
///
/// The [useRootNavigator] argument is used to determine whether to push the
/// dialog to the [Navigator] furthest from or nearest to the given [context].
/// By default, the dialog is pushed onto the root navigator.
///
/// The [routeSettings] are passed to the [AlignedDialogRoute] that is pushed.
///
/// The [builder] builds the content of the dialog. It does not share a context
/// with the location that [showAlignedDialog] is originally called from, so use
/// a [StatefulBuilder] or a custom [StatefulWidget] if the dialog needs to
/// update dynamically. The dialog content is laid out with loose constraints,
/// at most as large as the screen, and is aligned using its own size. Content
/// that expands to fill the available space (such as a Material `Dialog`) takes
/// the whole screen.
///
/// The dialog stays with its target when the target moves because the keyboard
/// opens or closes, the window is resized or the device is rotated. It does not
/// follow other movements of the target, such as scrolling. The widget of the
/// [context] can safely be removed from the tree while the dialog is open. In
/// that case, the dialog keeps the last position of the target.
///
/// Returns a [Future] that resolves to the value (if any) that was passed to
/// [Navigator.pop] when the dialog was closed.
///
/// See also:
///
///  * [showGlobalDrawer], which shows a dialog that slides in from an edge of
///    the screen.
///  * [AlignedDialogRoute], the route used by this function.
///  * [showGeneralDialog], which shows a dialog that is not aligned to a
///    widget.
Future<T?> showAlignedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor = kDefaultBarrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Alignment followerAnchor = Alignment.center,
  Alignment targetAnchor = Alignment.center,
  Offset offset = Offset.zero,
  bool avoidOverflow = false,
  bool flipOnOverflow = false,
  bool isGlobal = false,
  RouteTransitionsBuilder? transitionsBuilder,
  Duration? duration,
}) {
  assert(_debugIsActive(context));

  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );

  return navigator.push<T>(
    AlignedDialogRoute<T>._(
      builder: builder,
      followerAlignment: followerAnchor,
      // Global dialogs are aligned to the bounds of the route itself, see
      // _AlignedDialogLayout.
      target: isGlobal ? null : _targetPoints(context, navigator, targetAnchor),
      findTarget: isGlobal
          ? null
          : () => _currentTargetPoints(context, navigator, targetAnchor),
      themes: themes,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      useSafeArea: isGlobal,
      settings: routeSettings,
      transitionsBuilder: transitionsBuilder,
      duration: duration,
      avoidOverflow: avoidOverflow,
      flipOnOverflow: flipOnOverflow,
      offset: offset,
    ),
  );
}

/// The points of the target that the dialog can be aligned to, in the
/// coordinate space of the overlay that the dialog route is laid out in.
///
/// The `flipped` point is on the opposite side of the target. It is used if the
/// dialog does not fit at the `preferred` point.
typedef _TargetPoints = ({Offset preferred, Offset flipped});

/// The [targetAnchor] point of the render box of [context] and the point on its
/// opposite side, in the coordinate space of the overlay of [navigator].
_TargetPoints _targetPoints(
  BuildContext context,
  NavigatorState navigator,
  Alignment targetAnchor,
) {
  final RenderObject? target = context.findRenderObject();
  assert(
    target is RenderBox && target.hasSize,
    'showAlignedDialog needs the context of a widget that has a laid out '
    'RenderBox to align the dialog to, but the render object of the given '
    'context is $target. Pass the BuildContext of the target widget (for '
    'example from a Builder wrapping it), or set isGlobal to true.',
  );
  final RenderBox targetBox = target! as RenderBox;
  final RenderBox overlay =
      navigator.overlay!.context.findRenderObject()! as RenderBox;
  Offset pointAt(Alignment anchor) => targetBox.localToGlobal(
        anchor.alongSize(targetBox.size),
        ancestor: overlay,
      );
  return (preferred: pointAt(targetAnchor), flipped: pointAt(-targetAnchor));
}

/// The [_targetPoints], or null if the target is not on the screen anymore.
_TargetPoints? _currentTargetPoints(
  BuildContext context,
  NavigatorState navigator,
  Alignment targetAnchor,
) {
  if (!context.mounted || !navigator.mounted) {
    return null;
  }
  final RenderObject? target = context.findRenderObject();
  if (target is! RenderBox || !target.attached || !target.hasSize) {
    return null;
  }
  final _TargetPoints points = _targetPoints(context, navigator, targetAnchor);
  return points.preferred.isFinite && points.flipped.isFinite ? points : null;
}

bool _debugIsActive(BuildContext context) {
  if (context is Element && !context.debugIsActive) {
    throw FlutterError.fromParts(<DiagnosticsNode>[
      ErrorSummary('This BuildContext is no longer valid.'),
      ErrorDescription(
        'The context parameter of showAlignedDialog is a BuildContext that is '
        'no longer valid.',
      ),
      ErrorHint(
        'This can commonly occur when showAlignedDialog is called after '
        'awaiting a Future. In this situation the BuildContext might refer to '
        'a widget that has already been disposed during the await. Check '
        '"context.mounted" before showing the dialog.',
      ),
    ]);
  }
  return true;
}

/// A dialog route that positions its content at a given point.
///
/// This is the route that [showAlignedDialog] pushes. The dialog content built
/// by `builder` is laid out with loose constraints and positioned so that its
/// `followerAlignment` point lands on `position`, shifted by `offset`.
///
/// It has a modal barrier (by default transparent and dismissible) and fades
/// in and out unless a custom `transitionsBuilder` is given.
class AlignedDialogRoute<T> extends RawDialogRoute<T> {
  /// Creates a dialog route whose content is aligned to `position`.
  ///
  /// The `context` is not used anymore. It was used to look up the default
  /// `barrierLabel`, which is now always 'Dismiss'.
  ///
  /// The `builder` builds the content of the dialog.
  ///
  /// The `followerAlignment` point of the dialog is placed on `position`, which
  /// is in the coordinate space of the [Overlay] of the [Navigator] the route
  /// is pushed onto (or of its safe area if `useSafeArea` is true). The
  /// `offset` is added to the resulting position.
  ///
  /// The `themes` are applied to the dialog content. Typically they are
  /// obtained with [InheritedTheme.capture].
  ///
  /// If `useSafeArea` is true, the dialog is laid out inside a [SafeArea].
  ///
  /// If `avoidOverflow` is true, the dialog is shifted to stay inside the
  /// bounds of the route, and out of the parts of the screen that are covered
  /// by system UI. The dialog always stays above the keyboard.
  ///
  /// The `transitionsBuilder` defines how the route arrives on and leaves off
  /// the screen; it defaults to a fade transition with an ease-out curve. The
  /// transition takes `duration`, which defaults to 200 milliseconds.
  AlignedDialogRoute({
    required BuildContext context,
    required WidgetBuilder builder,
    required Alignment followerAlignment,
    required Offset position,
    CapturedThemes? themes,
    Color? barrierColor = const Color(0x00000000),
    bool barrierDismissible = true,
    String? barrierLabel,
    bool useSafeArea = false,
    RouteSettings? settings,
    RouteTransitionsBuilder? transitionsBuilder,
    Duration? duration,
    bool avoidOverflow = false,
    Offset offset = Offset.zero,
  }) : this._(
          builder: builder,
          followerAlignment: followerAlignment,
          target: (preferred: position, flipped: position),
          findTarget: null,
          themes: themes,
          barrierColor: barrierColor,
          barrierDismissible: barrierDismissible,
          barrierLabel: barrierLabel,
          useSafeArea: useSafeArea,
          settings: settings,
          transitionsBuilder: transitionsBuilder,
          duration: duration,
          avoidOverflow: avoidOverflow,
          // The size of the target is not known, only a point of it.
          flipOnOverflow: false,
          offset: offset,
        );

  // A null `target` aligns the dialog to the bounds of the route instead of
  // a point (used for global dialogs).
  AlignedDialogRoute._({
    required WidgetBuilder builder,
    required Alignment followerAlignment,
    required _TargetPoints? target,
    required _TargetPoints? Function()? findTarget,
    required CapturedThemes? themes,
    required Color? barrierColor,
    required bool barrierDismissible,
    required String? barrierLabel,
    required bool useSafeArea,
    required RouteSettings? settings,
    required RouteTransitionsBuilder? transitionsBuilder,
    required Duration? duration,
    required bool avoidOverflow,
    required bool flipOnOverflow,
    required Offset offset,
  }) : this._fromPage(
          _AlignedDialog(
            followerAnchor: followerAlignment,
            target: target,
            findTarget: findTarget,
            offset: offset,
            avoidOverflow: avoidOverflow,
            flipOnOverflow: flipOnOverflow,
            useSafeArea: useSafeArea,
            themes: themes,
            child: Builder(builder: builder),
          ),
          barrierColor: barrierColor,
          barrierDismissible: barrierDismissible,
          barrierLabel: barrierLabel ?? kDefaultBarrierLabel,
          settings: settings,
          transitionDuration: duration ?? const Duration(milliseconds: 200),
          transitionBuilder: transitionsBuilder ?? _buildFadeTransition,
        );

  AlignedDialogRoute._fromPage(
    this._page, {
    required super.barrierColor,
    required super.barrierDismissible,
    required super.barrierLabel,
    required super.settings,
    required super.transitionDuration,
    required super.transitionBuilder,
  }) : super(pageBuilder: (_, __, ___) => _page);

  final _AlignedDialog _page;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    if (_page.target == null || _page.useSafeArea) {
      return super.buildPage(context, animation, secondaryAnimation);
    }
    // On a foldable device, RawDialogRoute only uses the part of the screen on
    // one side of the hinge. The position of the dialog is relative to the
    // whole overlay, and its target can be on the other side.
    return Semantics(scopesRoute: true, explicitChildNodes: true, child: _page);
  }
}

/// The page of an [AlignedDialogRoute].
class _AlignedDialog extends StatefulWidget {
  const _AlignedDialog({
    required this.followerAnchor,
    required this.target,
    required this.findTarget,
    required this.offset,
    required this.avoidOverflow,
    required this.flipOnOverflow,
    required this.useSafeArea,
    required this.themes,
    required this.child,
  });

  final Alignment followerAnchor;

  /// The points of the target when the dialog was opened.
  final _TargetPoints? target;

  /// Returns the current points of the target, or null if it has none.
  final _TargetPoints? Function()? findTarget;

  final Offset offset;
  final bool avoidOverflow;
  final bool flipOnOverflow;
  final bool useSafeArea;
  final CapturedThemes? themes;
  final Widget child;

  @override
  State<_AlignedDialog> createState() => _AlignedDialogState();
}

class _AlignedDialogState extends State<_AlignedDialog>
    with WidgetsBindingObserver {
  late _TargetPoints? _target = widget.target;

  /// Whether [_followTarget] runs after the current or next frame.
  bool _isFollowing = false;

  /// Whether another route is on top of the dialog.
  bool _isCovered = false;

  /// Whether the metrics changed while the dialog was covered. If the route on
  /// top is opaque, the target was not laid out with the new metrics.
  bool _changedWhileCovered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCovered = !(ModalRoute.isCurrentOf(context) ?? true);
    if (!_isCovered && _changedWhileCovered) {
      _changedWhileCovered = false;
      _scheduleFollowTarget();
    }
  }

  @override
  void didChangeMetrics() {
    _changedWhileCovered = _isCovered;
    _scheduleFollowTarget();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _scheduleFollowTarget() {
    if (_isFollowing || widget.findTarget == null) {
      return;
    }
    _isFollowing = true;
    // The new position of the target is only known after the layout.
    WidgetsBinding.instance.addPostFrameCallback(_followTarget);
  }

  void _followTarget(Duration _) {
    _isFollowing = false;
    if (!mounted) {
      return;
    }
    final _TargetPoints? target = widget.findTarget!();
    final bool hasMoved = target != null && target != _target;
    if (hasMoved) {
      setState(() => _target = target);
    }
    // The target can move for longer than the metrics change, for example if it
    // is in a Material Dialog, which animates its padding.
    if (hasMoved || SchedulerBinding.instance.transientCallbackCount > 0) {
      _scheduleFollowTarget();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget dialog = Builder(builder: _buildLayout);
    dialog = widget.themes?.wrap(dialog) ?? dialog;
    if (widget.useSafeArea) {
      dialog = SafeArea(child: dialog);
    }
    return dialog;
  }

  Widget _buildLayout(BuildContext context) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final Size screen = mediaQuery.size;
    final Rect subScreen = _closestSubScreen(mediaQuery, _target?.preferred);

    // The dialog stays out of the insets, so its content must not avoid them a
    // second time.
    MediaQueryData childMediaQuery =
        mediaQuery.removeDisplayFeatures(subScreen).copyWith(
              viewInsets: mediaQuery.viewInsets.copyWith(bottom: 0),
            );
    EdgeInsets insets = EdgeInsets.only(
      top: mediaQuery.padding.top,
      bottom: mediaQuery.padding.bottom + mediaQuery.viewInsets.bottom,
    );
    final EdgeInsets allInsets = mediaQuery.padding + mediaQuery.viewInsets;
    if (widget.avoidOverflow) {
      insets = allInsets;
      childMediaQuery = childMediaQuery.copyWith(
        padding: EdgeInsets.zero,
        viewInsets: EdgeInsets.zero,
      );
    }

    EdgeInsets insideSubScreen(EdgeInsets insets) => EdgeInsets.fromLTRB(
          math.max(insets.left, subScreen.left),
          math.max(insets.top, subScreen.top),
          math.max(insets.right, screen.width - subScreen.right),
          math.max(insets.bottom, screen.height - subScreen.bottom),
        );

    return CustomSingleChildLayout(
      delegate: _AlignedDialogLayout(
        followerAnchor: widget.followerAnchor,
        target: _target,
        offset: widget.offset,
        avoidOverflow: widget.avoidOverflow,
        keyboardHeight: mediaQuery.viewInsets.bottom,
        insets: insideSubScreen(insets),
        flipInsets: widget.flipOnOverflow ? insideSubScreen(allInsets) : null,
      ),
      child: MediaQuery(data: childMediaQuery, child: widget.child),
    );
  }
}

/// The part of the screen that is the closest to [position], if the screen is
/// divided by the hinge of a foldable device. Otherwise, the whole screen.
Rect _closestSubScreen(MediaQueryData mediaQuery, Offset? position) {
  final Rect screen = Offset.zero & mediaQuery.size;
  if (position == null) {
    return screen;
  }

  double distanceTo(Rect rect) {
    final Offset closest = Offset(
      position.dx.clamp(rect.left, rect.right),
      position.dy.clamp(rect.top, rect.bottom),
    );
    return (position - closest).distanceSquared;
  }

  return DisplayFeatureSubScreen.subScreensInBounds(
    screen,
    DisplayFeatureSubScreen.avoidBounds(mediaQuery),
  ).reduce((Rect a, Rect b) => distanceTo(b) < distanceTo(a) ? b : a);
}

/// Positions the dialog inside the route.
class _AlignedDialogLayout extends SingleChildLayoutDelegate {
  _AlignedDialogLayout({
    required this.followerAnchor,
    required this.target,
    required this.offset,
    required this.avoidOverflow,
    required this.keyboardHeight,
    required this.insets,
    required this.flipInsets,
  });

  /// The point of the dialog that is placed on the [target].
  final Alignment followerAnchor;

  /// Where the [followerAnchor] point of the dialog goes, in the coordinate
  /// space of this layout.
  ///
  /// If null, the [followerAnchor] point of the bounds of this layout is used,
  /// which aligns the dialog to those bounds.
  final _TargetPoints? target;

  /// Added to the position of the dialog after aligning it.
  final Offset offset;

  /// Whether to shift the dialog so that it stays inside the bounds of this
  /// layout, deflated by the [insets].
  final bool avoidOverflow;

  /// The height of the part of this layout that is covered by the keyboard,
  /// which the dialog avoids even if [avoidOverflow] is false.
  final double keyboardHeight;

  /// The edges of this layout that are not available to the dialog, which limit
  /// its size.
  final EdgeInsets insets;

  /// The edges of this layout that the dialog flips to the other side of the
  /// [target] for, or null if it always stays on the preferred side.
  final EdgeInsets? flipInsets;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // The dialog can be at most as large as the available part of the route.
    return BoxConstraints.loose(constraints.biggest).deflate(insets);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Offset result = _alignedPosition(size, childSize);
    if (!avoidOverflow) {
      if (keyboardHeight <= 0) {
        return result;
      }
      return Offset(
        result.dx,
        math.min(result.dy, size.height - keyboardHeight - childSize.height),
      );
    }
    // Not using clampDouble: if the dialog is larger than the available space,
    // it is aligned with the right/bottom edge, as it has always been.
    return Offset(
      math.min(
        math.max(result.dx, insets.left),
        size.width - insets.right - childSize.width,
      ),
      math.min(
        math.max(result.dy, insets.top),
        size.height - insets.bottom - childSize.height,
      ),
    );
  }

  /// The position of the dialog before it is shifted.
  Offset _alignedPosition(Size size, Size childSize) {
    final Offset result =
        (target?.preferred ?? followerAnchor.alongSize(size)) -
            followerAnchor.alongSize(childSize) +
            offset;
    final EdgeInsets? flipInsets = this.flipInsets;
    final Offset? flippedPoint = target?.flipped;
    if (flipInsets == null || flippedPoint == null) {
      return result;
    }
    final Offset flipped =
        flippedPoint - (-followerAnchor).alongSize(childSize) - offset;
    final Rect available = flipInsets.deflateRect(Offset.zero & size);
    return Offset(
      _leastOverflow(
        result.dx,
        flipped.dx,
        childSize.width,
        available.left,
        available.right,
      ),
      _leastOverflow(
        result.dy,
        flipped.dy,
        childSize.height,
        available.top,
        available.bottom,
      ),
    );
  }

  /// Returns [flipped] if less of the dialog is outside of [min] and [max] when
  /// it starts there, and [preferred] otherwise.
  static double _leastOverflow(
    double preferred,
    double flipped,
    double extent,
    double min,
    double max,
  ) {
    double overflowAt(double start) =>
        math.max(0, min - start) + math.max(0, start + extent - max);
    // The tolerance keeps a dialog that fits exactly on the preferred side.
    return overflowAt(flipped) < overflowAt(preferred) - precisionErrorTolerance
        ? flipped
        : preferred;
  }

  @override
  bool shouldRelayout(_AlignedDialogLayout oldDelegate) {
    return followerAnchor != oldDelegate.followerAnchor ||
        target != oldDelegate.target ||
        offset != oldDelegate.offset ||
        avoidOverflow != oldDelegate.avoidOverflow ||
        keyboardHeight != oldDelegate.keyboardHeight ||
        insets != oldDelegate.insets ||
        flipInsets != oldDelegate.flipInsets;
  }
}

// Reused by every transition. Unlike a CurvedAnimation, an animation driven by
// a tween does not need to be disposed.
final Animatable<double> _easeOutTween = CurveTween(curve: Curves.easeOut);

Widget _buildFadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(opacity: animation.drive(_easeOutTween), child: child);
}
