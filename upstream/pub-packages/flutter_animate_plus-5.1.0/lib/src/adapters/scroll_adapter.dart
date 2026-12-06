import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';

import '../../flutter_animate.dart';

/// Drives an [Animate] animation from a [ScrollController].
///
/// Set [direction] to [Direction.forward] or [Direction.reverse] to
/// only trigger updates when the scroll position increases or decreases respectively.
///
/// [begin] and [end] adjust the pixel range for the scroll to update the animation
/// within. Values `<0` are calculated relative to the end of the scroll.
/// They default to `minScrollExtent` and `maxScrollExtent` respectively.
/// If those endpoints cannot resolve to a finite range, the controller keeps
/// its current progress until a finite range is available. For an infinite list
/// with a finite start, supply a non-negative [end] in pixels. Negative offsets
/// cannot resolve against an infinite end.
///
/// For example, this starts fading/sliding in the text once the list scrolls to
/// 100px, and finishes 200px before the end of the scroll:
///
/// ```
/// ListView(
///   controller: scrollController,
///   children: items,
/// );
/// Text("Hello").animate(
///   adapter: ScrollAdapter(
///     scrollController,
///     begin: 100, // relative to start of scroll
///     end: -200,  // relative to end
///   )
/// ).fadeIn().slide();
/// ```
///
/// See [Adapter] for information on [direction] and [animated].
class ScrollAdapter extends Adapter {
  ScrollAdapter(
    this.scrollController, {
    this.begin,
    this.end,
    bool? animated,
    Direction? direction,
  }) : super(animated: animated, direction: direction);

  /// Resolves a laid-out widget anchor to a [begin]/[end] offset for its
  /// nearest scrollable. Alignment 0 reveals the leading edge, 0.5 centers it,
  /// and 1 reveals the trailing edge. [offset] adds logical scroll pixels.
  ///
  /// Call after layout (for example in a post-frame callback), and recalculate
  /// after content or viewport dimensions change. Returns null when the target
  /// is not laid out or is outside a scrollable, including unbuilt lazy items.
  /// The result is relative to minScrollExtent and clamped to the reachable
  /// range, so negative coordinates are not mistaken for end-relative offsets.
  /// Nested scrollables resolve the nearest viewport only.
  static double? getPosition(
    BuildContext context, {
    double alignment = 0,
    double offset = 0,
  }) {
    if (!alignment.isFinite || alignment < 0 || alignment > 1) {
      throw ArgumentError.value(alignment, 'alignment', 'Must be within 0–1');
    }
    if (!offset.isFinite) {
      throw ArgumentError.value(offset, 'offset', 'Must be finite');
    }
    if (!context.mounted) return null;
    final target = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    if (target == null || !target.attached || scrollable == null) return null;
    if (target is RenderBox && !target.hasSize) return null;
    final viewport = RenderAbstractViewport.maybeOf(target);
    final position = scrollable.position;
    if (viewport == null || !position.hasContentDimensions) return null;
    final minimum = position.minScrollExtent;
    final revealed = viewport.getOffsetToReveal(target, alignment).offset;
    final result = revealed + offset - minimum;
    final extent = position.maxScrollExtent - minimum;
    if (!result.isFinite || extent.isNaN || extent < 0) return null;
    return result.clamp(0.0, extent);
  }

  final ScrollController scrollController;
  final double? begin;
  final double? end;

  @override
  void attach(AnimationController controller) {
    config(
      controller,
      _getValue() ?? controller.value,
      notifier: scrollController,
      listener: () {
        double? value = _getValue();
        if (value != null) updateValue(value);
      },
    );
  }

  double? _getValue() {
    if (!scrollController.hasClients) return null;
    ScrollPosition pos = scrollController.position;
    if (!pos.hasContentDimensions || !pos.hasPixels) return null;
    double min = pos.minScrollExtent, max = pos.maxScrollExtent;
    double minPx = _getPx(begin, min, max, min);
    double maxPx = _getPx(end, min, max, max);
    if (!minPx.isFinite || !maxPx.isFinite || !pos.pixels.isFinite) return null;
    if (minPx == maxPx) return pos.pixels >= maxPx ? 1 : 0;
    final range = maxPx - minPx;
    if (!range.isFinite) return null;
    return ((pos.pixels - minPx) / range).clamp(0.0, 1.0);
  }

  double _getPx(double? val, double min, double max, double def) {
    if (val == null) return def;
    return val + (val < 0 ? max : min);
  }
}
