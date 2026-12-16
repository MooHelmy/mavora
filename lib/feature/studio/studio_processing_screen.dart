import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'studio_flow.dart';
import 'studio_store.dart';
import 'widgets/studio_art.dart';
import 'widgets/studio_widgets.dart';

/// "معالجة الترجمة بالذكاء الاصطناعي" — live progress of the running job.
/// When the job finishes this screen is replaced by the subtitle editor.
class StudioProcessingScreen extends StatefulWidget {
  const StudioProcessingScreen({super.key});

  @override
  State<StudioProcessingScreen> createState() => _StudioProcessingScreenState();
}

class _StudioProcessingScreenState extends State<StudioProcessingScreen> {
  StudioJob? _job;
  bool _handedOff = false;

  @override
  void initState() {
    super.initState();
    _job = studioStore.job;
    studioStore.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    studioStore.removeListener(_check);
    super.dispose();
  }

  void _check() {
    final job = _job;
    if (_handedOff || !mounted || job == null) return;
    final result = job.result;
    if (job.status == StudioJobStatus.done && result != null) {
      _handedOff = true;
      StudioFlow.toEditorReplacing(context, result);
    }
  }

  void _cancel() {
    final messenger = ScaffoldMessenger.of(context);
    studioStore.cancelJob();
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text('تم إلغاء العملية'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    if (job == null) return const SizedBox.shrink();

    final p = FlowPalette.of(context);
    final draft = job.draft;
    final file = draft.file;
    final dot = file.name.lastIndexOf('.');
    final ext = dot < 0 ? 'MP4' : file.name.substring(dot + 1).toUpperCase();

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 0,
      bottomBar: const StudioNav(),
      children: [
        const StudioClapperHero(height: 142),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'معالجة الترجمة بالذكاء الاصطناعي',
            maxLines: 1,
            style: Hm.ar(25, weight: FontWeight.w700, color: p.text, height: 1.3),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'جاري معالجة ملفك وترجمته إلى اللغة المطلوبة',
          textAlign: TextAlign.center,
          style: Hm.ar(
            14.5,
            weight: FontWeight.w500,
            color: p.isDark ? const Color(0xFFDCE6F7) : const Color(0xFF1B3A8A),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        StudioFileCard(name: file.name, meta: '$ext • ${file.sizeText}'),
        const SizedBox(height: 10),
        LanguagePairCard(
          source: draft.source,
          target: draft.target,
          style: PairStyle.roleBelow,
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: studioStore,
          builder: (context, _) => _ProgressCard(job: job),
        ),
        const SizedBox(height: 10),
        const StudioNote(
          text: 'يمكنك مغادرة الشاشة والعودة إلى المشروع\nإذا كانت المعالجة في الخلفية مدعومة.',
          radius: 16,
          iconAtEnd: true,
        ),
        const SizedBox(height: 10),
        _CancelButton(onTap: _cancel),
      ],
    );
  }
}

// ── ring + the four steps ───────────────────────────────────────────────────

enum _StepState { done, active, pending }

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.job});

  final StudioJob job;

  static const _steps = ['تجهيز الصوت', 'تفريغ الكلام', 'ترجمة النصوص', 'مزامنة التوقيتات'];

  @override
  Widget build(BuildContext context) {
    final stage = job.stage;

    return FlowCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      // ring on the left, steps on the right (as in the design)
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Center(child: StudioRing(progress: job.progress, size: 90)),
            ),
            Expanded(
              flex: 3,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      _StepRow(
                        label: _steps[i],
                        state: stage > i
                            ? _StepState.done
                            : (stage == i ? _StepState.active : _StepState.pending),
                        first: i == 0,
                        last: i == _steps.length - 1,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.state,
    required this.first,
    required this.last,
  });

  final String label;
  final _StepState state;
  final bool first;
  final bool last;

  static const _rowHeight = 42.0;
  static const _circle = 22.0;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final active = state == _StepState.active;
    final accent = p.isDark ? const Color(0xFF4DB8FF) : p.accent;

    final topColor = state == _StepState.pending ? p.radioIdle.withValues(alpha: 0.6) : accent;
    final bottomColor = state == _StepState.done ? accent : p.radioIdle.withValues(alpha: 0.6);

    final Widget dot;
    switch (state) {
      case _StepState.done:
        dot = Container(
          width: _circle,
          height: _circle,
          decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 15),
        );
      case _StepState.active:
        dot = Container(
          width: _circle,
          height: _circle,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.isDark ? const Color(0xFF15304F) : Colors.white,
            border: Border.all(
              color: p.isDark ? const Color(0xFF6E94FF) : const Color(0xFF3A6BEF),
              width: 3.2,
            ),
          ),
        );
      case _StepState.pending:
        dot = Container(
          width: _circle,
          height: _circle,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: p.radioIdle, width: 2),
          ),
        );
    }

    return SizedBox(
      height: _rowHeight,
      child: Stack(
        children: [
          if (active)
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.isDark ? const Color(0xFF1A3A60) : const Color(0xFFD3E8FB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.selectedBorder.withValues(alpha: 0.7), width: 1.2),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 2,
                          color: first ? Colors.transparent : topColor,
                        ),
                      ),
                    ),
                    dot,
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 2,
                          color: last ? Colors.transparent : bottomColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Hm.ar(
                    15.5,
                    weight: active ? FontWeight.w700 : FontWeight.w500,
                    color: p.text,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── cancel ──────────────────────────────────────────────────────────────────

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final color = p.isDark ? const Color(0xFFFF5A66) : const Color(0xFFE5303F);

    return SizedBox(
      height: 50,
      child: Material(
        color: p.isDark ? const Color(0xFF2B1621) : const Color(0xFFFDECEF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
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
                Text('إلغاء العملية', style: Hm.ar(17, weight: FontWeight.w700, color: color)),
                const SizedBox(width: 10),
                Icon(Icons.close_rounded, color: color, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
