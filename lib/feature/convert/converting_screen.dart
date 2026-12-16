import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'conversions_store.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "جاري تحويل الملف" — live progress. When the job finishes this screen is
/// replaced by the success screen.
class ConvertingScreen extends StatefulWidget {
  const ConvertingScreen({super.key, required this.jobId});

  final String jobId;

  @override
  State<ConvertingScreen> createState() => _ConvertingScreenState();
}

class _ConvertingScreenState extends State<ConvertingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stripes = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  bool _finished = false;

  @override
  void initState() {
    super.initState();
    conversionsStore.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    conversionsStore.removeListener(_check);
    _stripes.dispose();
    super.dispose();
  }

  void _check() {
    if (_finished || !mounted) return;
    final job = conversionsStore.byId(widget.jobId);
    if (job != null && job.status == ConversionStatus.completed) {
      _finished = true;
      ConvertFlow.toSuccess(context, job.id);
    }
  }

  void _cancel() {
    final messenger = ScaffoldMessenger.of(context);
    conversionsStore.cancel(widget.jobId);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text('تم إلغاء التحويل'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 0,
      bottomBar: const ConvertNav(),
      children: [
        const ConvertingHero(height: 150),
        const SizedBox(height: 4),
        Text(
          'جاري تحويل الملف',
          textAlign: TextAlign.center,
          style: Hm.ar(27, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: conversionsStore,
          builder: (context, _) {
            final job = conversionsStore.byId(widget.jobId);
            if (job == null) return const SizedBox.shrink();
            return _Body(job: job, stripes: _stripes);
          },
        ),
        const SizedBox(height: 12),
        _CancelButton(onTap: _cancel),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.job, required this.stripes});

  final ConversionJob job;
  final Animation<double> stripes;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FileRow(
          label: 'الملف المصدر',
          name: job.source.name,
          badge: FileBadge(
            width: 38,
            colors: FileBadge.purple,
            icon: job.source.isVideo ? Icons.play_arrow_rounded : Icons.music_note_rounded,
            shadow: false,
          ),
        ),
        const SizedBox(height: 8),
        _FileRow(
          label: 'الملف الناتج',
          name: job.outputName,
          badge: FileBadge(
            width: 38,
            colors: FileBadge.blue,
            icon: job.format.isVideo ? Icons.play_arrow_rounded : Icons.music_note_rounded,
            shadow: false,
          ),
        ),
        const SizedBox(height: 14),
        _Stepper(stage: job.stage),
        const SizedBox(height: 10),
        _StripedBar(progress: job.progress, animation: stripes),
        const SizedBox(height: 12),
        FlowCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: p.accent, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'يمكنك مغادرة هذه الشاشة والعودة لاحقاً إذا كانت المعالجة بالخلفية مدعومة',
                  style: Hm.ar(13, color: p.text, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.label, required this.name, required this.badge});

  final String label;
  final String name;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      // laid out left-to-right in the design: icon · text
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            badge,
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    textDirection: TextDirection.rtl,
                    style: Hm.ar(15, weight: FontWeight.w700, color: p.text, height: 1.3),
                  ),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.latin(15.5, weight: FontWeight.w400, color: p.text, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// التجهيز → التحويل → الإنهاء (right → left).
class _Stepper extends StatelessWidget {
  const _Stepper({required this.stage});

  /// 0 preparing · 1 converting · 2 finishing · 3 done
  final int stage;

  static const _labels = ['التجهيز', 'التحويل', 'الإنهاء'];

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget line(bool done) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 27),
            child: Container(
              height: 2,
              color: done
                  ? p.accent.withValues(alpha: 0.7)
                  : (p.isDark ? const Color(0xFF3C5A8A) : const Color(0xFFC9DAF1)),
            ),
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) line(stage >= i),
          _StepNode(label: _labels[i], state: stage > i ? 2 : (stage == i ? 1 : 0)),
        ],
      ],
    );
  }
}

/// state: 0 pending · 1 active · 2 done
class _StepNode extends StatelessWidget {
  const _StepNode({required this.label, required this.state});

  final String label;
  final int state;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final active = state == 1;

    return SizedBox(
      width: 60,
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Center(
              child: active
                  ? Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3FA0FF), Color(0xFF1668E0)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2F8BFF).withValues(alpha: 0.5),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.sync_rounded, color: Colors.white, size: 30),
                    )
                  : Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.isDark ? const Color(0xFFDCE9FA) : const Color(0xFFDDEBFA),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: p.accent.withValues(alpha: state == 2 ? 1 : 0.45),
                        size: 26,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Hm.ar(
              14,
              weight: active ? FontWeight.w700 : FontWeight.w500,
              color: p.text,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _StripedBar extends StatelessWidget {
  const _StripedBar({required this.progress, required this.animation});

  final double progress;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF2A364D) : const Color(0xFFE3EEFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: p.isDark ? const Color(0xFF3A4A6A) : const Color(0xFFD3E4F8),
          width: 1.2,
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.04, 1.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) => CustomPaint(
                size: const Size.fromHeight(22),
                painter: _StripePainter(animation.value, p.isDark),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter(this.t, this.dark);

  final double t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: dark
              ? const [Color(0xFF4DB8FF), Color(0xFF7CCBFF)]
              : const [Color(0xFF2F8BFF), Color(0xFF4DB8FF)],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRect(rect);
    const step = 22.0;
    final shift = t * step;
    final stripe = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (double x = -step * 2 + shift; x < size.width + step; x += step) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + step * 0.5, size.height)
          ..lineTo(x + step * 0.5 + size.height, 0)
          ..lineTo(x + size.height, 0)
          ..close(),
        stripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.t != t || old.dark != dark;
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final color = p.isDark ? const Color(0xFFFF5A66) : const Color(0xFFE5303F);

    return SizedBox(
      height: 48,
      child: Material(
        color: p.isDark ? const Color(0xFF2B1621) : const Color(0xFFFDECEF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: p.isDark ? const Color(0xFFE0434F) : const Color(0xFFF08A82),
            width: 1.6,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close_rounded, color: color, size: 26),
                const SizedBox(width: 10),
                Text('إلغاء التحويل', style: Hm.ar(17, weight: FontWeight.w700, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
