import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../home/home_style.dart';
import '../onboarding/widgets/brand_icons.dart' show TikTokTile;
import 'download_flow.dart';
import 'flow_palette.dart';
import 'media_analysis_service.dart';
import 'widgets/flow_controls.dart';
import 'widgets/flow_scaffold.dart';
import 'widgets/media_thumbnail.dart';

/// "تحليل الرابط" — paste a link and analyse it.
class LinkAnalysisScreen extends StatefulWidget {
  const LinkAnalysisScreen({
    super.key,
    this.mode = FlowMode.quick,
    this.initialUrl,
    this.autoAnalyze = false,
    this.service = const FakeMediaAnalysisService(),
  });

  final FlowMode mode;
  final String? initialUrl;
  final bool autoAnalyze;
  final MediaAnalysisService service;

  @override
  State<LinkAnalysisScreen> createState() => _LinkAnalysisScreenState();
}

class _LinkAnalysisScreenState extends State<LinkAnalysisScreen> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialUrl);

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.autoAnalyze && (widget.initialUrl ?? '').trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _analyze());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();

    final url = DownloadFlow.normalizeUrl(_controller.text);
    if (url == null) {
      setState(() => _error = 'الرابط غير صالح، تأكد من نسخه كاملًا');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final info = await widget.service.analyze(url);
      if (!mounted) return;
      setState(() => _loading = false);
      DownloadFlow.onAnalyzed(context, info, widget.mode);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'تعذّر تحليل الرابط، حاول مرة أخرى';
      });
    }
  }

  /// The link icon pastes from the clipboard.
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted || text.isEmpty) return;
    _fill(text);
  }

  void _fill(String text) => setState(() {
        _controller.text = text;
        _error = null;
      });

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.settings,
      children: [
        const _LinkHero(),
        const SizedBox(height: 8),
        Text(
          'تحليل الرابط',
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.25),
        ),
        const SizedBox(height: 10),
        Text(
          'الصق رابط الفيديو أو الوسائط الذي تريد تحميله\nأو تحويله أو معالجة ترجمته',
          textAlign: TextAlign.center,
          style: Hm.ar(15.5, color: p.isDark ? const Color(0xFFD5DCEB) : p.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 15),

        // link field
        TextField(
          controller: _controller,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _analyze(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          cursorColor: p.accent,
          style: Hm.latin(15, weight: FontWeight.w500, color: p.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: p.card,
            hintText: 'أدخل الرابط هنا...',
            hintStyle: Hm.ar(15.5, color: p.isDark ? const Color(0xFF8793AE) : const Color(0xFF8A96AF)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            suffixIcon: IconButton(
              onPressed: _paste,
              tooltip: 'لصق الرابط',
              padding: const EdgeInsets.symmetric(horizontal: 16),
              icon: Transform.rotate(
                angle: -0.785,
                child: Icon(
                  Icons.link_rounded,
                  size: 28,
                  color: p.isDark ? const Color(0xFFD6E4FF) : const Color(0xFF1E3F8F),
                ),
              ),
            ),
            suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            border: _fieldBorder(p.cardBorder),
            enabledBorder: _fieldBorder(p.cardBorder),
            focusedBorder: _fieldBorder(p.accent, 1.6),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
            child: Text(_error!, style: Hm.ar(13, color: const Color(0xFFFF6B75))),
          ),
        const SizedBox(height: 15),

        FlowPrimaryButton(
          label: 'تحليل الرابط',
          icon: Icons.search_rounded,
          iconAtStart: true,
          loading: _loading,
          onPressed: _analyze,
        ),
        const SizedBox(height: 22),

        GestureDetector(
          onTap: () => _fill('https://www.youtube.com/watch?v=example'),
          child: _ExampleCard(p: p),
        ),
        const SizedBox(height: 22),

        const Row(
          children: [
            Expanded(
              child: _InfoTile(
                icon: Icons.verified_user_rounded,
                darkColor: Color(0xFF2BB5C4),
                lightColor: Color(0xFF2DB872),
                label: 'آمن وموثوق',
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _InfoTile(
                icon: Icons.bolt_rounded,
                darkColor: Color(0xFF3A8DFF),
                lightColor: Color(0xFFF5A524),
                label: 'سريع وفعّال',
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: _InfoTile(
                icon: Icons.all_inclusive_rounded,
                darkColor: Color(0xFF7B6CFF),
                lightColor: Color(0xFF2A7BFF),
                label: 'دعم لمصادر متعددة',
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        const FlowInfoPill(text: 'تأكد من أن الرابط من مصدر موثوق ومتاح للجميع'),
      ],
    );
  }

  OutlineInputBorder _fieldBorder(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide(color: color, width: width),
      );
}

// ── Hero illustration ───────────────────────────────────────────────────────

class _LinkHero extends StatelessWidget {
  const _LinkHero();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return SizedBox(
      height: 170,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 354,
          height: 170,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _OrbitPainter(p))),

                // sparkles
                const Positioned(left: 48, top: 35, child: FlowSparkle(size: 11)),
                const Positioned(left: 249, top: 4, child: FlowSparkle(size: 10)),

                // floating source icons
                Positioned(
                  left: 104,
                  top: 26,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF03A32),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0x55F03A32), blurRadius: 12, offset: Offset(0, 6)),
                        ],
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                    ),
                  ),
                ),
                Positioned(
                  left: 202,
                  top: 18,
                  child: Transform.rotate(angle: 0.08, child: const TikTokTile(size: 40)),
                ),
                Positioned(
                  left: 265,
                  top: 16,
                  child: Transform.rotate(
                    angle: 0.12,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1AB7EA),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0x551AB7EA), blurRadius: 12, offset: Offset(0, 6)),
                        ],
                      ),
                      child: Text(
                        'v',
                        style: Hm.latin(28, weight: FontWeight.w800, height: 1),
                      ),
                    ),
                  ),
                ),

                // link pill
                Positioned(
                  left: 48,
                  top: 73,
                  child: Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      width: 231,
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: p.isDark ? const Color(0xFF1B2A45) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: p.isDark ? const Color(0xFF3B4F78) : const Color(0xFFDDE8F8),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.isDark ? Colors.black.withValues(alpha: 0.4) : const Color(0x22102A5C),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Transform.rotate(
                            angle: -0.785,
                            child: Icon(Icons.link_rounded, color: p.accent, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'https://www.youtube.com/...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Hm.latin(
                                13.5,
                                weight: FontWeight.w500,
                                color: p.isDark ? Colors.white : const Color(0xFF1B2B57),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // search button
                Positioned(
                  left: 272,
                  top: 72,
                  child: Container(
                    width: 57,
                    height: 57,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF47A9FF), Color(0xFF1668E0)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2F8BFF).withValues(alpha: 0.55),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.search_rounded, color: Colors.white, size: 32),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.p);

  final FlowPalette p;

  void _ellipse(Canvas c, Offset center, double rx, double ry, double angle, Paint fill, Paint? stroke) {
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(angle);
    final r = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
    c.drawOval(r, fill);
    if (stroke != null) c.drawOval(r, stroke);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outerFill = Paint()
      ..color = p.isDark ? const Color(0xFF1D3F80).withValues(alpha: 0.28) : const Color(0xFFCFE4FA).withValues(alpha: 0.55);
    final outerStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = p.isDark ? const Color(0xFF3F7FE0).withValues(alpha: 0.7) : const Color(0xFFBBD7F7);
    final innerFill = Paint()
      ..color = p.isDark ? const Color(0xFF2A56A8).withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.45);

    _ellipse(canvas, const Offset(178, 100), 168, 58, -0.16, outerFill, outerStroke);
    _ellipse(canvas, const Offset(188, 92), 120, 44, -0.16, innerFill, null);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.p != p;
}

// ── Example card + info tiles ───────────────────────────────────────────────

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.p});

  final FlowPalette p;

  @override
  Widget build(BuildContext context) {
    const bullets = [
      'تحميل الفيديو بجودة عالية',
      'تحويله إلى صيغ مختلفة',
      'استخراج الترجمة بالذكاء الاصطناعي',
    ];

    return FlowCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: p.accent, size: 24),
              const SizedBox(width: 6),
              Text('مثال على الاستخدام', style: Hm.ar(16, weight: FontWeight.w700, color: p.text)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 100,
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                const SizedBox(
                  width: 155,
                  child: MediaThumbnail(duration: '12:45', playSize: 38, radius: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final b in bullets)
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(b, style: Hm.ar(12.5, color: p.text)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.darkColor,
    required this.lightColor,
    required this.label,
  });

  final IconData icon;
  final Color darkColor;
  final Color lightColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return FlowCard(
      radius: 18,
      height: 74,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: p.isDark ? darkColor : lightColor, size: 28),
          const SizedBox(height: 6),
          Text(label, style: Hm.ar(12.5, weight: FontWeight.w500, color: p.text)),
        ],
      ),
    );
  }
}
