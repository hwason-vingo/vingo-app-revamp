import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'pdp_kit.dart';
import 'pdp_model.dart';
import 'pdp_sheets.dart';

/// Full-screen PDP pages (Figma "Dev handoff PDP"): photos (04, 05), video (06), add an address
/// (14), review your bid (15), bid placed (16), seller profile (36, 37), checkout (42), pay with
/// (43) and order placed (44). Light only.

/// Status bar + 40 header row (back / close + title).
class _Top extends StatelessWidget {
  const _Top({super.key, this.title, this.line, this.close = false});
  final String? title, line;
  final bool close;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 11, 20, 14),
    child: SizedBox(
      height: 40,
      child: Row(
        children: [
          PdpCircle(icon: close ? '$pdpA/ic_close.svg' : '$pdpV/ic_back.svg', iconSize: close ? 16 : 18, onTap: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
          if (title != null)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title!, style: line == null ? pjs(22, FontWeight.w600, h: 1.2, ls: -0.44) : onest(15)),
                  if (line != null) Text(line!, style: man(13)),
                ],
              ),
            )
          else
            const Spacer(),
        ],
      ),
    ),
  );
}

Widget _page({required Widget child, Widget? bottom}) => AnnotatedRegion<SystemUiOverlayStyle>(
  value: SystemUiOverlayStyle.dark,
  child: ColoredBox(
    color: PdpC.bg,
    child: Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          if (bottom != null) Padding(padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.paddingOf(context).bottom > 0 ? MediaQuery.paddingOf(context).bottom : 34), child: bottom),
        ],
      ),
    ),
  ),
);

// ── 04 / 05 Photos ───────────────────────────────────────────────────────────
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({super.key, required this.photos, this.initial = 0});
  final List<PdpPhoto> photos;
  final int initial;
  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late int _i = widget.initial;
  late final _pc = PageController(initialPage: widget.initial);
  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.photos[_i];
    return _page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: _Top(key: ValueKey(_i), close: true, title: p.title, line: p.line)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: PageView.builder(
                  controller: _pc,
                  itemCount: widget.photos.length,
                  onPageChanged: (i) => setState(() => _i = i),
                  itemBuilder: (_, i) => InteractiveViewer(
                    maxScale: 4,
                    child: Stack(fit: StackFit.expand, children: [
                      Image.asset(widget.photos[i].asset, fit: BoxFit.cover),
                      if (i == widget.photos.length - 1)
                        Center(
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: PdpC.bg, width: 2)),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 62,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pressable(
                onTap: () => _pc.animateToPage(i, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: i == _i ? PdpC.blue : const Color(0x00000000), width: 2)),
                  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(widget.photos[i].asset, fit: BoxFit.cover)),
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 70),
        ],
      ),
    );
  }
}

// ── 06 Video playing ─────────────────────────────────────────────────────────
class VideoPage extends StatefulWidget {
  const VideoPage({super.key});
  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 24))..forward();
  bool _sound = true;
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  String _mmss(double s) => '0:${s.floor().toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => _page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Top(close: true, title: 'See it fly', line: null),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: AnimatedBuilder(
                animation: _t,
                // A still stands in for the real video; a slow drift sells the motion.
                builder: (_, c) => Transform.scale(scale: 1.04 + 0.06 * _t.value, alignment: Alignment(0, -0.2 + 0.2 * _t.value), child: c),
                child: Image.asset('$pdpV/video.jpg', fit: BoxFit.cover, width: double.infinity),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: AnimatedBuilder(
            animation: _t,
            builder: (_, _) => Column(
              children: [
                SizedBox(
                  height: 12,
                  child: LayoutBuilder(
                    builder: (_, c) => Stack(children: [
                      Positioned(left: 0, right: 0, top: 5, height: 3, child: DecoratedBox(decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(2)))),
                      Positioned(left: 0, width: c.maxWidth * _t.value, top: 5, height: 3, child: DecoratedBox(decoration: BoxDecoration(color: PdpC.blue, borderRadius: BorderRadius.circular(2)))),
                      Positioned(left: c.maxWidth * _t.value - 6, top: 0, child: Container(width: 12, height: 12, decoration: const BoxDecoration(color: PdpC.blue, shape: BoxShape.circle))),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [Text(_mmss(24 * _t.value), style: man(13)), const Spacer(), Text('0:24', style: man(13))]),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.paddingOf(context).bottom + 40),
          child: Row(
            children: [
              Pressable(
                onTap: () => setState(() => _t.isAnimating ? _t.stop() : (_t.isCompleted ? _t.forward(from: 0) : _t.forward())),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: PdpC.blue, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: _t.isAnimating
                      ? Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 2; i++) Container(width: 5, height: 18, margin: const EdgeInsets.symmetric(horizontal: 2.5), decoration: BoxDecoration(color: PdpC.bg, borderRadius: BorderRadius.circular(2)))])
                      : const Padding(padding: EdgeInsets.only(left: 3), child: VSvg('$pdpV/ic_play.svg', size: 22, color: PdpC.bg)),
                ),
              ),
              const Spacer(),
              Pressable(
                onTap: () => setState(() => _sound = !_sound),
                child: Opacity(opacity: _sound ? 1 : 0.4, child: const _RoundIcon(icon: '$pdpV/ic_sound.svg')),
              ),
              const SizedBox(width: 10),
              const _RoundIcon(icon: '$pdpV/ic_video.svg'),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon});
  final String icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: const BoxDecoration(color: PdpC.blue50, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: VSvg(icon, size: 18, color: PdpC.ink),
  );
}

// ── 14 Add an address ────────────────────────────────────────────────────────
class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});
  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  int _as = 0;
  final _fields = [
    ('Pincode', '560102', TextEditingController(text: '560102')),
    ('Flat or house number', 'For example, 12', TextEditingController()),
    ('Street and area', 'For example, 4th Cross, HSR Layout', TextEditingController()),
    ('Phone for delivery', '10 digits', TextEditingController()),
  ];
  final _focus = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    for (final f in _focus) {
      f.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.$3.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Top(title: 'Add an address'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            children: [
              Pressable(
                onTap: () => _fields[0].$3.text = '560102',
                child: Row(children: [
                  const Art3d(PdpArt.pin, size: 32),
                  const SizedBox(width: 11),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Use my current location', style: onest(14)), Text('Or fill it in below', style: man(13))])),
                  const VSvg('$pdpV/ic_chev18.svg', size: 16, color: PdpC.ink),
                ]),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < _fields.length; i++) ...[
                Text(_fields[i].$1, style: onest(12)),
                const SizedBox(height: 6),
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _focus[i].hasFocus ? PdpC.blue : PdpC.line, width: 1.5),
                  ),
                  alignment: Alignment.centerLeft,
                  child: EditableText(
                    controller: _fields[i].$3,
                    focusNode: _focus[i],
                    style: man(14, c: PdpC.ink),
                    cursorColor: PdpC.blue,
                    backgroundCursorColor: PdpC.text3,
                    keyboardType: i == 0 || i == 3 ? TextInputType.number : TextInputType.text,
                  ),
                ),
                if (_fields[i].$3.text.isEmpty && !_focus[i].hasFocus)
                  Transform.translate(offset: const Offset(19, -33), child: IgnorePointer(child: Text(_fields[i].$2, style: man(14, c: PdpC.text3))))
                else
                  const SizedBox(height: 0),
                SizedBox(height: _fields[i].$3.text.isEmpty && !_focus[i].hasFocus ? 0 : 14),
              ],
              Text('Save as', style: onest(12)),
              const SizedBox(height: 6),
              Row(children: [
                for (var i = 0; i < 3; i++) ...[
                  Pressable(
                    onTap: () => setState(() => _as = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: i == _as ? PdpC.tint : PdpC.blue50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: i == _as ? PdpC.blue : const Color(0x00000000), width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(const ['Home', 'Work', 'Other'][i], style: onest(13)),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ]),
            ],
          ),
        ),
      ],
    ),
    bottom: PdpButton(label: 'Save address', onTap: () => Navigator.of(context).pop(true)),
  );
}

// ── 15 Review your bid ───────────────────────────────────────────────────────
/// Pops with the placed amount once "Slide to place bid" completes.
class PdpReviewBidPage extends StatefulWidget {
  const PdpReviewBidPage({super.key, required this.listing, required this.amount, required this.onEdit});
  final PdpListing listing;
  final int amount;

  /// Edit opens Place a bid again on top of this page and returns the new amount.
  final Future<int?> Function(int current) onEdit;

  @override
  State<PdpReviewBidPage> createState() => _ReviewBidPageState();
}

class _ReviewBidPageState extends State<PdpReviewBidPage> {
  late int _a = widget.amount;
  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    Widget money(String a, String b, {bool total = false}) => Padding(
      padding: EdgeInsets.symmetric(vertical: total ? 9 : 5),
      child: Row(children: [
        Expanded(child: Text(a, style: total ? onest(14) : man(13, c: PdpC.text2))),
        Text(b, style: total ? pjs(18, FontWeight.w700, h: 1.2, ls: -0.36) : pjs(14, FontWeight.w600, h: 17 / 14)),
      ]),
    );
    return _page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Top(title: 'Review your bid'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              children: [
                PdpProductLine(photo: l.thumb, title: l.title, line: 'Like new, asking ${pdpRs(l.price)}'),
                const SizedBox(height: 14),
                Text('Your bid', style: man(13)),
                Row(children: [
                  Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 200), layoutBuilder: (c, p) => Stack(alignment: Alignment.centerLeft, children: [...p, ?c]), child: Text(pdpRs(_a), key: ValueKey(_a), style: pjs(32, FontWeight.w700, h: 39 / 32, ls: -0.96)))),
                  Pressable(
                    onTap: () async {
                      final v = await widget.onEdit(_a);
                      if (v != null && mounted) setState(() => _a = v.clamp(100, l.price - 100));
                    },
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(17)),
                      alignment: Alignment.center,
                      child: Text('Edit', style: onest(13)),
                    ),
                  ),
                ]),
                const PdpRule(),
                const PdpRow(lead: Art3d(PdpArt.home, size: 32), gap: 11, title: 'Home', line: '12, 4th Cross, HSR Layout, 560102', trailing: VSvg('$pdpV/ic_chev18.svg', size: 16, color: PdpC.ink)),
                const SizedBox(height: 12),
                const PdpRow(lead: Art3d(PdpArt.truck, size: 32), gap: 11, title: 'At your door 2 days after you pay', line: 'Vingo checks it before it comes to you'),
                const PdpRule(),
                money('Your bid', pdpRs(_a)),
                const PdpFreeDelivery(),
                money('Total if it’s picked', pdpRs(_a), total: true),
                const PdpRule(),
                const PdpRow(lead: Art3d(PdpArt.shield, size: 32), gap: 11, title: 'Nothing is charged now', line: 'If Farhan picks your bid, you have 48 hours to pay. You can withdraw until then.'),
              ],
            ),
          ),
        ],
      ),
      bottom: PdpSlider(label: 'Slide to place bid', onDone: () async => Navigator.of(context).pop(_a)),
    );
  }
}

// ── 16 Bid placed / 44 Order placed ──────────────────────────────────────────
class _Done extends StatefulWidget {
  const _Done({required this.title, required this.line, required this.l, required this.productLine, required this.steps, required this.secondary, required this.primary});
  final String title, line, productLine;
  final PdpListing l;
  final List<(String, String, String)> steps;
  final (String, String) secondary, primary; // label, result
  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _in(double from, Widget child) => AnimatedBuilder(
    animation: _c,
    builder: (_, c) {
      final t = Curves.easeOutCubic.transform(((_c.value - from) / 0.45).clamp(0.0, 1.0));
      return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: c));
    },
    child: child,
  );

  @override
  Widget build(BuildContext context) => _page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 11, 20, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: PdpCircle(icon: '$pdpA/ic_close.svg', iconSize: 16, onTap: () => Navigator.of(context).pop()),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            physics: const BouncingScrollPhysics(),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, c) => Transform.scale(scale: Curves.elasticOut.transform((_c.value / 0.7).clamp(0.0, 1.0)), child: c),
                  child: const Art3d(PdpArt.check, size: 64),
                ),
              ),
              const SizedBox(height: 14),
              _in(0.15, Text(widget.title, style: pjs(26, FontWeight.w600, h: 1.2, ls: -0.52))),
              _in(0.2, Text(widget.line, style: man(14))),
              const SizedBox(height: 18),
              _in(0.28, PdpProductLine(photo: widget.l.thumb, title: widget.l.title, line: widget.productLine)),
              const PdpRule(),
              _in(0.36, Text('What happens next', style: pdpTitleL)),
              const SizedBox(height: 12),
              _in(0.42, PdpSteps(steps: widget.steps)),
            ],
          ),
        ),
      ],
    ),
    bottom: Row(children: [
      Expanded(flex: 4, child: PdpButton(label: widget.secondary.$1, secondary: true, onTap: () => Navigator.of(context).pop(widget.secondary.$2))),
      const SizedBox(width: 10),
      Expanded(flex: 6, child: PdpButton(label: widget.primary.$1, onTap: () => Navigator.of(context).pop(widget.primary.$2))),
    ]),
  );
}

/// 16 Your bid is in. Pops 'similar' or 'back'.
class BidPlacedPage extends StatelessWidget {
  const BidPlacedPage({super.key, required this.listing, required this.amount, this.highest = true});
  final PdpListing listing;
  final int amount;
  final bool highest;
  @override
  Widget build(BuildContext context) => _Done(
    title: 'Your bid is in',
    line: highest ? '${pdpRs(amount)}, the highest of 7' : '${pdpRs(amount)}, one of 7 bids',
    l: listing,
    productLine: 'Like new, from Farhan',
    steps: const [
      (PdpArt.handshake, 'Farhan picks one bid', 'We’ll tell you either way'),
      (PdpArt.securePay, 'You pay if it’s yours', 'Within 48 hours'),
      (PdpArt.shield, 'Vingo checks it', 'Before it comes to you'),
      (PdpArt.home, 'You check it at your door', 'Not as described? Reject it'),
    ],
    secondary: ('Similar drones', 'similar'),
    primary: ('Back to the drone', 'back'),
  );
}

/// 44 It’s yours. Pops 'home' or 'track'.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.listing, required this.amount});
  final PdpListing listing;
  final int amount;
  @override
  Widget build(BuildContext context) => _Done(
    title: 'It’s yours',
    line: '${pdpRs(amount)} paid. At your door Sat, 2 Jan.',
    l: listing,
    productLine: 'Like new, from Farhan',
    steps: const [
      (PdpArt.package, 'We collect it from Farhan', 'Fri, 1 Jan'),
      (PdpArt.shield, 'Vingo checks it', 'Fri, 1 Jan'),
      (PdpArt.home, 'You check it at your door', 'Sat, 2 Jan'),
    ],
    secondary: ('Go home', 'home'),
    primary: ('Track order', 'track'),
  );
}

// ── 42 Checkout / 43 Pay with ────────────────────────────────────────────────
const _methods = [
  ('UPI', 'GPay, PhonePe, Paytm and more', 'GPay'),
  ('Card', 'Credit or debit', 'Card'),
  ('Net banking', '', 'Net banking'),
  ('Wallet', '', 'Wallet'),
];

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.listing, required this.amount, this.failFirst = false});
  final PdpListing listing;
  final int amount;

  /// Debug: the first payment fails (45).
  final bool failFirst;
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _m = 0;
  late bool _fail = widget.failFirst;

  Future<void> _change() async {
    final m = await pushPage<int>(context, PayWithPage(selected: _m));
    if (m != null && mounted) setState(() => _m = m);
  }

  Future<void> _pay() async {
    if (_fail) {
      _fail = false;
      final r = await PdpSheets(context, widget.listing).paymentFailed();
      if (r == 'change') await _change();
      return;
    }
    final r = await fadePage<String>(context, OrderPlacedPage(listing: widget.listing, amount: widget.amount));
    if (mounted) Navigator.of(context).pop(r ?? 'back');
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    final m = _methods[_m];
    Widget money(String a, String b, {bool total = false}) => Padding(
      padding: EdgeInsets.symmetric(vertical: total ? 9 : 5),
      child: Row(children: [
        Expanded(child: Text(a, style: total ? onest(14) : man(13, c: PdpC.text2))),
        Text(b, style: total ? pjs(18, FontWeight.w700, h: 1.2, ls: -0.36) : pjs(14, FontWeight.w600, h: 17 / 14)),
      ]),
    );
    return _page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Top(title: 'Checkout'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              children: [
                PdpProductLine(photo: l.thumb, title: l.title, line: 'Like new, from Farhan'),
                const PdpRule(),
                const PdpRow(lead: Art3d(PdpArt.home, size: 32), gap: 11, title: 'Home', line: '12, 4th Cross, HSR Layout, 560102'),
                const SizedBox(height: 12),
                const PdpRow(lead: Art3d(PdpArt.truck, size: 32), gap: 11, title: 'Sat, 2 Jan', line: 'Vingo checks it on Fri, 1 Jan'),
                const SizedBox(height: 12),
                PdpRow(
                  lead: const Art3d(PdpArt.securePay, size: 32),
                  gap: 11,
                  title: m.$1,
                  line: m.$3,
                  trailing: Pressable(onTap: _change, child: Text('Change', style: onest(13, c: PdpC.blue600))),
                ),
                const PdpRule(),
                money('Price', pdpRs(widget.amount)),
                const PdpFreeDelivery(),
                money('You pay', pdpRs(widget.amount), total: true),
                const PdpRule(),
                const PdpRow(lead: Art3d(PdpArt.returns, size: 32), gap: 11, title: 'Not as described? Reject it', line: 'Full refund if you reject it at your door'),
              ],
            ),
          ),
        ],
      ),
      bottom: PdpSlider(label: 'Slide to pay ${pdpRs(widget.amount)}', onDone: _pay),
    );
  }
}

class PayWithPage extends StatefulWidget {
  const PayWithPage({super.key, this.selected = 0});
  final int selected;
  @override
  State<PayWithPage> createState() => _PayWithPageState();
}

class _PayWithPageState extends State<PayWithPage> {
  late int _m = widget.selected;
  static const _icons = ['$pdpV/ic_battery.svg', '$pdpV/ic_bill.svg', '$pdpV/ic_bill.svg', '$pdpV/ic_bill.svg'];
  @override
  Widget build(BuildContext context) => _page(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Top(title: 'Pay with'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (var i = 0; i < _methods.length; i++)
                Pressable(
                  onTap: () => setState(() => _m = i),
                  scale: 0.99,
                  child: SizedBox(
                    height: 56,
                    child: Row(children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(14.3)),
                        alignment: Alignment.center,
                        child: VSvg(_icons[i], size: 18, color: PdpC.ink),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_methods[i].$1, style: onest(14)),
                          if (_methods[i].$2.isNotEmpty) Text(_methods[i].$2, style: man(13)),
                        ]),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _m == i ? PdpC.blue : PdpC.text3, width: _m == i ? 5.5 : 1.5)),
                      ),
                    ]),
                  ),
                ),
              const SizedBox(height: 12),
              Text('No cash on delivery.', style: man(12)),
            ],
          ),
        ),
      ],
    ),
    bottom: PdpButton(label: 'Use ${_methods[_m].$1}', onTap: () => Navigator.of(context).pop(_m)),
  );
}

// ── 36 / 37 Seller profile ───────────────────────────────────────────────────
class SellerProfilePage extends StatefulWidget {
  const SellerProfilePage({super.key, this.reviews = false, required this.onAsk, required this.onVerified});
  final bool reviews;
  final Future<void> Function() onAsk, onVerified;
  @override
  State<SellerProfilePage> createState() => _SellerProfilePageState();
}

class _SellerProfilePageState extends State<SellerProfilePage> {
  late bool _reviews = widget.reviews;
  static const _items = [
    ('DJI Mini 3', 32000, 'Like new', '$pdpV/hero.jpg'),
    ('35mm f/1.4 lens', 21000, 'Like new', '$pdpV/img6.jpg'),
    ('Gaming keyboard', 3900, 'Good', '$pdpV/img7.jpg'),
    ('ThinkPad X1', 24000, 'Good', '$pdpV/img8.jpg'),
  ];

  @override
  Widget build(BuildContext context) => _page(
    child: ListView(
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      children: [
        const _Top(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                ClipOval(child: Image.asset('$pdpV/farhan.jpg', width: 72, height: 72, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('Farhan', style: pjs(22, FontWeight.w600, h: 1.2, ls: -0.44)),
                      const SizedBox(width: 6),
                      Pressable(onTap: widget.onVerified, child: const VSvg('$pdpV/ic_seal.svg', size: 18)),
                    ]),
                    Text('KYC and phone verified', style: man(13)),
                    Text('2 months on Vingo', style: man(13)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              const PdpSellerStats(),
              const SizedBox(height: 14),
              PdpAskRow(onAsk: widget.onAsk),
              const SizedBox(height: 18),
              Row(children: [
                _tab('Selling 4', !_reviews, () => setState(() => _reviews = false)),
                const SizedBox(width: 6),
                _tab('Reviews 11', _reviews, () => setState(() => _reviews = true)),
              ]),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: _reviews
                    ? const PdpReviewList(key: ValueKey('r'))
                    : GridView.count(
                        key: const ValueKey('s'),
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 10,
                        childAspectRatio: 176 / 220,
                        children: [
                          for (final it in _items)
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              AspectRatio(aspectRatio: 1, child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset(it.$4, fit: BoxFit.cover))),
                              const SizedBox(height: 6),
                              Text(it.$1, maxLines: 1, style: man(13, c: PdpC.ink)),
                              Row(children: [Text(pdpRs(it.$2), style: pjs(14, FontWeight.w700, h: 1.26)), const SizedBox(width: 6), Text(it.$3, style: onest(12, c: PdpC.blue600))]),
                            ]),
                        ],
                      ),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 30),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _tab(String t, bool on, VoidCallback onTap) => Pressable(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: on ? PdpC.blue : PdpC.blue50, borderRadius: BorderRadius.circular(17)),
      alignment: Alignment.center,
      child: Text(t, style: onest(13, c: on ? PdpC.bg : PdpC.ink)),
    ),
  );
}

/// Delivery line on Review your bid (15) and Checkout (42): struck ₹249, then "Free" in bold blue.
class PdpFreeDelivery extends StatelessWidget {
  const PdpFreeDelivery({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: Text('Delivery', style: man(13, c: PdpC.text2))),
        Text('₹249', style: pjs(13, FontWeight.w500, h: 18 / 13).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PdpC.ink)),
        Text(' ', style: onest(13)),
        Text('Free', style: onest(15, c: PdpC.blue600)),
      ],
    ),
  );
}
