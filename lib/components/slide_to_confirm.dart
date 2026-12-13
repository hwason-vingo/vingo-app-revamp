// Figma: Slide to confirm (17:305) — 354x60 brand pill, 52px thumb. Real drag gesture.
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/motion.dart';
import '../ui/primitives.dart';

const double _height = 60, _pad = 4, _thumb = 52;

class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    this.label = 'Slide to place bid',
    required this.onConfirm,
    this.threshold = 0.85,
    this.disabled = false,
    this.resetAfterConfirm = false,
  });
  final String label;
  final VoidCallback onConfirm;

  /// Fraction of the track that must be covered to confirm. Default 0.85.
  final double threshold;
  final bool disabled;

  /// Spring the thumb back to the start after confirming. Default false (stays at the end).
  final bool resetAfterConfirm;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this);
  double _max = 354 - _thumb - _pad * 2;
  bool _done = false;
  double _startX = 0;

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _spring(SpringDescription d) =>
      _x.animateWith(SpringSimulation(d, _x.value, 0, 0, tolerance: rnSpringTolerance));

  void _release(double dx) {
    if (dx / _max >= widget.threshold) {
      _done = true;
      _x
          .animateTo(_max, duration: const Duration(milliseconds: 120), curve: const RnDefaultTimingCurve())
          .whenCompleteOrCancel(() {
        if (!mounted) return;
        widget.onConfirm();
        if (widget.resetAfterConfirm && mounted) {
          _done = false;
          _spring(rnSpringDefault());
        }
      });
    } else {
      _spring(rnSpring(bounciness: 6));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(builder: (context, box) {
      final trackW = box.maxWidth.isFinite ? box.maxWidth : 354.0;
      _max = (trackW - _thumb - _pad * 2).clamp(1, double.infinity);
      final enabled = !widget.disabled;
      return Semantics(
        label: widget.label,
        slider: true,
        onTap: enabled ? widget.onConfirm : null,
        child: Opacity(
          opacity: widget.disabled ? 0.4 : 1,
          child: Container(
            height: _height,
            width: trackW,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: c.bgBrand, borderRadius: BorderRadius.circular(Radii.full)),
            child: AnimatedBuilder(
              animation: _x,
              builder: (context, _) {
                final x = _x.value;
                final labelOpacity = (1 - x / (_max * 0.6)).clamp(0.0, 1.0);
                return Stack(children: [
                  // Label is centred across the whole track (Figma 17:310).
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: labelOpacity,
                        child: Center(child: VText(widget.label, variant: T.labelButton, color: c.textOnBrand)),
                      ),
                    ),
                  ),
                  Positioned(
                    left: _pad,
                    top: _pad,
                    child: Transform.translate(
                      offset: Offset(x, 0),
                      child: RawGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        gestures: {
                          _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
                            () => _EagerPan(),
                            (r) => r
                              ..onStart = (d) {
                                if (!enabled || _done) return;
                                _x.stop();
                                _startX = d.globalPosition.dx;
                              }
                              ..onUpdate = (d) {
                                if (!enabled || _done) return;
                                _x.value = (d.globalPosition.dx - _startX).clamp(0.0, _max);
                              }
                              ..onEnd = (d) {
                                if (!enabled || _done) return;
                                _release(_x.value);
                              }
                              ..onCancel = () {
                                if (!enabled || _done) return;
                                _spring(rnSpringDefault());
                              },
                          ),
                        },
                        child: Container(
                          width: _thumb,
                          height: _thumb,
                          decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(26)),
                          alignment: Alignment.center,
                          child: VIcon('arrow-right', size: 22, color: c.iconBrand),
                        ),
                      ),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ),
      );
    });
  }
}

/// Claims the pointer on touch-down (RN PanResponder `onStartShouldSetPanResponder` + no termination),
/// so a surrounding scroll view cannot steal the drag.
class _EagerPan extends PanGestureRecognizer {
  _EagerPan() : super(allowedButtonsFilter: (_) => true) {
    dragStartBehavior = DragStartBehavior.down;
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'eager pan';
}
