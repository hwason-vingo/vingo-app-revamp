import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'bids_kit.dart';
import 'bids_order.dart';
import 'bids_thread.dart';

// Bids (mock) — one chat per product (Figma "Bids" 3379:2372: Flow 2, Wait, Bid, Away, Pay, Order).
// No bottom sheets, no summary, no checkout, no address page: chat → one payment screen → placed →
// back in the chat. All replies below are SCRIPTED locally.
//
// TODO(before launch): "Someone bid ₹34,500", the seller's replies and the pay-by countdown must be
// driven by real data. ₹249 / ₹199 / 15 min / 9 pm / "Tuesday" are placeholders from the design.

/// Every state of the chat that has its own Figma frame (deep link `?page=bids-<name>`).
enum ChatStage {
  firstBid, // 3402:1470
  sent, // 3419:1602
  reading, // 3419:1730
  thinking, // 3419:1858
  typing, // 3419:1986
  away, // 3419:2104
  noReply, // 3423:2136
  counter, // 3402:1558
  sliding, // 3419:2321
  atAsk, // 3419:2540
  tooLow, // 3419:2761
  priceDrop, // 3419:2984
  finalPrice, // 3419:3164
  offline, // 3419:3278
  outbid, // 3402:1652
  backInChat, // 3420:1708
  backInFront, // 3420:1840
  agreed, // 3402:1741
  lastMinutes, // 3410:1152
  holdEnded, // 3402:1791
  payFailed, // 3420:2903
  address, // 3427:1824
  paid, // 3402:1839
  onItsWay, // 3427:2327
  atDoor, // 3427:2425
  delivered, // 3427:2534
  quality, // 3420:3089
  foundHome, // 3420:1986
  meera, // 3420:2199
  thread, // 3403:1879 whole thread
  fromList, // list row → chat: ₹34,000 sent, Farhan thinking, then the outbid reply
}

/// One scripted seller (the demo has Farhan's PS5 and Meera's PS5).
class Seller {
  const Seller(this.name, this.photo, this.ask, this.product, this.line);
  final String name, photo, product, line;
  final int ask;
  static final farhan = Seller('Farhan', bidAsset('farhan.jpg'), 40000, bidAsset('ps5.jpg'), 'PS5, asking ₹40,000');
  static final meera = Seller('Meera', bidAsset('meera.jpg'), 35000, bidAsset('like_new.jpg'), 'PS5, asking ₹35,000');
}

const _agreedText = 'works. Pay in 15 minutes and delivery to Home is free.';
const _holdSeconds = 11 * 60 + 42; // 11:42 as drawn
const _deliveryFee = 249, _checkFee = 199; // placeholders (brief)

class BidsChatScreen extends StatefulWidget {
  const BidsChatScreen({super.key, this.stage = ChatStage.firstBid, this.payFails = false});
  final ChatStage stage;

  /// Demo switch: the next payment fails (Figma 3420:2903).
  final bool payFails;

  @override
  State<BidsChatScreen> createState() => _BidsChatScreenState();
}

class _BidsChatScreenState extends State<BidsChatScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _msgs = <Msg>[];
  final _animated = <int>{}; // ids that rise in (added after load)
  final _timers = <Timer>[];

  late Seller _seller = widget.stage == ChatStage.meera ? Seller.meera : Seller.farhan;
  BidTone _page = BidTone.blue, _card = BidTone.blue;

  // Live card values.
  int _min = 28000, _max = 40000, _value = 30000;
  int _amount = 35500;
  int? _seconds; // pay-by countdown
  bool _holdOver = false, _failed = false, _collapsing = false;
  String _deliveryTitle = 'Arrives Tuesday';
  double _progress = 0.08;
  int _round = 0;
  late bool _payFails = widget.payFails;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load(widget.stage);
    WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom(jump: true));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _tick?.cancel();
    _scroll.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ── Script ───────────────────────────────────────────────────────────────────────────────

  String get _hi => 'Hi, it’s ${rupees(_seller.ask)}. What did you have in mind?';
  String _saves(int v) => 'Saves ${rupees(_seller.ask - v)}';

  void _bid(int min, int max, int value, {BidTone tone = BidTone.blue}) {
    _min = min;
    _max = max;
    _value = value;
    _card = tone;
    _msgs.add(CardMsg(CardKind.bid));
  }

  void _pay(int amount, {int? seconds = _holdSeconds, bool failed = false}) {
    _amount = amount;
    _seconds = seconds;
    _failed = failed;
    _holdOver = false;
    _msgs.add(CardMsg(CardKind.pay));
    _startClock();
    _retone();
  }

  void _load(ChatStage s) {
    final f = Seller.farhan;
    _seller = s == ChatStage.meera ? Seller.meera : f;
    final hi = SellerSays(_hi);
    switch (s) {
      case ChatStage.firstBid:
        _msgs.addAll([ListingPhotos([bidAsset('run.jpg'), bidAsset('box.jpg'), bidAsset('scratch.jpg')]), hi]);
        _bid(28000, 40000, 30000);
      case ChatStage.sent:
        _msgs.addAll([hi, MyPrice(30000, sub: _saves(30000)), Label('Sent')]);
      case ChatStage.reading:
        _msgs.addAll([hi, MyPrice(30000, sub: _saves(30000)), Thinking('Farhan is reading your bid')]);
      case ChatStage.thinking:
        _msgs.addAll([hi, MyPrice(30000, sub: _saves(30000)), Thinking('Farhan is thinking it over')]);
      case ChatStage.typing:
        _msgs.addAll([hi, MyPrice(30000, sub: _saves(30000)), Thinking('Farhan is typing')]);
      case ChatStage.away:
        _msgs.addAll([hi, MyPrice(30000, sub: _saves(30000)), SellerSays('I’m away till 9 am. Your bid is the highest so far, I’ll reply first thing.')]);
      case ChatStage.noReply:
        _msgs.addAll([
          MyPrice(35500, sub: _saves(35500)),
          SellerSays('Farhan hasn’t replied yet. Your bid is still in.'),
          SellerSays('Meanwhile, these are close to ₹35,500.'),
          Similar(35500),
        ]);
      case ChatStage.counter:
        _msgs.addAll([MyPrice(30000), MyText('Any scratches?'), SellerPhoto(bidAsset('scratch.jpg'), 'Just one, on the base'), SellerSays('A little low for me. I can do this.', price: 38500)]);
        _round = 1;
        _bid(30000, 38500, 34000);
      case ChatStage.sliding:
        _msgs.addAll([MyPrice(30000), SellerSays('A little low for me. I can do this.', price: 38500)]);
        _round = 1;
        _bid(30000, 38500, 36500);
      case ChatStage.atAsk:
        _msgs.addAll([MyPrice(30000), SellerSays('A little low for me. I can do this.', price: 38500)]);
        _round = 1;
        _bid(30000, 38500, 38500, tone: BidTone.green);
      case ChatStage.tooLow:
        _msgs.addAll([hi, MyPrice(12000), SellerSays('That’s too far off for me. Could you start near ₹30,000?')]);
        _bid(28000, 40000, 30000);
      case ChatStage.priceDrop:
        _msgs.addAll([SellerSays('A little low for me. I can do this.', price: 38500), MyPrice(34000), SellerSays('Fine, ₹1,500 less. Meet me there?', price: 37000)]);
        _round = 1;
        _bid(34000, 37000, 35500);
      case ChatStage.finalPrice:
        _msgs.addAll([SellerSays('Fine, ₹1,500 less. Meet me there?', price: 37000), MyPrice(35000), SellerSays('₹36,000 is the lowest I can go.')]);
        _round = 2;
        _value = 36000;
        _msgs.add(CardMsg(CardKind.take));
      case ChatStage.offline:
        _msgs.addAll([SellerSays('A little low for me. I can do this.', price: 38500), MyPrice(34000, sub: 'Sends when you’re back online', pending: true)]);
      case ChatStage.outbid:
        _msgs.addAll([MyPrice(30000), SellerSays('A little low for me. I can do this.', price: 38500), MyPrice(34000), SellerSays('Someone just bid ₹34,500. Can you go a bit higher?')]);
        _round = 2;
        _bid(34500, 38500, 35500, tone: BidTone.amber);
      case ChatStage.backInChat:
        _msgs.addAll([MyPrice(34000, sub: _saves(34000)), Label('While you were away'), SellerSays('Someone bid ₹34,500. Still want it?')]);
        _round = 2;
        _bid(34500, 38500, 35500, tone: BidTone.amber);
      case ChatStage.backInFront:
        _msgs.addAll([MyPrice(34000), SellerSays('Someone bid ₹34,500. Still want it?'), MyPrice(35500, sub: 'Highest bid, saves ₹4,500'), Thinking('Farhan is thinking it over')]);
        _round = 2;
        _after(const Duration(milliseconds: 2600), () => _agree(35500));
      case ChatStage.agreed:
        _msgs.addAll([MyPrice(34000), SellerSays('Someone just bid ₹34,500. Can you go a bit higher?'), MyPrice(35500), SellerSays('₹35,500 $_agreedText')]);
        _pay(35500);
      case ChatStage.lastMinutes:
        _msgs.addAll([MyPrice(35500), SellerSays('₹35,500 $_agreedText'), SellerPhoto(bidAsset('pack.jpg'), 'Everything’s ready to pack')]);
        _pay(35500, seconds: 118);
      case ChatStage.holdEnded:
        _msgs.addAll([SellerSays('Someone just bid ₹34,500. Can you go a bit higher?'), MyPrice(35500), SellerSays('₹35,500 $_agreedText')]);
        _pay(35500, seconds: 0);
        _endHold(silent: true);
      case ChatStage.payFailed:
        _msgs.addAll([MyPrice(35500), SellerSays('₹35,500 $_agreedText')]);
        _pay(35500, seconds: 9 * 60 + 10, failed: true);
      case ChatStage.address:
        _msgs.addAll([MyPrice(35500), SellerSays('₹35,500 works. Where should it go?'), AddressChoices()]);
        _page = BidTone.green;
      case ChatStage.paid:
        _msgs.addAll([SellerSays('Someone just bid ₹34,500. Can you go a bit higher?'), MyPrice(35500), SellerSays('₹35,500 $_agreedText')]);
        _paidCard();
        _msgs.add(SellerSays('Thanks! Hope you enjoy it.'));
      case ChatStage.onItsWay:
        _msgs.addAll([SellerPhoto(bidAsset('pack.jpg'), 'Packed and picked up'), Label('Monday'), SellerSays('Quality check passed. Both controllers work.')]);
        _deliveryTitle = 'Arrives tomorrow';
        _progress = 0.55;
        _msgs.add(CardMsg(CardKind.delivery));
        _page = _card = BidTone.green;
      case ChatStage.atDoor:
        _msgs.addAll([SellerSays('Quality check passed. Both controllers work.'), Label('Tuesday'), CardMsg(CardKind.door)]);
        _page = _card = BidTone.green;
      case ChatStage.delivered:
        _msgs.addAll([Label('Tuesday'), CardMsg(CardKind.delivered), SellerSays('Thanks! Hope you enjoy it.'), Rating()]);
        _amount = 35500;
        _page = _card = BidTone.green;
      case ChatStage.quality:
        _msgs.addAll([SellerSays('Our quality check found drift on one controller.'), SellerSays('Sorry, I missed that. I’ll take ₹1,500 off.'), CardMsg(CardKind.quality)]);
        _card = BidTone.amber;
      case ChatStage.foundHome:
        _msgs.addAll([MyPrice(35500, sub: _saves(35500)), SellerSays('This one has found a new home.'), SellerSays('These are close to your ₹35,500.'), Similar(35500)]);
      case ChatStage.meera:
        _msgs.addAll([ListingPhotos([bidAsset('like_new.jpg')]), SellerSays('Hi, it’s ₹35,000. Like new, with the box.')]);
        _bid(30000, 35000, 33500);
      case ChatStage.thread:
        _msgs.addAll([
          ListingPhotos([bidAsset('run.jpg'), bidAsset('box.jpg'), bidAsset('scratch.jpg')]),
          hi,
          MyPrice(30000),
          MyText('Any scratches?'),
          SellerPhoto(bidAsset('scratch.jpg'), 'Just one, on the base'),
          SellerSays('A little low for me. I can do this.', price: 38500),
          MyPrice(34000),
          SellerSays('Someone just bid ₹34,500. Can you go a bit higher?'),
          MyPrice(35500),
          SellerSays('₹35,500 $_agreedText'),
        ]);
        _pay(35500);
      case ChatStage.fromList:
        _msgs.addAll([MyPrice(30000), SellerSays('A little low for me. I can do this.', price: 38500), MyPrice(34000, sub: _saves(34000)), Thinking('Farhan is thinking it over')]);
        _round = 1;
        _after(const Duration(milliseconds: 2200), () => _reply(34000));
    }
    _retone();
  }

  /// Page wash follows the state: green once agreed, rose in the last two minutes. Outbid keeps blue.
  void _retone() {
    if (_msgs.whereType<CardMsg>().lastOrNull?.kind != CardKind.pay) return;
    _card = _holdOver ? BidTone.blue : (_failed || (_seconds != null && _seconds! < 120)) ? BidTone.rose : BidTone.green;
    _page = _card;
  }

  void _after(Duration d, VoidCallback f) => _timers.add(Timer(d, () {
    if (mounted) f();
  }));

  void _add(Iterable<Msg> m) {
    setState(() {
      _msgs.removeWhere((e) => e is Thinking || (e is Label && e.text == 'Sent'));
      for (final x in m) {
        _animated.add(x.id);
        _msgs.add(x);
      }
    });
    _toBottom();
  }

  void _toBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (jump || reducedMotion(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(end, duration: const Duration(milliseconds: 420), curve: VMotionOut.curve);
      }
    });
  }

  /// sent → reading (~0.9 s) → thinking (~1.1 s) → typing (~0.9 s) → reply.
  void _waitThen(VoidCallback reply) {
    final name = _seller.name;
    _after(const Duration(milliseconds: 600), () => _add([Thinking('$name is reading your bid')]));
    _after(const Duration(milliseconds: 1500), () => _swapThinking('$name is thinking it over'));
    _after(const Duration(milliseconds: 2600), () => _swapThinking('$name is typing'));
    _after(const Duration(milliseconds: 3500), reply);
  }

  void _swapThinking(String text) {
    setState(() {
      final i = _msgs.indexWhere((e) => e is Thinking);
      if (i >= 0) _msgs[i] = Thinking(text);
      _animated.add(_msgs[i].id);
    });
  }

  // ── Actions ──────────────────────────────────────────────────────────────────────────────

  void _send() {
    if (_collapsing) return;
    final v = _value;
    if (v >= _max && _round > 0) {
      _take(v);
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _collapsing = true);
    _after(Duration(milliseconds: reducedMotion(context) ? 0 : 500), () {
      setState(() {
        _collapsing = false;
        _msgs.removeWhere((e) => e is CardMsg);
        _card = BidTone.blue;
        _page = BidTone.blue;
      });
      _add([MyPrice(v, sub: _saves(v)), Label('Sent')]);
      _waitThen(() => _reply(v));
    });
  }

  void _reply(int v) {
    _round++;
    if (_seller == Seller.meera || v >= 35000 || _round >= 3) {
      _agree(v);
    } else if (_round == 1) {
      _add([SellerSays('A little low for me. I can do this.', price: 38500)]);
      setState(() => _bid(v, 38500, ((v + 38500) / 2 / 500).round() * 500));
      _animated.add(_msgs.last.id);
      _toBottom();
    } else {
      // Scripted competitor. TODO(before launch): real "someone bid" data.
      final other = v + 500;
      _add([SellerSays('Someone just bid ${rupees(other)}. Can you go a bit higher?')]);
      setState(() => _bid(other, 38500, other + 1000, tone: BidTone.amber));
      _animated.add(_msgs.last.id);
      _toBottom();
    }
  }

  void _take(int v) {
    HapticFeedback.mediumImpact();
    setState(() {
      _msgs.removeWhere((e) => e is CardMsg);
      _card = BidTone.blue;
    });
    _add([MyPrice(v, sub: _saves(v))]);
    _after(const Duration(milliseconds: 900), () => _add([Thinking('${_seller.name} is typing')]));
    _after(const Duration(milliseconds: 1900), () => _agree(v));
  }

  void _agree(int v) {
    _add([SellerSays('${rupees(v)} $_agreedText')]);
    setState(() {
      _pay(v);
      _animated.add(_msgs.last.id);
    });
    HapticFeedback.mediumImpact();
    _toBottom();
  }

  void _startClock() {
    _tick?.cancel();
    if (_seconds == null || _seconds == 0) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _seconds == null) return;
      setState(() {
        _seconds = _seconds! - 1;
        if (_seconds! <= 0) {
          _tick?.cancel();
          _endHold();
        }
        _retone();
      });
    });
  }

  /// At 0:00 the free hold ends: the card goes blue with delivery and check added.
  void _endHold({bool silent = false}) {
    _holdOver = true;
    _seconds = null;
    _amount = _amount + _deliveryFee + _checkFee;
    final photo = SellerPhoto(bidAsset('pack.jpg'), 'I’ll hold it till 9 pm');
    final i = _msgs.lastIndexWhere((e) => e is CardMsg);
    if (i >= 0) {
      _msgs.insert(i, photo);
      if (!silent) _animated.add(photo.id);
    }
    _retone();
  }

  Future<void> _openPayment() async {
    HapticFeedback.lightImpact();
    final base = _holdOver ? _amount - _deliveryFee - _checkFee : _amount;
    final r = await pushPage<PayResult>(
      context,
      PaymentScreen(amount: _amount, off: _seller.ask - base, seconds: _seconds, freePerks: !_holdOver, fails: _payFails, sellerName: _seller.name, product: _seller.product, seller: _seller.photo),
    );
    if (!mounted || r == null) return;
    if (r == PayResult.failed) {
      _payFails = false;
      setState(() {
        _failed = true;
        _seconds = _seconds ?? 9 * 60 + 10;
        _retone();
      });
      return;
    }
    // Paid: "It's yours" played on the payment route; back in the same chat.
    _tick?.cancel();
    setState(() {
      _msgs.removeWhere((e) => e is CardMsg);
      _paidCard(animate: true);
    });
    _toBottom();
    _after(const Duration(milliseconds: 1600), () => _add([SellerSays('Thanks! Hope you enjoy it.')]));
  }

  void _paidCard({bool animate = false}) {
    _deliveryTitle = 'Arrives Tuesday';
    _progress = 0.08;
    final c = CardMsg(CardKind.delivery);
    _msgs.add(c);
    if (animate) _animated.add(c.id);
    _page = _card = BidTone.green;
    _seconds = null;
  }

  /// Mock driver: tapping the delivery card moves the order on (on its way → at your door).
  void _advanceDelivery() {
    if (_progress < 0.5) {
      _add([SellerPhoto(bidAsset('pack.jpg'), 'Packed and picked up'), Label('Monday'), SellerSays('Quality check passed. Both controllers work.')]);
      setState(() {
        _msgs.removeWhere((e) => e is CardMsg);
        _deliveryTitle = 'Arrives tomorrow';
        final c = CardMsg(CardKind.delivery);
        _msgs.add(c);
        _animated.add(c.id);
      });
      _after(const Duration(milliseconds: 200), () => setState(() => _progress = 0.55));
    } else {
      setState(() => _msgs.removeWhere((e) => e is CardMsg));
      _add([Label('Tuesday'), CardMsg(CardKind.door)]);
    }
    _toBottom();
  }

  void _looksGood() {
    setState(() => _msgs.removeWhere((e) => e is CardMsg));
    _add([CardMsg(CardKind.delivered)]);
    _after(const Duration(milliseconds: 900), () => _add([SellerSays('Thanks! Hope you enjoy it.'), Rating()]));
  }

  void _somethingWrong() {
    setState(() => _msgs.removeWhere((e) => e is CardMsg));
    _add([MyText('Something’s wrong')]);
    _after(const Duration(milliseconds: 900), () => _add([SellerSays('Our quality check found drift on one controller.')]));
    _after(const Duration(milliseconds: 2000), () {
      _add([SellerSays('Sorry, I missed that. I’ll take ₹1,500 off.'), CardMsg(CardKind.quality)]);
      setState(() => _card = BidTone.amber);
    });
  }

  void _pickAddress(String label) {
    setState(() => _msgs.removeWhere((e) => e is AddressChoices));
    _add([MyText(label)]);
    _after(const Duration(milliseconds: 700), () {
      setState(() => _pay(35500));
      _animated.add(_msgs.last.id);
      _toBottom();
    });
  }

  void _openSimilar(int i) {
    if (i == 0) pushPage(context, const BidsChatScreen(stage: ChatStage.meera));
  }

  /// Typed messages get simple scripted replies.
  void _submitText() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    _input.clear();
    _add([MyText(t)]);
    final l = t.toLowerCase();
    final Msg reply;
    if (l.contains('scratch') || l.contains('condition')) {
      reply = SellerPhoto(bidAsset('scratch.jpg'), 'Just one, on the base');
    } else if (l.contains('box') || l.contains('controller')) {
      reply = SellerSays('Yes, it comes with the box and both controllers.');
    } else if (l.contains('when') || l.contains('deliver') || l.contains('arrive')) {
      reply = SellerSays('It can reach you by Tuesday.');
    } else if (l.contains('thank')) {
      reply = SellerSays('Anytime!');
    } else {
      reply = SellerSays('Sure. Send me your price on the card when you’re ready.');
    }
    _after(const Duration(milliseconds: 500), () => _add([Thinking('${_seller.name} is typing')]));
    _after(const Duration(milliseconds: 1600), () => _add([reply]));
  }

  /// At the seller's price the card (and, per Figma 3419:2540, the page) turns green.
  bool get _atAsk => _round > 0 && _value >= _max && _msgs.lastOrNull is CardMsg && (_msgs.last as CardMsg).kind == CardKind.bid;

  // ── Build ────────────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final top = pad.top - 47; // Figma frames put the status bar at 47
    final bottom = BidsMessageBar.bottomFor(context);
    return ColoredBox(
      color: BC.white,
      child: Stack(
        children: [
          BidWash(tone: _atAsk ? BidTone.green : _page),
          Positioned.fill(
            top: top + 108,
            child: ListView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(20, 10, 20, 110 + bottom),
              children: [
                for (final m in _msgs)
                  Padding(
                    key: ValueKey(m.id),
                    padding: EdgeInsets.only(bottom: 8, top: m is CardMsg ? 6 : 0),
                    child: _animated.contains(m.id) && !reducedMotion(context) ? Entrance(dy: 14, duration: const Duration(milliseconds: 380), child: _msg(m)) : _msg(m),
                  ),
              ],
            ),
          ),
          // Chat fade above the message bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 76 + bottom,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00FFFFFF), BC.white], stops: [0, 0.75]),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: top + 52,
            child: ChatHeader(title: _seller.name, line: _seller.line, product: _seller.product, seller: _seller.photo),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: bottom,
            child: BidsMessageBar(hint: 'Message ${_seller.name}', controller: _input, focus: _focus, onSend: _submitText),
          ),
        ],
      ),
    );
  }

  Widget _msg(Msg m) => switch (m) {
    SellerSays(:final text, :final price) => SellerBubble(text: text, price: price),
    SellerPhoto(:final image, :final caption) => PhotoBubble(image: image, caption: caption),
    ListingPhotos(:final images) => ListingPhotosView(images: images),
    MyPrice(:final price, :final sub, :final pending) => MyBubble(price: price, sub: sub, pending: pending),
    MyText(:final text) => MyBubble(text: text),
    Thinking(:final text) => ThinkingBubble(text: text, seller: _seller.photo),
    Label(:final text) => CenterLabel(text),
    Similar(:final bid) => SimilarRail(bid: bid, onOpen: _openSimilar),
    AddressChoices() => AddressChips(onPick: _pickAddress),
    Rating() => const RatingBubble(),
    CardMsg(:final kind) => Align(alignment: Alignment.centerRight, child: _cardFor(kind)),
  };

  Widget _cardFor(CardKind k) {
    switch (k) {
      case CardKind.bid:
        final atAsk = _atAsk;
        final tone = atAsk ? BidTone.green : (_card == BidTone.amber ? BidTone.amber : BidTone.blue);
        final card = BidCardShell(
          tone: tone,
          child: Column(
            children: [
              CardPrice(price: _value, off: _seller.ask - _value),
              const SizedBox(height: 12),
              WaveSlider(
                min: _min,
                max: _max,
                value: _value,
                tone: tone,
                sellerPhoto: _round > 0 ? _seller.photo : null,
                onChanged: (v) => setState(() => _value = v),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 280,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(rupees(_min), style: bMan(13, c: BC.text2)), Text(rupees(_max), style: bMan(13, c: BC.text2))],
                ),
              ),
              const SizedBox(height: 14),
              CardButton(label: atAsk ? 'Take ${rupees(_value)}' : 'Send bid', onTap: _send),
            ],
          ),
        );
        return _Collapse(collapsing: _collapsing, child: card);
      case CardKind.take:
        return BidCardShell(
          tone: BidTone.blue,
          child: Column(
            children: [
              CardPrice(price: _value, off: _seller.ask - _value),
              const SizedBox(height: 14),
              CardButton(label: 'Take it', onTap: () => _take(_value)),
            ],
          ),
        );
      case CardKind.pay:
        final base = _holdOver ? _amount - _deliveryFee - _checkFee : _amount;
        final urgent = _seconds != null && _seconds! < 120;
        return BidCardShell(
          tone: _card,
          child: Column(
            children: [
              if (_failed) ...[Text('Payment didn’t go through', style: bMan(13, c: BC.text2)), const SizedBox(height: 2)],
              CardPrice(price: _amount, off: _seller.ask - base),
              const SizedBox(height: 6),
              _holdOver ? Perks(delivery: 'Delivery ${rupees(_deliveryFee)}', check: 'Check ${rupees(_checkFee)}') : const Perks(),
              const SizedBox(height: 14),
              CardButton(label: _failed ? 'Try again' : 'Pay now', timer: _seconds == null ? null : clock(_seconds!), pulse: urgent, onTap: _openPayment),
            ],
          ),
        );
      case CardKind.delivery:
        return Pressable(
          scale: 0.98,
          onTap: _advanceDelivery,
          child: BidCardShell(
            tone: BidTone.green,
            child: Column(
              children: [
                Text(_deliveryTitle, style: bPjs(22)),
                const SizedBox(height: 10),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _progress),
                  duration: reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 1400),
                  curve: Curves.easeInOut,
                  builder: (_, p, _) => DeliveryWave(progress: p),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 280,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [for (final t in ['Paid', 'Quality check', 'Your door']) Text(t, style: bMan(13, c: BC.text2))],
                  ),
                ),
              ],
            ),
          ),
        );
      case CardKind.door:
        return BidCardShell(
          tone: BidTone.green,
          child: Column(
            children: [
              Text('Your PS5 is here', style: bPjs(22)),
              const SizedBox(height: 2),
              Text('Look it over before you accept', style: bMan(13, c: BC.text2)),
              const SizedBox(height: 14),
              CardButton(label: 'Looks good', onTap: _looksGood),
              const SizedBox(height: 6),
              Pressable(onTap: _somethingWrong, child: Padding(padding: const EdgeInsets.all(8), child: Text('Something’s wrong', style: bOnest(14)))),
            ],
          ),
        );
      case CardKind.delivered:
        return BidCardShell(
          tone: BidTone.green,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            children: [
              Text('Delivered', style: bMan(13, c: BC.text2)),
              const SizedBox(height: 2),
              // Saving = asking price minus bid, plus the delivery and check that stayed free.
              Text('You saved ${rupees(_seller.ask - 35500 + _deliveryFee + _checkFee)}', style: bPjs(24)),
            ],
          ),
        );
      case CardKind.quality:
        return BidCardShell(
          tone: BidTone.amber,
          child: Column(
            children: [
              CardPrice(price: 34000, off: _seller.ask - 34000),
              const SizedBox(height: 14),
              CardButton(
                label: 'Keep it',
                onTap: () {
                  setState(() => _msgs.removeWhere((e) => e is CardMsg));
                  _add([MyText('I’ll keep it'), SellerSays('Thanks! ₹1,500 is on its way back to you.')]);
                },
              ),
              const SizedBox(height: 6),
              Pressable(
                onTap: () {
                  setState(() => _msgs.removeWhere((e) => e is CardMsg));
                  _add([MyText('Full refund, please'), SellerSays('Done. Your refund is on its way and pickup is free.')]);
                },
                child: Padding(padding: const EdgeInsets.all(8), child: Text('Get a full refund', style: bOnest(14))),
              ),
            ],
          ),
        );
    }
  }
}

/// Send: the card collapses into the price bubble (~500 ms ease in-out).
class _Collapse extends StatelessWidget {
  const _Collapse({required this.collapsing, required this.child});
  final bool collapsing;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: collapsing ? 1 : 0),
    duration: reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 500),
    curve: Curves.easeInOut,
    builder: (_, t, c) => Align(
      alignment: Alignment.bottomRight,
      heightFactor: 1 - 0.72 * t,
      child: Opacity(
        opacity: (1 - t * 1.2).clamp(0.0, 1.0),
        child: Transform.scale(scale: 1 - 0.55 * t, alignment: Alignment.bottomRight, child: c),
      ),
    ),
    child: child,
  );
}

abstract final class VMotionOut {
  static const curve = Cubic(0.22, 1, 0.36, 1);
}

/// The only fixed element: 362 × 60, same as the nav.
class BidsMessageBar extends StatelessWidget {
  const BidsMessageBar({super.key, required this.hint, required this.controller, required this.focus, required this.onSend});
  final String hint;
  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onSend;

  static double bottomFor(BuildContext context) => 20 + (MediaQuery.paddingOf(context).bottom - 20).clamp(0, 100) + MediaQuery.viewInsetsOf(context).bottom;

  @override
  Widget build(BuildContext context) => Container(
    height: 60,
    padding: const EdgeInsets.fromLTRB(24, 4, 4, 4),
    decoration: BoxDecoration(
      color: BC.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: const [BoxShadow(color: Color(0x1F1A1A1A), blurRadius: 28, offset: Offset(0, 10)), BoxShadow(color: Color(0x0F1A1A1A), blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Row(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([controller, focus]),
            builder: (_, _) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (controller.text.isEmpty) IgnorePointer(child: Text(hint, style: bMan(16, c: BC.text3))),
                EditableText(
                  controller: controller,
                  focusNode: focus,
                  style: bMan(16),
                  cursorColor: const Color(0xFF1B8FE8),
                  backgroundCursorColor: BC.text3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                ),
              ],
            ),
          ),
        ),
        Pressable(
          onTap: onSend,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: BC.send,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x0A1A1A1A), blurRadius: 1), BoxShadow(color: Color(0x141A1A1A), blurRadius: 6, offset: Offset(0, 2))],
            ),
            alignment: Alignment.center,
            child: VSvg(bidAsset('ic_arrow_up.svg'), size: 20),
          ),
        ),
      ],
    ),
  );
}
