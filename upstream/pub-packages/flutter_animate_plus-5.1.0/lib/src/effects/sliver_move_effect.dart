import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

/// Translates a sliver's painting in physical logical pixels without changing
/// its scroll or layout extent. Defaults to (0, -16) → (0, 0).
///
/// Use only with a sliver child and sliver-compatible effects. The viewport's
/// clipping, hit-test boundaries and virtualization still apply: translation
/// cannot reveal content that the viewport has not laid out or paints as
/// invisible. Unlike [MoveEffect], this preserves the RenderSliver protocol.
@immutable
class SliverMoveEffect extends Effect<Offset> {
  const SliverMoveEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    Offset? begin,
    Offset? end,
    this.transformHitTests = true,
  }) : super(
         begin: begin ?? (end == null ? MoveEffect.defaultValue : Offset.zero),
         end: end ?? Offset.zero,
       );

  /// Whether pointer hit tests follow the visual translation.
  /// Ancestor hit-test boundaries are unchanged.
  final bool transformHitTests;

  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    if (!begin!.isFinite || !end!.isFinite) {
      throw ArgumentError('SliverMoveEffect offsets must be finite.');
    }
    final animation = buildAnimation(controller, entry);
    return getOptimizedBuilder<Offset>(
      animation: animation,
      builder: (_, __) => _SliverTranslation(
        offset: animation.value,
        transformHitTests: transformHitTests,
        sliver: child,
      ),
    );
  }
}

/// Adds sliver painting translation to Animate or AnimateList.
extension SliverMoveEffectExtensions<T extends AnimateManager<T>> on T {
  T sliverMove({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Offset? begin,
    Offset? end,
    bool transformHitTests = true,
  }) => addEffect(
    SliverMoveEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: begin,
      end: end,
      transformHitTests: transformHitTests,
    ),
  );
}

class _SliverTranslation extends SingleChildRenderObjectWidget {
  const _SliverTranslation({
    required this.offset,
    required this.transformHitTests,
    required Widget sliver,
  }) : super(child: sliver);

  final Offset offset;
  final bool transformHitTests;

  @override
  _RenderSliverTranslation createRenderObject(BuildContext context) =>
      _RenderSliverTranslation(offset, transformHitTests);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverTranslation renderObject,
  ) {
    renderObject
      ..offset = offset
      ..transformHitTests = transformHitTests;
  }
}

class _RenderSliverTranslation extends RenderProxySliver {
  _RenderSliverTranslation(this._offset, this.transformHitTests);

  Offset _offset;
  bool transformHitTests;

  set offset(Offset value) {
    if (_offset == value) return;
    _offset = value;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  double get _mainAxisOffset => switch (applyGrowthDirectionToAxisDirection(
    constraints.axisDirection,
    constraints.growthDirection,
  )) {
    AxisDirection.up => -_offset.dy,
    AxisDirection.down => _offset.dy,
    AxisDirection.left => -_offset.dx,
    AxisDirection.right => _offset.dx,
  };

  double get _crossAxisOffset =>
      constraints.axis == Axis.vertical ? _offset.dx : _offset.dy;

  @override
  void performLayout() {
    super.performLayout();
    // Translation can overflow even when the original child fits. Keep the
    // viewport's clip active throughout playback without relayout per frame.
    geometry = child!.geometry!.copyWith(hasVisualOverflow: true);
  }

  @override
  Rect get paintBounds => child!.paintBounds.shift(_offset);

  @override
  Rect get semanticBounds => child!.semanticBounds.shift(_offset);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child!.geometry!.visible) {
      context.paintChild(child!, offset + _offset);
    }
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    assert(child == this.child);
    transform.translateByDouble(_offset.dx, _offset.dy, 0, 1);
  }

  @override
  double childMainAxisPosition(RenderSliver child) {
    assert(child == this.child);
    return _mainAxisOffset;
  }

  @override
  double childCrossAxisPosition(RenderSliver child) {
    assert(child == this.child);
    return _crossAxisOffset;
  }

  @override
  bool hitTest(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    if (!child!.geometry!.visible) return false;
    // Transform before the child's bounds check, including the PointerEvent
    // transform. The proxy's original bounds must not reject a translated hit.
    final hit = result.addWithAxisOffset(
      paintOffset: transformHitTests ? _offset : null,
      mainAxisOffset: transformHitTests ? _mainAxisOffset : 0,
      crossAxisOffset: transformHitTests ? _crossAxisOffset : 0,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
      hitTest: child!.hitTest,
    );
    if (hit) {
      result.add(
        SliverHitTestEntry(
          this,
          mainAxisPosition: mainAxisPosition,
          crossAxisPosition: crossAxisPosition,
        ),
      );
    }
    return hit;
  }
}
