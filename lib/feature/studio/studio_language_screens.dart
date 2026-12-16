import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'studio_flow.dart';
import 'studio_models.dart';
import 'widgets/studio_controls.dart';
import 'widgets/studio_widgets.dart';

bool _languageMatches(StudioLanguage l, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return l.native.toLowerCase().contains(q) ||
      l.arabic.contains(q) ||
      l.english.toLowerCase().contains(q) ||
      l.code == q;
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Directionality(textDirection: TextDirection.rtl, child: Text(text)),
      ),
    );
}

/// Centered title + blue subtitle shared by both language screens.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Hm.ar(27, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Hm.ar(
            15,
            weight: FontWeight.w500,
            color: p.isDark ? const Color(0xFFDCE6F7) : const Color(0xFF1B3A8A),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Text(
        'لا توجد لغة بهذا الاسم',
        textAlign: TextAlign.center,
        style: Hm.ar(14, color: p.textSecondary),
      ),
    );
  }
}

// ── لغة الصوت الأصلية ───────────────────────────────────────────────────────

/// Step 2 of the studio flow: the language spoken in the file (or auto-detect).
class StudioSourceLanguageScreen extends StatefulWidget {
  const StudioSourceLanguageScreen({super.key, required this.draft});

  final StudioDraft draft;

  @override
  State<StudioSourceLanguageScreen> createState() => _StudioSourceLanguageScreenState();
}

class _StudioSourceLanguageScreenState extends State<StudioSourceLanguageScreen> {
  late StudioLanguage? _selected = widget.draft.source;
  late bool _auto = widget.draft.source == null;
  String _query = '';

  bool get _showAuto {
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        'اكتشاف تلقائي'.contains(q) ||
        'auto-detect'.contains(q) ||
        'auto'.contains(q);
  }

  void _continue() {
    widget.draft.source = _auto ? null : _selected;
    StudioFlow.toTargetLanguage(context, widget.draft);
  }

  @override
  Widget build(BuildContext context) {
    final languages = studioLanguages.where((l) => _languageMatches(l, _query)).toList();

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const StudioNav(),
      children: [
        const _Heading(title: 'لغة الصوت الأصلية', subtitle: 'حدد اللغة المنطوقة في الملف'),
        const SizedBox(height: 14),
        StudioFileCard(name: widget.draft.file.name),
        const SizedBox(height: 10),
        SearchPill(hint: 'ابحث عن لغة', onChanged: (v) => setState(() => _query = v)),
        const SizedBox(height: 10),

        if (_showAuto) ...[
          LanguageTile(
            title: 'اكتشاف تلقائي',
            subtitle: 'Auto-detect',
            height: 68,
            selected: _auto,
            leading: const SizedBox(
              width: 92,
              child: Align(
                alignment: Alignment.centerLeft,
                child: WaveSparkIcon(width: 50, height: 42),
              ),
            ),
            onTap: () => setState(() => _auto = true),
          ),
          if (_auto) ...[
            const SizedBox(height: 8),
            const StudioNote(
              text: 'قد يحتاج الاكتشاف التلقائي إلى مراجعة بعد المعالجة.',
              radius: 14,
            ),
          ],
          const SizedBox(height: 8),
        ],

        for (final l in languages) ...[
          LanguageTile(
            title: l.native,
            subtitle: l.english,
            latinTitle: l.code != 'ar',
            selected: !_auto && _selected?.code == l.code,
            onTap: () => setState(() {
              _auto = false;
              _selected = l;
            }),
          ),
          const SizedBox(height: 8),
        ],
        if (!_showAuto && languages.isEmpty) const _NoResults(),

        const SizedBox(height: 6),
        StudioButton(label: 'متابعة', onPressed: _continue),
      ],
    );
  }
}

// ── اختر لغة الترجمة ────────────────────────────────────────────────────────

/// Step 3 of the studio flow: the language to translate into. "متابعة" starts
/// the processing.
class StudioTargetLanguageScreen extends StatefulWidget {
  const StudioTargetLanguageScreen({super.key, required this.draft});

  final StudioDraft draft;

  @override
  State<StudioTargetLanguageScreen> createState() => _StudioTargetLanguageScreenState();
}

class _StudioTargetLanguageScreenState extends State<StudioTargetLanguageScreen> {
  late StudioLanguage? _target = widget.draft.target ?? _defaultTarget();
  String _query = '';

  /// English, unless the audio is English: then Arabic.
  StudioLanguage _defaultTarget() =>
      languageByCode(widget.draft.source?.code == 'en' ? 'ar' : 'en');

  void _select(StudioLanguage language) {
    if (language.code == widget.draft.source?.code) {
      _toast(context, 'يجب أن تكون لغة الترجمة مختلفة عن لغة الصوت الأصلية');
      return;
    }
    setState(() => _target = language);
  }

  void _continue() {
    widget.draft.target = _target;
    StudioFlow.startProcessing(context, widget.draft);
  }

  @override
  Widget build(BuildContext context) {
    final languages = studioLanguages.where((l) => _languageMatches(l, _query)).toList();

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const StudioNav(),
      children: [
        const _Heading(title: 'اختر لغة الترجمة', subtitle: 'حدد اللغة التي تريد الترجمة إليها'),
        const SizedBox(height: 14),
        LanguagePairCard(
          source: widget.draft.source,
          target: _target,
          style: PairStyle.englishBelow,
        ),
        const SizedBox(height: 10),
        SearchPill(hint: 'البحث عن لغة...', onChanged: (v) => setState(() => _query = v)),
        const SizedBox(height: 10),

        for (final l in languages) ...[
          LanguageTile(
            title: l.arabic,
            subtitle: l.english,
            selected: _target?.code == l.code,
            onTap: () => _select(l),
          ),
          const SizedBox(height: 8),
        ],
        if (languages.isEmpty) const _NoResults(),

        const SizedBox(height: 2),
        const StudioNote(
          text: 'يجب أن تكون لغة الترجمة مختلفة عن\nلغة الصوت الأصلية.',
          radius: 14,
          iconAtEnd: true,
        ),
        const SizedBox(height: 12),
        StudioButton(label: 'متابعة', onPressed: _target == null ? null : _continue),
      ],
    );
  }
}
