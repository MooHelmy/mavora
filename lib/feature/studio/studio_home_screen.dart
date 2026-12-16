import 'package:flutter/material.dart';

import '../convert/widgets/convert_art.dart' show FileBadge;
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'studio_flow.dart';
import 'studio_models.dart';
import 'studio_store.dart';
import 'widgets/studio_art.dart';
import 'widgets/studio_controls.dart';
import 'widgets/studio_widgets.dart';

/// "استوديو الترجمة بالذكاء الاصطناعي" — the first screen of the studio tab:
/// the 3 steps, the AI balance, "إنشاء ترجمة" and the recent projects.
class StudioHomeScreen extends StatelessWidget {
  const StudioHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      leadingSettings: true,
      headerGap: 4,
      bottomBar: const StudioNav(),
      children: [
        const StudioCcHero(height: 150),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'استوديو الترجمة بالذكاء الاصطناعي',
            maxLines: 1,
            style: Hm.ar(25, weight: FontWeight.w700, color: p.text, height: 1.3),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'حوّل فيديوهاتك إلى نصوص مترجمة مع ترجمة ذكية\nودقيقة بلغتك المفضلة',
          textAlign: TextAlign.center,
          style: Hm.ar(
            14.5,
            weight: FontWeight.w500,
            color: p.isDark ? const Color(0xFFDCE6F7) : const Color(0xFF1B3A8A),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 14),
        const _StepsRow(),
        const SizedBox(height: 12),
        const _BalanceCard(),
        const SizedBox(height: 12),
        StudioButton(
          label: 'إنشاء ترجمة',
          icon: Icons.play_arrow_rounded,
          height: 54,
          onPressed: () => StudioFlow.toFilePicker(context),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Icon(
              Icons.history_rounded,
              color: p.isDark ? p.icon : const Color(0xFF1B3A8A),
              size: 26,
            ),
            const SizedBox(width: 8),
            Text('المشاريع الأخيرة', style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text)),
          ],
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: studioStore,
          builder: (context, _) {
            final projects = studioStore.projects;
            if (projects.isEmpty) return const _EmptyProjects();
            return Column(
              children: [
                for (var i = 0; i < projects.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _ProjectTile(project: projects[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

// ── 1 → 2 → 3 ───────────────────────────────────────────────────────────────

class _StepsRow extends StatelessWidget {
  const _StepsRow();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    // The first step is on the right and the arrows point left (RTL).
    Widget arrow() => SizedBox(
          width: 20,
          child: Center(
            child: Icon(
              Icons.arrow_back_rounded,
              color: p.accent,
              size: 16,
              textDirection: TextDirection.ltr,
            ),
          ),
        );

    return Padding(
      // room for the number badges that sit on the cards' top edge
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        height: 82,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(
              child: _StepCard(number: 1, icon: Icons.movie_creation_rounded, label: 'اختر الوسائط'),
            ),
            arrow(),
            const Expanded(
              child: _StepCard(number: 2, icon: Icons.public_rounded, label: 'حدد اللغات'),
            ),
            arrow(),
            const Expanded(
              child: _StepCard(
                number: 3,
                icon: Icons.description_rounded,
                label: 'راجع وصدر الترجمة',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.icon, required this.label});

  final int number;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: p.isDark ? p.card : const Color(0xFFEEF4FC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder, width: 1.2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: p.isDark ? const Color(0xFF4DA6FF) : const Color(0xFF1F7BF0),
                size: 30,
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: Hm.ar(12.5, weight: FontWeight.w600, color: p.text, height: 1.2),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -9,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.isDark ? const Color(0xFF2FA0FF) : const Color(0xFF1E88FF),
              ),
              child: Text('$number', style: Hm.latin(11.5, weight: FontWeight.w700, height: 1)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── AI balance ──────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          const FlowSparkle(size: 22, color: Color(0xFF7C6CF0)),
          const SizedBox(width: 10),
          Text('رصيد AI المتبقي', style: Hm.ar(16, weight: FontWeight.w700, color: p.text)),
          const Spacer(),
          ListenableBuilder(
            listenable: studioStore,
            builder: (context, _) => _BalancePill(credits: studioStore.credits),
          ),
        ],
      ),
    );
  }
}

/// "(i)  -------" while the balance loads, then "(i)  250".
class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.credits});

  final int? credits;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final loading = credits == null;

    return Container(
      height: 32,
      constraints: const BoxConstraints(minWidth: 108),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: p.isDark ? const Color(0xFF1B2A44) : const Color(0xFFE1EDFC),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline_rounded, color: p.accent, size: 20),
            const SizedBox(width: 10),
            Text(
              loading ? '-------' : '$credits',
              style: Hm.latin(
                14,
                weight: FontWeight.w600,
                color: loading ? p.textSecondary : p.text,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── recent projects ─────────────────────────────────────────────────────────

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 22,
      height: 160,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const EmptyFolderArt(),
          const SizedBox(height: 6),
          Text(
            'لا توجد مشاريع حتى الآن',
            style: Hm.ar(17, weight: FontWeight.w700, color: p.text, height: 1.3),
          ),
          Text(
            'ابدأ بإنشاء أول مشروع ترجمة لك',
            style: Hm.ar(14, color: p.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project});

  final StudioProject project;

  String get _date {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = project.createdAt;
    return '${d.year}/${two(d.month)}/${two(d.day)}';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = FlowPalette.of(ctx);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('حذف المشروع', style: Hm.ar(18, weight: FontWeight.w700, color: p.text)),
            content: Text(
              'سيتم حذف "${project.baseName}" ولا يمكن التراجع عن ذلك.',
              style: Hm.ar(14, color: p.textSecondary, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(
                  'إلغاء',
                  style: Hm.ar(15, weight: FontWeight.w600, color: p.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  'حذف',
                  style: Hm.ar(15, weight: FontWeight.w700, color: const Color(0xFFE5303F)),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (ok == true) studioStore.removeProject(project.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: 66,
      onTap: () => StudioFlow.openProject(context, project),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            const FileBadge(
              width: 32,
              colors: [Color(0xFF6C7BFF), Color(0xFF4B4FE0)],
              icon: Icons.play_arrow_rounded,
              shadow: false,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.latin(15.5, weight: FontWeight.w600, color: p.text, height: 1.2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${project.source.arabic} ← ${project.target.arabic} • $_date',
                    textDirection: TextDirection.rtl,
                    style: Hm.ar(12, color: p.textSecondary, height: 1.2),
                  ),
                ],
              ),
            ),
            if (project.exportedAs != null) ...[
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(color: Color(0xFF1FB58C), shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
            ],
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _confirmDelete(context),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.delete_outline_rounded, color: p.textSecondary, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
