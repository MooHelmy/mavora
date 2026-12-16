import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "تحويل فيديو إلى MP4" — quality, resolution, file name and advanced options.
class ConversionSettingsScreen extends StatefulWidget {
  const ConversionSettingsScreen({super.key, required this.file, required this.format});

  final PickedMedia file;
  final OutputFormat format;

  @override
  State<ConversionSettingsScreen> createState() => _ConversionSettingsScreenState();
}

class _ConversionSettingsScreenState extends State<ConversionSettingsScreen> {
  static const _frameRates = ['الافتراضي', '24 fps', '30 fps', '60 fps'];
  static const _codecs = ['الافتراضي', 'H.264', 'H.265 (HEVC)', 'VP9'];
  static const _audioQualities = ['الافتراضي', '128 kbps', '192 kbps', '320 kbps'];

  late final TextEditingController _name = TextEditingController(text: _defaultName);

  ConvertQuality _quality = ConvertQuality.high;
  ConvertResolution _resolution = ConvertResolution.p1080;
  String _frameRate = ConversionSettings.defaultOption;
  String _codec = ConversionSettings.defaultOption;
  String _audioQuality = ConversionSettings.defaultOption;
  bool _advanced = true;

  String get _defaultName => '${widget.file.baseName}_converted.${widget.format.ext}';
  bool get _isVideoTarget => widget.format.isVideo;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _quality = ConvertQuality.high;
      _resolution = ConvertResolution.p1080;
      _frameRate = _codec = _audioQuality = ConversionSettings.defaultOption;
      _name.text = _defaultName;
    });
  }

  void _start() {
    final settings = ConversionSettings(
      format: widget.format,
      fileName: _name.text.trim().isEmpty ? _defaultName : _name.text.trim(),
      quality: _quality,
      resolution: _resolution,
      frameRate: _frameRate,
      codec: _codec,
      audioQuality: _audioQuality,
    );
    ConvertFlow.startConversion(context, widget.file, settings);
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final from = widget.file.isVideo ? 'فيديو' : 'صوت';

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const ConvertNav(),
      children: [
        _HeaderCard(
          title: 'تحويل $from إلى ${widget.format.label}',
          isVideoTarget: _isVideoTarget,
        ),
        const SizedBox(height: 10),

        // quality
        _Section(
          icon: Icons.bar_chart_rounded,
          title: 'الجودة (معدل البت)',
          child: Row(
            children: [
              for (var i = 0; i < ConvertQuality.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  flex: ConvertQuality.values[i] == _quality ? 13 : 10,
                  child: _OptionChip(
                    label: ConvertQuality.values[i].label,
                    note: ConvertQuality.values[i].note,
                    selected: ConvertQuality.values[i] == _quality,
                    onTap: () => setState(() => _quality = ConvertQuality.values[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),

        // resolution (video targets only)
        if (_isVideoTarget) ...[
          _Section(
            icon: Icons.fit_screen_rounded,
            title: 'الدقة (الوضوح)',
            child: Row(
              children: [
                for (var i = 0; i < ConvertResolution.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _OptionChip(
                      label: ConvertResolution.values[i].label,
                      latin: true,
                      compact: true,
                      selected: ConvertResolution.values[i] == _resolution,
                      onTap: () => setState(() => _resolution = ConvertResolution.values[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],

        // file name
        _Section(
          icon: Icons.edit_rounded,
          title: 'اسم الملف الناتج',
          child: SizedBox(
            height: 42,
            child: TextField(
              controller: _name,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              cursorColor: p.accent,
              style: Hm.latin(15, weight: FontWeight.w500, color: p.text),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: p.isDark ? const Color(0xFF182338) : const Color(0xFFF3F7FD),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                suffixIcon: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(_name.clear),
                  child: Icon(Icons.close_rounded, color: p.textSecondary, size: 22),
                ),
                suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
                prefixIcon: const SizedBox(width: 40),
                border: _pill(p.cardBorder),
                enabledBorder: _pill(p.cardBorder),
                focusedBorder: _pill(p.accent, 1.6),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // advanced
        _AdvancedCard(
          expanded: _advanced,
          onToggle: () => setState(() => _advanced = !_advanced),
          rows: [
            if (_isVideoTarget) ...[
              _AdvancedRow(
                icon: Icons.theaters_rounded,
                label: 'معدل الإطارات',
                value: _frameRate,
                items: _frameRates,
                onChanged: (v) => setState(() => _frameRate = v),
              ),
              _AdvancedRow(
                icon: Icons.settings_rounded,
                label: 'ترميز الفيديو',
                value: _codec,
                items: _codecs,
                onChanged: (v) => setState(() => _codec = v),
              ),
            ],
            _AdvancedRow(
              icon: Icons.volume_up_rounded,
              label: 'جودة الصوت (عند الحاجة)',
              value: _audioQuality,
              items: _audioQualities,
              onChanged: (v) => setState(() => _audioQuality = v),
            ),
          ],
        ),
        const SizedBox(height: 10),

        FlowPrimaryButton(
          label: 'بدء التحويل',
          icon: Icons.sync_rounded,
          iconAtStart: true,
          height: 48,
          onPressed: _start,
        ),
        const SizedBox(height: 8),
        _ResetButton(onTap: _reset),
      ],
    );
  }

  OutlineInputBorder _pill(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(21),
        borderSide: BorderSide(color: color, width: width),
      );
}

// ── pieces ──────────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.title, required this.isVideoTarget});

  final String title;
  final bool isVideoTarget;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.isDark
              ? const [Color(0xFF16253F), Color(0xFF111B30)]
              : const [Color(0xFFE6F1FF), Color(0xFFD8E9FD)],
        ),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Hm.ar(21, weight: FontWeight.w700, color: p.text, height: 1.3)),
                Text(
                  'قم بتخصيص إعدادات التحويل حسب رغبتك',
                  style: Hm.ar(13, color: p.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              width: 92,
              height: 70,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FileBadge(
                    width: 56,
                    colors: isVideoTarget ? const [Color(0xFF6C7BFF), Color(0xFF4B4FE0)] : FileBadge.purple,
                    icon: isVideoTarget ? Icons.play_arrow_rounded : Icons.music_note_rounded,
                    shadow: false,
                  ),
                  if (isVideoTarget)
                    const Positioned(
                      right: 2,
                      child: Icon(Icons.videocam_rounded, color: Color(0xFF2F8BFF), size: 34),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: p.accent, size: 24),
              const SizedBox(width: 8),
              Text(title, style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.note,
    this.latin = false,
    this.compact = false,
  });

  final String label;
  final String? note;
  final bool selected;
  final bool latin;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final text = Text(
      label,
      maxLines: 1,
      style: latin
          ? Hm.latin(15, weight: FontWeight.w500, color: p.text, height: 1.2)
          : Hm.ar(14.5, weight: selected ? FontWeight.w600 : FontWeight.w500, color: p.text, height: 1.2),
    );

    final check = Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
      child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: compact ? 40 : 48,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 14 : 16),
          color: selected
              ? (p.isDark ? const Color(0xFF17304F) : const Color(0xFFE1EFFF))
              : (p.isDark ? const Color(0xFF1A2438) : const Color(0xFFEEF4FD)),
          border: Border.all(
            color: selected
                ? (p.isDark ? const Color(0xFF4DB8FF) : p.accent)
                : (p.isDark ? const Color(0xFF2C3A56) : const Color(0xFFD5E3F7)),
            width: selected ? 1.8 : 1.2,
          ),
        ),
        child: Center(
          child: selected
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [check, const SizedBox(width: 5), Flexible(child: text)],
                    ),
                    if (note != null)
                      Text(note!, style: Hm.ar(10, color: p.accent, height: 1.1)),
                  ],
                )
              : text,
        ),
      ),
    );
  }
}

class _AdvancedCard extends StatelessWidget {
  const _AdvancedCard({required this.expanded, required this.onToggle, required this.rows});

  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: expanded && p.isDark ? const Color(0xFF4DB8FF) : p.cardBorder,
          width: expanded && p.isDark ? 1.6 : 1.2,
        ),
        boxShadow: [
          if (!p.isDark) BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF16304F) : const Color(0xFFE6F1FF),
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(19),
                  bottom: Radius.circular(expanded ? 0 : 19),
                ),
              ),
              child: Row(
                children: [
                  Text('إعدادات متقدمة', style: Hm.ar(15, weight: FontWeight.w700, color: p.text)),
                  const Spacer(),
                  Icon(
                    expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: p.accent,
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: Column(children: rows),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _AdvancedRow extends StatelessWidget {
  const _AdvancedRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Icon(icon, color: p.accent, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Hm.ar(14, weight: FontWeight.w600, color: p.text),
            ),
          ),
          PopupMenuButton<String>(
            initialValue: value,
            onSelected: onChanged,
            position: PopupMenuPosition.under,
            itemBuilder: (_) => [
              for (final item in items)
                PopupMenuItem<String>(
                  value: item,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(item, style: Hm.ar(14, color: p.isDark ? Colors.white : p.text)),
                  ),
                ),
            ],
            color: p.isDark ? const Color(0xFF1A2438) : Colors.white,
            child: Container(
              width: 140,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF182338) : const Color(0xFFF3F7FD),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: p.cardBorder, width: 1.2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Hm.ar(13.5, weight: FontWeight.w500, color: p.text),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded, color: p.text, size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 22,
      height: 44,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restart_alt_rounded, color: p.icon, size: 24),
          const SizedBox(width: 8),
          Text(
            'استعادة الإعدادات الافتراضية',
            style: Hm.ar(14, weight: FontWeight.w500, color: p.text),
          ),
        ],
      ),
    );
  }
}
