import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Text in a Figma text style (`T.*`). Colour defaults to the `textPrimary` token.
class VText extends StatelessWidget {
  const VText(
    this.text, {
    super.key,
    this.variant = T.bodyMedium,
    this.color,
    this.maxLines,
    this.align,
    this.underline = false,
    this.weight,
    this.softWrap = true,
  });

  final String text;
  final VType variant;
  final Color? color;

  /// RN `numberOfLines`: truncates with a trailing ellipsis.
  final int? maxLines;
  final TextAlign? align;
  final bool underline;

  /// Weight override (e.g. the active tab label).
  final FontWeight? weight;

  /// false = CSS `white-space: nowrap` (single line, overflow visible).
  final bool softWrap;

  @override
  Widget build(BuildContext context) {
    var style = variant.style(color ?? context.colors.textPrimary);
    if (weight != null) style = style.copyWith(fontWeight: weight);
    if (underline) style = style.copyWith(decoration: TextDecoration.underline, decorationColor: style.color);
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      textAlign: align,
      softWrap: softWrap && maxLines != 1,
      overflow: maxLines != null ? TextOverflow.ellipsis : (softWrap ? null : TextOverflow.visible),
    );
  }
}

/// Builder for a pressed-dependent child (RN `style={({ pressed }) => ...}`).
typedef PressedBuilder = Widget Function(BuildContext context, bool pressed);

/// RN `Pressable`: no ripple / highlight, instant `pressed` state, optional long-press and `hitSlop`.
class Tap extends StatefulWidget {
  const Tap({
    super.key,
    this.onPress,
    this.onLongPress,
    this.hitSlop = 0,
    this.disabled = false,
    this.semanticLabel,
    this.button = true,
    this.child,
    this.builder,
  }) : assert(child != null || builder != null);

  final VoidCallback? onPress;
  final VoidCallback? onLongPress;
  final double hitSlop;
  final bool disabled;
  final String? semanticLabel;
  final bool button;
  final Widget? child;
  final PressedBuilder? builder;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _pressed = false;

  void _set(bool v) {
    if (widget.builder != null && _pressed != v && mounted) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.disabled;
    Widget child = widget.builder?.call(context, _pressed && enabled) ?? widget.child!;
    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: enabled ? widget.onPress ?? () {} : null,
      onLongPress: enabled && widget.onLongPress != null
          ? () {
              _set(false);
              widget.onLongPress!();
            }
          : null,
      onLongPressStart: enabled && widget.onLongPress != null ? (_) => _set(true) : null,
      child: child,
    );
    if (widget.hitSlop > 0) child = HitSlop(slop: widget.hitSlop, child: child);
    return Semantics(
      button: widget.button,
      enabled: enabled,
      label: widget.semanticLabel,
      container: true,
      child: child,
    );
  }
}

/// Expands the touch area beyond the layout bounds (RN `hitSlop`).
class HitSlop extends SingleChildRenderObjectWidget {
  const HitSlop({super.key, required this.slop, super.child});
  final double slop;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHitSlop(slop);

  @override
  void updateRenderObject(BuildContext context, _RenderHitSlop renderObject) => renderObject.slop = slop;
}

class _RenderHitSlop extends RenderProxyBox {
  _RenderHitSlop(this.slop);
  double slop;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final r = Offset.zero & size;
    if (!r.inflate(slop).contains(position)) return false;
    // Clamp into bounds so the child's own hit test accepts the touch.
    final clamped = Offset(position.dx.clamp(0, size.width - 0.01), position.dy.clamp(0, size.height - 0.01));
    final hit = hitTestChildren(result, position: clamped);
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}

/// Asset image with an RN `resizeMode` (cover / contain), sized by its parent or [width]/[height].
class Img extends StatelessWidget {
  const Img(this.asset, {super.key, this.width, this.height, this.fit = BoxFit.cover, this.radius = 0});
  final String asset;
  final double? width, height;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(asset, width: width, height: height, fit: fit, gaplessPlayback: true,
        filterQuality: FilterQuality.medium);
    if (radius > 0) img = ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
    return img;
  }
}

/// Image painted with `mixBlendMode: 'multiply'` against whatever is already drawn beneath it
/// (the 3D object PNGs have white backgrounds that melt into the tinted surfaces).
class MultiplyImage extends StatefulWidget {
  const MultiplyImage(this.asset, {super.key, required this.width, required this.height, this.fit = BoxFit.contain});
  final String asset;
  final double width, height;
  final BoxFit fit;

  @override
  State<MultiplyImage> createState() => _MultiplyImageState();
}

class _MultiplyImageState extends State<MultiplyImage> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _info = info);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(MultiplyImage old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final stream = AssetImage(widget.asset).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(painter: _MultiplyPainter(_info?.image, widget.fit)),
      );
}

class _MultiplyPainter extends CustomPainter {
  _MultiplyPainter(this.image, this.fit);
  final ui.Image? image;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    if (image == null) return;
    paintImage(
      canvas: canvas,
      rect: Offset.zero & size,
      image: image!,
      fit: fit,
      blendMode: BlendMode.multiply,
      filterQuality: FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_MultiplyPainter old) => old.image != image || old.fit != fit;
}

/// Lets a fixed-height box hold content taller than itself, centred and overflowing on both
/// sides like a RN View with `height` + `alignItems: 'center'` (no clipping, no overflow error).
class CenterOverflow extends StatelessWidget {
  const CenterOverflow({super.key, required this.height, required this.child, this.width});
  final double height;
  final double? width;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: width,
        child: OverflowBox(minHeight: 0, maxHeight: double.infinity, alignment: Alignment.center, child: child),
      );
}

/// Row/Column gap helper (RN `gap`).
List<Widget> gapped(double gap, Iterable<Widget> children, {bool horizontal = false}) {
  final out = <Widget>[];
  for (final c in children) {
    if (out.isNotEmpty) out.add(horizontal ? SizedBox(width: gap) : SizedBox(height: gap));
    out.add(c);
  }
  return out;
}
