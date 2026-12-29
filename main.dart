import 'dart:async';
import 'dart:math' as m;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const appVersion = '2.0.1';
const profileUrl = 'https://github.com/saud117/saud117';
const repoUrl = 'https://github.com/saud117/pulse-chords';
const red = Color(0xFFE11D2E);
const reds = [Color(0xFFFF2A3A), Color(0xFFC1121F), Color(0xFFF25C66), Color(0xFFE63946), Color(0xFFA4161A), Color(0xFFFF4D5E), Color(0xFFD00000), Color(0xFFFF3D6E)];
const names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
const insts = ['Synth', 'Piano', 'E-Guitar', 'Flute', 'Violin', 'Organ', 'Strings'];
const styles = ['Pad', 'Strum', 'Pulse', 'Arp'];
const scaleSteps = [0, 2, 4, 5, 7, 9, 11, 12];
const qual = [0, 1, 1, 0, 0, 1, 2, 0];
const minorSteps = [0, 2, 3, 5, 7, 8, 10, 12];
const minorQual = [1, 2, 0, 1, 1, 0, 0, 1];
const tri = [[0, 4, 7], [0, 3, 7], [0, 3, 6], [0, 4, 8], [0, 2, 7], [0, 5, 7], [0, 4, 7, 10], [0, 4, 7, 11], [0, 3, 7, 10]];
const suf = ['', 'm', 'dim', 'aug', 'sus2', 'sus4', '7', 'maj7', 'm7'];
const typeNames = ['Major', 'Minor', 'Dim', 'Aug', 'Sus2', 'Sus4', 'Dom 7', 'Maj 7', 'Min 7'];

/// One chord: root note (0-11), type (index into tri/suf) and octave offset (0 or 12).
class Ch { final int root, type, oct; const Ch(this.root, this.type, this.oct); }

class Inst { final WaveForm w; final double a, sus; final bool sup; const Inst(this.w, this.a, this.sus, [this.sup = false]); }
const instTab = [
  Inst(WaveForm.fSaw, .02, 1), Inst(WaveForm.triangle, .005, .35), Inst(WaveForm.fSquare, .005, .5), Inst(WaveForm.sin, .09, 1),
  Inst(WaveForm.fSaw, .12, 1), Inst(WaveForm.sin, .02, 1), Inst(WaveForm.fSaw, .25, 1, true),
];

/// All audio goes through SoLoud (native C++ engine on AAudio/OpenSL). Dart only schedules notes.
class Ctl extends ChangeNotifier {
  final so = SoLoud.instance;
  final phase = ValueNotifier<double>(0);
  final List<AudioSource> srcs = [];
  final List<DateTime> freeAt = [];
  final Map<SoundHandle, int> slot = {};
  late AudioSource hi, lo, tone;
  SoundHandle? toneH;
  List<SoundHandle> sus = [];
  int act = -1, pit = 0, key = 0, bpm = 96, sig = 4, inst = 0, style = 0, beat = 0, arpStep = 0, lastUs = 0;
  bool metro = false, hold = false, haptics = true, test = false, ready = false;
  SharedPreferences? prefs;
  double vol = .6, att = .02, rel = .6, beatPos = 0;
  final sw = Stopwatch();

  Future<void> init() async {
    await so.init();
    so.setGlobalVolume(vol);
    hi = await so.loadWaveform(WaveForm.sin, false, .25, 1);
    lo = await so.loadWaveform(WaveForm.sin, false, .25, 1);
    tone = await so.loadWaveform(WaveForm.sin, false, .25, 1);
    so.setWaveformFreq(hi, 1600); so.setWaveformFreq(lo, 1000); so.setWaveformFreq(tone, 440);
    await load(0);
    sw.start();
    Timer.periodic(const Duration(milliseconds: 4), (_) => tick());
    ready = true;
    notifyListeners();
  }

  Future<void> load(int i) async {
    for (final s in srcs) { await so.disposeSource(s); }
    srcs.clear(); freeAt.clear(); slot.clear(); inst = i;
    final t = instTab[i];
    for (var k = 0; k < 10; k++) { srcs.add(await so.loadWaveform(t.w, t.sup, .25, 1)); freeAt.add(DateTime(2000)); }
  }

  // ---- naming / frequencies ----
  bool minor = false;
  List<int> get steps => minor ? minorSteps : scaleSteps;
  List<int> get ql => minor ? minorQual : qual;
  bool customOn = false;
  List<Ch>? saved;
  int sel = 0;
  Ch presetCh(int i) { final off = key + steps[i]; return Ch(off % 12, ql[i], off - off % 12); }
  Ch chAt(int i) => customOn ? saved![i] : presetCh(i);
  String nameAt(int i, int p) { final c = chAt(i); return names[(c.root + p) % 12] + suf[c.type]; }
  String nameOf(int i) => nameAt(i, pit);
  String get scale {
    if (!customOn) return '${names[(key + pit) % 12]} ${minor ? 'minor' : 'major'}';
    final c = chAt(0);   // custom set: named after its first note
    return '${names[(c.root + pit) % 12]} ${const [1, 2, 8].contains(c.type) ? 'minor' : 'major'} · custom';
  }
  String get status => act >= 0 ? 'Playing ${nameOf(act)} · ${insts[inst]} · ${styles[style]}' : 'Tap a node to play';
  String get capo => pit > 0 ? 'Capo $pit${act >= 0 ? ' · play ${nameAt(act, 0)} shape' : ''}' : pit < 0 ? 'Down ${-pit} st' : 'No capo';
  List<double> fq(int i) { final c = chAt(i), b = 60 + c.root + c.oct + pit; return [for (final x in tri[c.type]) 440 * m.pow(2, (b + x - 69) / 12).toDouble()]; }

  // ---- voices ----
  Future<SoundHandle?> note(double f, double v) async {
    final now = DateTime.now();
    final k = freeAt.indexWhere((t) => t.isBefore(now));
    if (k < 0 || !ready) return null;
    freeAt[k] = now.add(const Duration(minutes: 10));
    final t = instTab[inst];
    final a = Duration(milliseconds: (m.max(.004, att + t.a) * 1000).round());
    so.setWaveformFreq(srcs[k], f);
    final h = so.play(srcs[k], volume: 0);
    slot[h] = k;
    so.fadeVolume(h, v, a);
    if (t.sus < 1) Timer(a, () { try { so.fadeVolume(h, v * t.sus, const Duration(milliseconds: 1500)); } catch (_) {} });
    return h;
  }

  void off(SoundHandle h, [double? r]) {
    final d = Duration(milliseconds: ((r ?? rel) * 1000).round());
    try { so.fadeVolume(h, 0, d); so.scheduleStop(h, d); } catch (_) {}
    final k = slot.remove(h);
    if (k != null) freeAt[k] = DateTime.now().add(d + const Duration(milliseconds: 150));
  }

  Future<void> pluck(double f, double v, double secs) async {
    final h = await note(f, v);
    if (h != null) Timer(Duration(milliseconds: (secs * 1000).round()), () => off(h, .08));
  }

  Future<void> addSus(double f, int i) async {
    final h = await note(f, 1);
    if (h == null) return;
    if (act != i) { off(h, .06); } else { sus.add(h); }
  }

  void pulse(double v) { for (final f in fq(act)) { pluck(f, v, .7 * 60 / bpm); } }
  void arp() {
    final f = fq(act), k = f.length, len = 2 * k - 2, idx = arpStep % len;
    arpStep++;
    pluck(f[idx < k ? idx : len - idx], 1, .45 * 60 / bpm);
  }

  // ---- play control ----
  void start(int i) {
    if (!ready) return;
    for (final h in sus) { off(h, .06); }
    sus = []; act = i; arpStep = 0;
    final f = fq(i);
    if (style == 0) { for (final x in f) { addSus(x, i); } }
    else if (style == 1) { for (var k = 0; k < f.length; k++) { Future.delayed(Duration(milliseconds: 45 * k), () { if (act == i) addSus(f[k], i); }); } }
    else if (style == 2) { pulse(1); } else { arp(); }
    if (haptics) HapticFeedback.lightImpact();
    notifyListeners();
  }
  void stop() { for (final h in sus) { off(h); } sus = []; act = -1; notifyListeners(); }
  void down(int i) { if (hold || act != i) { start(i); } else { stop(); } }
  void up() { if (hold && act >= 0) stop(); }
  void redo() { if (act >= 0) start(act); }

  // ---- settings ----
  void setPit(int v) { pit = v.clamp(-12, 12); redo(); notifyListeners(); }
  void setKey(int v) { key = v; redo(); notifyListeners(); }
  void setMinor(bool v) { minor = v; redo(); notifyListeners(); }
  void useKey() { customOn = false; redo(); notifyListeners(); }
  void useCustom() { saved ??= List.generate(8, presetCh); customOn = true; redo(); notifyListeners(); }
  void pickChord(int i) { sel = i; notifyListeners(); }
  void setRoot(int r) { final c = saved![sel]; saved![sel] = Ch((r - pit) % 12, c.type, c.oct); redo(); notifyListeners(); }
  void setType(int t) { final c = saved![sel]; saved![sel] = Ch(c.root, t, c.oct); redo(); notifyListeners(); }
  void resetCustom() { saved = List.generate(8, presetCh); redo(); notifyListeners(); }
  void setStyle(int v) { style = v; redo(); notifyListeners(); }
  void setBpm(int v) { bpm = v; notifyListeners(); }
  void setSig(int v) { sig = v; notifyListeners(); }
  void setVol(double v) { vol = v.clamp(0.0, 1.0); so.setGlobalVolume(vol); notifyListeners(); }
  void setAtt(double v) { att = v; notifyListeners(); }
  void setRel(double v) { rel = v; notifyListeners(); }
  void flip(String w) { if (w == 'metro') metro = !metro; if (w == 'hold') hold = !hold; if (w == 'hap') { haptics = !haptics; prefs?.setBool('haptics', haptics); } notifyListeners(); }
  Future<void> setInst(int i) async { ready = false; stop(); await load(i); ready = true; notifyListeners(); }
  Future<void> toggleTest() async {
    test = !test;
    if (test) { toneH = so.play(tone, volume: .3); } else if (toneH != null) { await so.stop(toneH!); }
    notifyListeners();
  }

  // ---- tempo clock (drives beat dots, ring, click, pulse, arp) ----
  void tick() {
    final us = sw.elapsedMicroseconds, dt = (us - lastUs) / 1e6;
    lastUs = us;
    final prev = beatPos;
    beatPos += dt * bpm / 60;
    phase.value = beatPos % 1;
    if (beatPos.floor() != prev.floor()) {
      beat = beatPos.floor() % sig;
      if (metro) { final h = so.play(beat == 0 ? hi : lo, volume: .3); so.scheduleStop(h, const Duration(milliseconds: 25)); }
      if (act >= 0) { if (style == 2) { pulse(beat == 0 ? 1 : .7); } else if (style == 3) { arp(); } }
      notifyListeners();
    } else if ((beatPos * 2).floor() != (prev * 2).floor() && act >= 0 && style == 3) { arp(); }
  }
}

void immersive() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  immersive();
  // If a system bar ever slides in (edge swipe, dialog), hide it again shortly after.
  SystemChrome.setSystemUIChangeCallback((visible) async {
    if (visible) { await Future.delayed(const Duration(seconds: 2)); immersive(); }
  });
  final c = Ctl();
  final prefs = await SharedPreferences.getInstance();
  c.prefs = prefs;
  c.haptics = prefs.getBool('haptics') ?? true; // new installs: ON. A choice the user already saved always wins.
  runApp(MaterialApp(title: 'Pulse Chords', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(colorScheme: const ColorScheme.dark(primary: red), scaffoldBackgroundColor: Colors.black),
    home: Root(c)));
  unawaited(c.init()); // audio loads while the intro plays, so there is no extra wait afterwards
}

class Home extends StatelessWidget {
  final Ctl c;
  const Home(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [Positioned.fill(child: Particles(c)), SafeArea(child: ListenableBuilder(listenable: c, builder: (_, __) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('Scale  ', style: TextStyle(color: Colors.grey, fontSize: 11)),
            Text(c.scale, style: const TextStyle(color: red, fontSize: 18))]),
          Text(c.status, style: const TextStyle(color: Colors.grey, fontSize: 11))])),
        GestureDetector(onTap: () => openSettings(context, c), child: const CircleAvatar(radius: 17, backgroundColor: Color(0x22FFFFFF), child: Text('⚙')))]),
      Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [
        Expanded(child: Nodes(c)), const SizedBox(width: 10),
        SizedBox(width: 56, child: FractionallySizedBox(heightFactor: .7, child: Glass(r: 12, child: Liquid(c))))]))),
      SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [for (var i = 0; i < insts.length; i++) Pill(insts[i], c.inst == i, () => c.setInst(i))])),
      Row(children: [for (var i = 0; i < styles.length; i++) Pill(styles[i], c.style == i, () => c.setStyle(i)), const Spacer(), Pill('Click', c.metro, () => c.flip('metro'))]),
      Glass(r: 18, pad: const EdgeInsets.fromLTRB(12, 10, 12, 4), child: Column(children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Pitch', style: TextStyle(color: Colors.white70)), Text(c.capo, style: const TextStyle(color: Colors.grey, fontSize: 11))])),
        Pill('−', false, () => c.setPit(c.pit - 1)),
        Padding(padding: const EdgeInsets.only(right: 8, bottom: 6), child: Text('${c.pit > 0 ? '+' : ''}${c.pit} st')),
        Pill('+', false, () => c.setPit(c.pit + 1))]),
      Row(children: [
        Pill('3/4', c.sig == 3, () => c.setSig(3)), Pill('4/4', c.sig == 4, () => c.setSig(4)), const Spacer(),
        for (var i = 0; i < c.sig; i++) Container(width: 10, height: 10, margin: const EdgeInsets.only(left: 6, bottom: 6),
          decoration: BoxDecoration(shape: BoxShape.circle, color: i == c.beat ? (i == 0 ? Colors.white : red) : const Color(0xFF2B2B2B)))]),
      Row(children: [
        SizedBox(width: 76, child: Text('${c.bpm} BPM')),
        Expanded(child: Slider(value: c.bpm.toDouble(), min: 40, max: 240, activeColor: red, onChanged: (v) => c.setBpm(v.round())))]),
      ])),
    ]))))]));
}

class Pill extends StatelessWidget {
  final String t; final bool on; final VoidCallback f;
  const Pill(this.t, this.on, this.f, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: f, child: Container(
    margin: const EdgeInsets.only(right: 6, bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
      gradient: on ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF0293A), Color(0xFFC01220)]) : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x33FFFFFF), Color(0x0AFFFFFF)]),
      border: Border.all(color: Colors.white24, width: .5)),
    child: Text(t, style: const TextStyle(fontSize: 13))));
}

class Nodes extends StatelessWidget {
  final Ctl c;
  const Nodes(this.c, {super.key});
  @override
  Widget build(BuildContext context) => Glass(r: 22, child: LayoutBuilder(builder: (_, bc) {
      final w = bc.maxWidth, h = bc.maxHeight;
      Offset p(int i) => Offset(w * (.5 + (i.isEven ? -.22 : .22)), h * ((i + .5) / 8));
      return Stack(children: [
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: NodesPainter(c, p)))),
        for (var i = 0; i < 8; i++) Positioned(left: p(i).dx - 25, top: p(i).dy - 25, child: Listener(
          onPointerDown: (_) => c.down(i), onPointerUp: (_) => c.up(), onPointerCancel: (_) => c.up(),
          child: Container(width: 50, height: 50, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle,
            gradient: RadialGradient(colors: [reds[i], c.act == i ? reds[i] : const Color(0xFF140506)]),
            border: Border.all(color: c.act == i ? Colors.white : reds[i], width: 2),
            boxShadow: [BoxShadow(color: reds[i].withValues(alpha: c.act == i ? .6 : .18), blurRadius: c.act == i ? 18 : 8)]),
            child: Text(c.nameOf(i), style: TextStyle(fontSize: c.nameOf(i).length > 4 ? 11 : 14)))))]);
    }));
}

class NodesPainter extends CustomPainter {
  final Ctl c; final Offset Function(int) p;
  NodesPainter(this.c, this.p) : super(repaint: Listenable.merge([c, c.phase]));
  @override
  void paint(Canvas cv, Size s) {
    for (var i = 0; i < 7; i++) {
      final lit = c.act == i || c.act == i + 1;
      cv.drawLine(p(i), p(i + 1), Paint()..color = lit ? reds[c.act] : Colors.white24..strokeWidth = lit ? 3 : 1.5);
    }
    if (c.act >= 0) {
      final ph = c.phase.value;
      cv.drawCircle(p(c.act), 28 + ph * 40, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = reds[c.act].withValues(alpha: 1 - ph));
    }
  }
  @override
  bool shouldRepaint(covariant NodesPainter o) => true;
}

class Liquid extends StatefulWidget {
  final Ctl c;
  const Liquid(this.c, {super.key});
  @override
  State<Liquid> createState() => _LiquidState();
}

class _LiquidState extends State<Liquid> with SingleTickerProviderStateMixin {
  late final AnimationController t = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  @override
  void dispose() { t.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, bc) {
    void set(double y) => widget.c.setVol(1 - y / bc.maxHeight);
    return GestureDetector(onVerticalDragUpdate: (d) => set(d.localPosition.dy), onTapDown: (d) => set(d.localPosition.dy),
      child: CustomPaint(size: Size.infinite, painter: LiquidPainter(t, widget.c)));
  });
}

class LiquidPainter extends CustomPainter {
  final Animation<double> t; final Ctl c;
  LiquidPainter(this.t, this.c) : super(repaint: Listenable.merge([t, c]));
  @override
  void paint(Canvas cv, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(12));
    cv.clipRRect(r);
    cv.drawRect(Offset.zero & s, Paint()..color = const Color(0x66000000));
    final top = s.height * (1 - c.vol), col = c.act >= 0 ? reds[c.act] : reds[0];
    final path = Path()..moveTo(0, s.height);
    for (double x = 0; x <= s.width; x += 4) { path.lineTo(x, top + m.sin(x * .15 + t.value * 6.283) * 5); }
    path..lineTo(s.width, s.height)..close();
    cv.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [col, const Color(0xFF2A0508)])
      .createShader(Rect.fromLTWH(0, top, s.width, s.height - top + 1)));
    cv.drawRect(Offset.zero & s, Paint()..shader = const LinearGradient(colors: [Color(0x1FFFFFFF), Color(0x05FFFFFF), Color(0x14FFFFFF)]).createShader(Offset.zero & s));
    cv.drawRRect(r, Paint()..style = PaintingStyle.stroke..color = Colors.white24..strokeWidth = 1);
  }
  @override
  bool shouldRepaint(covariant LiquidPainter o) => true;
}

void openSettings(BuildContext ctx, Ctl c) => showModalBottomSheet(context: ctx, backgroundColor: Colors.transparent, isScrollControlled: true,
  builder: (_) => ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
    child: Container(color: const Color(0xCC141414), padding: const EdgeInsets.all(16), child: ListenableBuilder(listenable: c, builder: (_, __) => SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const Text('Chord set', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
        Row(children: [Pill('Key preset', !c.customOn, c.useKey), Pill('Custom chords', c.customOn, c.useCustom)]),
        if (!c.customOn) ...[
          const Text('Scale', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
          Row(children: [Pill('Major', !c.minor, () => c.setMinor(false)), Pill('Minor', c.minor, () => c.setMinor(true))]),
          const Text('Key', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
          Wrap(children: [for (var i = 0; i < 12; i++) Pill(names[i], c.key == i, () => c.setKey(i))]),
        ] else ...[
          const Text('Tap a chord to edit it', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
          Wrap(children: [for (var i = 0; i < 8; i++) Pill(c.nameOf(i), c.sel == i, () => c.pickChord(i))]),
          const Text('Root note', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
          Wrap(children: [for (var r = 0; r < 12; r++) Pill(names[r], (c.chAt(c.sel).root + c.pit) % 12 == r, () => c.setRoot(r))]),
          const Text('Chord type', style: TextStyle(color: Colors.grey, fontSize: 11)), const SizedBox(height: 6),
          Wrap(children: [for (var t = 0; t < typeNames.length; t++) Pill(typeNames[t], c.chAt(c.sel).type == t, () => c.setType(t))]),
          Pill('Reset to key preset chords', false, c.resetCustom),
        ],
        Text('Attack  ${c.att.toStringAsFixed(2)} s', style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Slider(value: c.att, min: .005, max: 1.5, activeColor: red, onChanged: c.setAtt),
        Text('Release  ${c.rel.toStringAsFixed(1)} s', style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Slider(value: c.rel, min: .1, max: 3, activeColor: red, onChanged: c.setRel),
        Row(children: [Pill('Tap to sustain', !c.hold, () => c.flip('hold')), Pill('Hold to play', c.hold, () => c.flip('hold'))]),
        Row(children: [const Expanded(child: Text('Haptics')), Switch(value: c.haptics, activeColor: red, onChanged: (_) => c.flip('hap'))]),
        Pill(c.test ? 'Stop test tone' : 'Play test tone (440 Hz)', c.test, c.toggleTest),
        const SizedBox(height: 12), const Credits(), const SizedBox(height: 12)])))))));

/// Frosted glass panel: blurs whatever is behind it (the moving particles) with a soft highlight edge.
class Glass extends StatelessWidget {
  final Widget child; final double r; final EdgeInsets? pad;
  const Glass({super.key, required this.child, this.r = 20, this.pad});
  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(r), child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
    child: Container(padding: pad, decoration: BoxDecoration(borderRadius: BorderRadius.circular(r),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x2AFFFFFF), Color(0x0AFFFFFF)]),
      border: Border.all(color: const Color(0x38FFFFFF), width: .6)), child: child)));
}

/// Animated background: drifting colour glows (tinted by the playing chord) and floating particles that speed up with tempo.
class Particles extends StatefulWidget {
  final Ctl c;
  const Particles(this.c, {super.key});
  @override
  State<Particles> createState() => _ParticlesState();
}

class _ParticlesState extends State<Particles> with SingleTickerProviderStateMixin {
  final rnd = m.Random(7);
  final tick = ValueNotifier<int>(0);
  late final List<List<double>> ps;
  late final Ticker tk;
  Duration last = Duration.zero;
  double t = 0;

  @override
  void initState() {
    super.initState();
    ps = List.generate(46, (_) => [rnd.nextDouble(), rnd.nextDouble(), .02 + rnd.nextDouble() * .05, 1 + rnd.nextDouble() * 2.2, rnd.nextDouble() * 6.28]);
    tk = createTicker((d) {
      final dt = (d - last).inMicroseconds / 1e6;
      last = d; t += dt;
      final sp = (.6 + widget.c.bpm / 120) * (widget.c.act >= 0 ? 1.8 : 1);
      for (final p in ps) {
        p[1] -= p[2] * dt * sp;
        if (p[1] < -.05) { p[1] = 1.05; p[0] = rnd.nextDouble(); }
      }
      tick.value++;
    })..start();
  }

  @override
  void dispose() { tk.dispose(); tick.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: PartPainter(widget.c, ps, () => t, tick)));
}

class PartPainter extends CustomPainter {
  final Ctl c; final List<List<double>> ps; final double Function() t;
  PartPainter(this.c, this.ps, this.t, Listenable r) : super(repaint: Listenable.merge([r, c]));
  @override
  void paint(Canvas cv, Size s) {
    final col = c.act >= 0 ? reds[c.act] : reds[0], tt = t();
    final pulse = c.act >= 0 ? 1 - c.phase.value : 0.0;
    cv.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF050505));
    for (var k = 0; k < 3; k++) {
      final o = Offset(s.width * (.5 + .4 * m.sin(tt * .3 + k * 2.1)), s.height * (.5 + .35 * m.cos(tt * .24 + k * 1.7)));
      final r = s.shortestSide * (.8 + .1 * k);
      final a = (c.act >= 0 ? .28 : .16) + .12 * pulse;
      cv.drawCircle(o, r, Paint()..shader = RadialGradient(colors: [col.withValues(alpha: a), col.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: r)));
    }
    for (final p in ps) {
      final x = (p[0] + .02 * m.sin(tt + p[4])) * s.width, y = p[1] * s.height;
      cv.drawCircle(Offset(x, y), p[3], Paint()..color = Colors.white.withValues(alpha: .1 + .25 * (.5 + .5 * m.sin(tt * 1.3 + p[4]))));
    }
  }
  @override
  bool shouldRepaint(covariant PartPainter o) => true;
}

// ---------- credits ----------
Future<void> openUrl(String u) => launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);

class Credits extends StatelessWidget {
  const Credits({super.key});
  @override
  Widget build(BuildContext context) => Glass(r: 18, pad: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Credits', style: TextStyle(color: Colors.grey, fontSize: 11)),
    const SizedBox(height: 8),
    Row(children: [
      const AppLogo(size: 52), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Pulse Chords', style: TextStyle(fontSize: 16)),
        Text('Version $appVersion', style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const Text('Made by saud117', style: TextStyle(color: Colors.grey, fontSize: 12))]))]),
    const SizedBox(height: 6),
    const LinkRow('saud117 on GitHub', profileUrl),
    const LinkRow('Source code · pulse-chords', repoUrl)]));
}

class LinkRow extends StatelessWidget {
  final String text, url;
  const LinkRow(this.text, this.url, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(onTap: () => openUrl(url), child: Padding(padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(children: [
      const FaIcon(FontAwesomeIcons.github, size: 22), const SizedBox(width: 12),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      const Text('↗', style: TextStyle(color: Colors.grey))])));
}

/// The Pulse Chords app icon, drawn in code (no image file needed).
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 56});
  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(size * .22),
    child: SizedBox(width: size, height: size, child: CustomPaint(painter: LogoPainter())));
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas cv, Size s) {
    final k = s.width / 1024;
    const pts = [Offset(390, 280), Offset(634, 396), Offset(390, 512), Offset(634, 628), Offset(390, 744)];
    const cs = [Color(0xFFFF2A3A), Color(0xFFC1121F), Color(0xFFF25C66), Color(0xFFE63946), Color(0xFFA4161A)];
    cv.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF0A0A0A));
    cv.drawCircle(pts[1] * k, 190 * k, Paint()..shader = RadialGradient(colors: [reds[0].withValues(alpha: .65), reds[0].withValues(alpha: 0)])
      .createShader(Rect.fromCircle(center: pts[1] * k, radius: 190 * k)));
    final line = Paint()..color = const Color(0xFF96222A)..strokeWidth = 14 * k..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) { cv.drawLine(pts[i] * k, pts[i + 1] * k, line); }
    for (var i = 0; i < 5; i++) {
      final r = (i == 1 ? 62 : 50) * k;
      if (i == 1) { cv.drawCircle(pts[i] * k, r + 10 * k, Paint()..color = Colors.white); }
      cv.drawCircle(pts[i] * k, r, Paint()..color = cs[i]);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ---------- launch intro ----------
double seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();
double c01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

/// Plays the intro over the real interface, then opens an iris from the lit node to reveal it.
/// One subtle haptic fires exactly when the reveal starts (only if haptics are on, once per launch).
class Root extends StatefulWidget {
  final Ctl c;
  const Root(this.c, {super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  bool started = false, done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.c.addListener(go);
    intro.addStatusListener((st) { if (st == AnimationStatus.completed) go(); });
    intro.forward();
  }

  void go() {
    if (started || !intro.isCompleted || !widget.c.ready) return; // waits only if audio is somehow not loaded yet
    started = true;
    widget.c.removeListener(go);
    if (widget.c.haptics) HapticFeedback.lightImpact();
    reveal.forward().whenComplete(() { if (mounted) setState(() => done = true); });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) { if (state == AppLifecycleState.resumed) immersive(); }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.c.removeListener(go);
    intro.dispose(); reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    Positioned.fill(child: Home(widget.c)),
    if (!done) Positioned.fill(child: AbsorbPointer(child: AnimatedBuilder(
      animation: Listenable.merge([intro, reveal]),
      builder: (_, __) => IntroLayer(t: intro.value, r: Curves.easeInOutCubic.transform(reveal.value))))),
  ]);
}

class IntroGeo {
  final Size s;
  late final double k;
  late final Offset o;
  late final List<Offset> p;
  IntroGeo(this.s) {
    k = m.min(s.height * .40 / 464, s.width * .62 / 368);
    o = Offset(s.width / 2 - 512 * k, s.height * .44 - 512 * k);
    const base = [Offset(390, 280), Offset(634, 396), Offset(390, 512), Offset(634, 628), Offset(390, 744)];
    p = [for (final b in base) b * k + o];
  }
  Offset get lit => p[1];
  double get far => [Offset.zero, Offset(s.width, 0), Offset(0, s.height), Offset(s.width, s.height)]
      .map((c) => (c - lit).distance).reduce((a, b) => a > b ? a : b);
}

class IntroLayer extends StatelessWidget {
  final double t, r;
  const IntroLayer({super.key, required this.t, required this.r});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, bc) {
    final g = IntroGeo(Size(bc.maxWidth, bc.maxHeight));
    return ClipPath(clipper: HoleClipper(g.lit, r * g.far), child: CustomPaint(size: Size.infinite, painter: IntroPainter(t, r, g)));
  });
}

class HoleClipper extends CustomClipper<Path> {
  final Offset c; final double rad;
  HoleClipper(this.c, this.rad);
  @override
  Path getClip(Size s) {
    final full = Path()..addRect(Offset.zero & s);
    if (rad <= 0) return full;
    return Path.combine(PathOperation.difference, full, Path()..addOval(Rect.fromCircle(center: c, radius: rad)));
  }
  @override
  bool shouldReclip(covariant HoleClipper o) => o.rad != rad || o.c != c;
}

/// Red-only intro: a point of light ignites with a horizontal lens flare, blooms and swells (like the reference),
/// then the chord chain forms around it. The wordmark is painted here, so it never depends on a Material ancestor.
class IntroPainter extends CustomPainter {
  final double t, rev; final IntroGeo g;
  IntroPainter(this.t, this.rev, this.g);
  static const crimson = Color(0xFFE11D2E), scarlet = Color(0xFFFF2A3A);
  @override
  void paint(Canvas cv, Size s) {
    cv.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF030303));
    final gc = Offset(s.width / 2, s.height * .44);
    final c = Offset.lerp(gc, g.lit, Curves.easeInOut.transform(seg(t, .3, .65)))!;   // the light settles onto the lit node
    final bloom = Curves.easeOut.transform(seg(t, 0, .45));
    final inten = Curves.easeIn.transform(seg(t, 0, .5)) * (1 - .3 * seg(t, .5, 1));

    final gr = g.k * (60 + 480 * bloom);                                          // wide red bloom
    cv.drawCircle(c, gr, Paint()..shader = RadialGradient(
      colors: [crimson.withValues(alpha: .55 * (.25 + .75 * inten)), crimson.withValues(alpha: .12 * inten), crimson.withValues(alpha: 0)],
      stops: const [0, .45, 1]).createShader(Rect.fromCircle(center: c, radius: gr)));

    final len = s.width * .62 * Curves.easeOut.transform(seg(t, 0, .3)) * (1 - .35 * seg(t, .6, 1));   // horizontal lens flare
    if (len > 1) {
      final thin = Rect.fromCenter(center: c, width: len, height: 3);
      cv.drawRect(thin, Paint()..shader = LinearGradient(colors: [scarlet.withValues(alpha: 0), scarlet, scarlet.withValues(alpha: 0)]).createShader(thin)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
      final soft = Rect.fromCenter(center: c, width: len * .7, height: 12);
      cv.drawRect(soft, Paint()..shader = LinearGradient(colors: [scarlet.withValues(alpha: 0), scarlet.withValues(alpha: .3), scarlet.withValues(alpha: 0)]).createShader(soft)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    }

    final core = g.k * (18 + 10 * inten) * 2.2, coreA = 1 - .6 * seg(t, .5, .8);   // hot centre
    cv.drawCircle(c, core, Paint()..shader = RadialGradient(
      colors: [const Color(0xFFFFE9EB).withValues(alpha: .95 * coreA), scarlet.withValues(alpha: .6 * coreA), scarlet.withValues(alpha: 0)])
      .createShader(Rect.fromCircle(center: c, radius: core)));

    for (var i = 0; i < 4; i++) {                                                  // the chain draws itself
      final q = Curves.easeOut.transform(seg(t, .3 + i * .06, .42 + i * .06));
      if (q <= 0) continue;
      cv.drawLine(g.p[i], Offset.lerp(g.p[i], g.p[i + 1], q)!, Paint()..color = const Color(0xFF96222A)..strokeWidth = 14 * g.k..strokeCap = StrokeCap.round);
    }
    final sp = seg(t, .5, .78);                                                    // a spark runs down the chain
    if (sp > 0 && sp < 1) {
      final f = sp * 4, i = m.min(3, f.floor()), pos = Offset.lerp(g.p[i], g.p[i + 1], f - i)!;
      cv.drawCircle(pos, 34 * g.k, Paint()..color = scarlet.withValues(alpha: .35));
      cv.drawCircle(pos, 16 * g.k, Paint()..color = const Color(0xFFFFB3B9).withValues(alpha: .9));
    }
    for (var i = 0; i < 5; i++) {                                                  // nodes pop in, swell as the spark reaches them
      final a = Curves.easeOutBack.transform(seg(t, .14 + i * .06, .34 + i * .06));
      if (a <= 0) continue;
      final wv = seg(t, .47 + i * .07, .62 + i * .07), pulse = (wv > 0 && wv < 1) ? m.sin(wv * 3.1416) : 0.0;
      final r = (i == 1 ? 62 : 50) * g.k * a * (1 + .22 * pulse);
      if (i == 1) { cv.drawCircle(g.p[i], r + 10 * g.k, Paint()..color = const Color(0xFFFF8A93).withValues(alpha: c01(a))); }
      cv.drawCircle(g.p[i], r, Paint()..color = reds[i]);
      cv.drawCircle(g.p[i] + Offset(-r * .3, -r * .35), r * .28, Paint()..color = const Color(0xFFFFD0D4).withValues(alpha: .25));
    }

    final w = Curves.easeOut.transform(seg(t, .6, .85));                           // wordmark, red accent, drawn directly
    if (w > 0) {
      final tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: 'PULSE CHORDS', style: TextStyle(
        color: const Color(0xFFFF4D5E).withValues(alpha: w), fontSize: 22, fontWeight: FontWeight.w300, letterSpacing: 6 + 8 * (1 - w),
        decoration: TextDecoration.none, shadows: [Shadow(color: crimson.withValues(alpha: .8 * w), blurRadius: 20)])))..layout();
      tp.paint(cv, Offset((s.width - tp.width) / 2, g.o.dy + 744 * g.k + 56 + 14 * (1 - w)));
    }

    final ring = seg(t, .72, 1.0);                                                 // two beat rings from the lit node
    for (var j = 0; j < 2; j++) {
      final rr = c01(ring * 1.6 - j * .35);
      if (rr > 0 && rr < 1) {
        cv.drawCircle(g.lit, g.k * (80 + rr * 260), Paint()..style = PaintingStyle.stroke..strokeWidth = 4 * g.k..color = scarlet.withValues(alpha: (1 - rr) * .8));
      }
    }
    if (rev > 0) {                                                                 // glowing edge on the iris
      cv.drawCircle(g.lit, rev * g.far, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = scarlet.withValues(alpha: (1 - rev) * .9));
    }
  }
  @override
  bool shouldRepaint(covariant IntroPainter o) => true;
}
