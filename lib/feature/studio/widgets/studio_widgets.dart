import 'package:flutter/material.dart';

import '../../convert/widgets/convert_art.dart' show FileBadge;
import '../../download_flow/flow_palette.dart';
import '../../download_flow/widgets/flow_controls.dart';
import '../../home/home_style.dart';
import '../../shell/app_bottom_nav.dart';
import '../../shell/tab_navigator.dart';
import '../studio_flow.dart';
import '../studio_models.dart';

/// Bottom navigation of the studio screens ("استوديو AI" is the active tab).
class StudioNav extends StatelessWidget {
  const StudioNav({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: 3,
      onTap: (i) {
        if (i == 3) {
          StudioFlow.backToHome(context);
        } else {
          TabNavigator.go(context, i, current: 3);
        }
      },
    );
  }
}

/// Info strip with an (i) on the right and up to two lines of text.
///
/// [iconAtEnd] moves the (i) to the left (the target-language and processing
/// screens of the design).
class StudioNote extends StatelessWidget {
  const StudioNote({
    super.key,
    required this.text,
    this.radius = 18,
    this.iconAtEnd = false,
  });

  final String text;
  final double radius;
  final bool iconAtEnd;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: p.infoFill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.infoBorder, width: 1.2),
      ),
      child: Row(
        children: [
          if (!iconAtEnd) ...[
            Icon(Icons.info_outline_rounded, color: p.accent, size: 26),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(text, style: Hm.ar(13, weight: FontWeight.w500, color: p.text, height: 1.5)),
          ),
          if (iconAtEnd) ...[
            const SizedBox(width: 12),
            Icon(Icons.info_outline_rounded, color: p.accent, size: 26),
          ],
        ],
      ),
    );
  }
}

/// "media_file" card: purple play-file, optional divider and "MP4 • 12.5 MB".
class StudioFileCard extends StatelessWidget {
  const StudioFileCard({super.key, required this.name, this.meta});

  final String name;

  /// e.g. "MP4 • 12.5 MB". When null only the name is shown (language screen).
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: meta == null ? 70 : 78,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            const FileBadge(
              width: 40,
              colors: [Color(0xFF6C7BFF), Color(0xFF4B4FE0)],
              icon: Icons.play_arrow_rounded,
              shadow: false,
            ),
            const SizedBox(width: 18),
            if (meta != null) ...[
              Container(width: 1, height: 46, color: p.divider),
              const SizedBox(width: 18),
            ] else
              const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.latin(18, weight: FontWeight.w600, color: p.text, height: 1.25),
                  ),
                  if (meta != null)
                    Text(
                      meta!,
                      style: Hm.latin(14, weight: FontWeight.w400, color: p.textSecondary, height: 1.4),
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

enum PairStyle {
  /// "العربية (Source)  ←  الإنجليزية (Target)" — source on the right.
  roleBelow,

  /// "العربية / Arabic  →  الإنجليزية / English" — source on the left.
  englishBelow,
}

/// The source → target language card.
class LanguagePairCard extends StatelessWidget {
  const LanguagePairCard({
    super.key,
    required this.source,
    required this.target,
    this.style = PairStyle.roleBelow,
  });

  /// `null` means auto-detect.
  final StudioLanguage? source;
  final StudioLanguage? target;
  final PairStyle style;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget side(String title, String sub) => Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Hm.ar(18, weight: FontWeight.w700, color: p.text, height: 1.3)),
              Text(sub, style: Hm.latin(13.5, weight: FontWeight.w400, color: p.textSecondary, height: 1.3)),
            ],
          ),
        );

    final isRole = style == PairStyle.roleBelow;
    final src = side(
      source?.arabic ?? 'اكتشاف تلقائي',
      isRole ? '(Source)' : (source?.english ?? 'Auto-detect'),
    );
    final tgt = side(
      target?.arabic ?? '—',
      isRole ? '(Target)' : (target?.english ?? ''),
    );

    // roleBelow reads right → left, englishBelow reads left → right
    final arrow = Icon(
      isRole ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
      color: p.accent,
      size: 30,
      textDirection: TextDirection.ltr,
    );

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.isDark
              ? const [Color(0xFF1B2E4D), Color(0xFF16253F)]
              : const [Color(0xFFE6F1FF), Color(0xFFD9E9FD)],
        ),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: isRole ? [tgt, arrow, src] : [src, arrow, tgt],
        ),
      ),
    );
  }
}

/// Language row: native name + second line, radio on the right.
class LanguageTile extends StatelessWidget {
  const LanguageTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
    this.leadingGap = 44,
    this.height = 62,
    this.latinTitle = false,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final double leadingGap;
  final double height;
  final bool latinTitle;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 16,
      height: height,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            if (leading != null) leading! else SizedBox(width: leadingGap),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textDirection: latinTitle ? TextDirection.ltr : TextDirection.rtl,
                    style: latinTitle
                        ? Hm.latin(17.5, weight: FontWeight.w600, color: p.text, height: 1.2)
                        : Hm.ar(17.5, weight: FontWeight.w700, color: p.text, height: 1.2),
                  ),
                  Text(
                    subtitle,
                    style: Hm.latin(14, weight: FontWeight.w400, color: p.textSecondary, height: 1.2),
                  ),
                ],
              ),
            ),
            FlowRadio(selected: selected),
          ],
        ),
      ),
    );
  }
}

/// Rounded search field with the magnifier on the left.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    OutlineInputBorder border(Color c, [double w = 1.2]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: c, width: w),
        );

    return SizedBox(
      height: 48,
      child: TextField(
        onChanged: onChanged,
        cursorColor: p.accent,
        style: Hm.ar(15, color: p.text),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: p.card,
          hintText: hint,
          hintStyle: Hm.ar(15, color: p.isDark ? const Color(0xFF8793AE) : const Color(0xFF6C7A99)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          suffixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.search_rounded, color: p.icon, size: 26),
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          border: border(p.cardBorder),
          enabledBorder: border(p.cardBorder),
          focusedBorder: border(p.accent, 1.6),
        ),
      ),
    );
  }
}
