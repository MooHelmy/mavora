import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_storage.dart';
import '../convert/conversions_store.dart';
import '../convert/convert_models.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../downloads/download_item.dart';
import '../downloads/downloads_store.dart';
import '../home/home_style.dart';

/// Temporary files (thumbnails, partial data) in MB.
final ValueNotifier<double> appCacheMb = ValueNotifier<double>(0.0);

const _videoColor = Color(0xFF3B8DF8);
const _audioColor = Color(0xFF7C5CFF);
const _convertedColor = Color(0xFF1FB6D5);
const _cacheColor = Color(0xFFF5A623);

class _Usage {
  const _Usage({
    required this.video,
    required this.audio,
    required this.converted,
    required this.cache,
    required this.videoCount,
    required this.audioCount,
    required this.convertedCount,
  });

  final double video;
  final double audio;
  final double converted;
  final double cache;
  final int videoCount;
  final int audioCount;
  final int convertedCount;

  double get total => video + audio + converted + cache;
  int get files => videoCount + audioCount + convertedCount;
}

_Usage _usage() {
  var video = 0.0, audio = 0.0;
  var vc = 0, ac = 0;
  for (final d in downloadsStore.items) {
    // a running download only uses the part it has already written
    final mb = d.status == DownloadStatus.completed
        ? d.sizeMb
        : d.sizeMb * d.progress;
    if (mb <= 0) continue;
    if (d.isAudio) {
      audio += mb;
      ac++;
    } else {
      video += mb;
      vc++;
    }
  }
  var converted = 0.0;
  var cc = 0;
  for (final j in conversionsStore.jobs) {
    if (j.status != ConversionStatus.completed) continue;
    converted += j.sizeMb;
    cc++;
  }
  return _Usage(
    video: video,
    audio: audio,
    converted: converted,
    cache: appCacheMb.value,
    videoCount: vc,
    audioCount: ac,
    convertedCount: cc,
  );
}

(String, String) _parts(double mb) => mb >= 1024
    ? ((mb / 1024).toStringAsFixed(2), 'GB')
    : (mb.toStringAsFixed(1), 'MB');

String _fmt(double mb) {
  final (n, unit) = _parts(mb);
  return '$n $unit';
}

String _filesAr(int n) {
  if (n == 0) return 'لا توجد ملفات';
  if (n == 1) return 'ملف واحد';
  if (n == 2) return 'ملفان';
  return '$n ${n <= 10 ? 'ملفات' : 'ملفًا'}';
}

/// "إدارة التخزين": how much space Mavora uses and ways to free it.
class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const StorageScreen()));

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  Future<void> _refreshCacheSize() async {
    final mb = await AppStorage.cacheSizeMb();
    if (mounted) appCacheMb.value = mb;
  }

  Future<void> _clearCache(BuildContext context, double currentMb) async {
    if (currentMb <= 0) {
      _say(context, 'لا توجد ملفات مؤقتة');
      return;
    }
    await AppStorage.clearCache();
    appCacheMb.value = await AppStorage.cacheSizeMb();
    if (context.mounted) _say(context, 'تم مسح الملفات المؤقتة');
  }

  void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(message),
            ),
          ),
        );

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String action,
    required VoidCallback onConfirm,
    required String done,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = FlowPalette.of(ctx);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              title,
              style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
            ),
            content: Text(
              body,
              style: Hm.ar(15, color: p.textSecondary, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  action,
                  style: Hm.ar(
                    15,
                    weight: FontWeight.w700,
                    color: const Color(0xFFE5303F),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (ok != true || !context.mounted) return;
    onConfirm();
    _say(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;

    return FlowScaffold(
      trailing: FlowTrailing.bell,
      plainHeader: true,
      headerGap: 20,
      background: ColoredBox(
        color: dark ? const Color(0xFF0F1A2A) : const Color(0xFFF7F9FE),
      ),
      children: [
        Text(
          'إدارة التخزين',
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 4),
        Text(
          'تحكم في المساحة التي يستخدمها Mavora',
          textAlign: TextAlign.center,
          style: Hm.ar(15, color: p.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 20),
        ListenableBuilder(
          listenable: Listenable.merge([
            downloadsStore,
            conversionsStore,
            appCacheMb,
          ]),
          builder: (context, _) {
            final u = _usage();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SummaryCard(usage: u),
                const SizedBox(height: 16),
                _CategoryRow(
                  icon: Icons.videocam_rounded,
                  color: _videoColor,
                  title: 'الفيديوهات',
                  count: u.videoCount,
                  mb: u.video,
                  total: u.total,
                  onDelete: () => _confirm(
                    context,
                    title: 'حذف الفيديوهات؟',
                    body: 'سيتم حذف كل الفيديوهات المكتملة من التنزيلات.',
                    action: 'حذف',
                    onConfirm: () =>
                        downloadsStore.removeCompleted(audio: false),
                    done: 'تم حذف الفيديوهات',
                  ),
                ),
                const SizedBox(height: 8),
                _CategoryRow(
                  icon: Icons.headphones_rounded,
                  color: _audioColor,
                  title: 'الملفات الصوتية',
                  count: u.audioCount,
                  mb: u.audio,
                  total: u.total,
                  onDelete: () => _confirm(
                    context,
                    title: 'حذف الملفات الصوتية؟',
                    body: 'سيتم حذف كل الملفات الصوتية المكتملة من التنزيلات.',
                    action: 'حذف',
                    onConfirm: () =>
                        downloadsStore.removeCompleted(audio: true),
                    done: 'تم حذف الملفات الصوتية',
                  ),
                ),
                const SizedBox(height: 8),
                _CategoryRow(
                  icon: Icons.loop_rounded,
                  color: _convertedColor,
                  title: 'الملفات المحوّلة',
                  count: u.convertedCount,
                  mb: u.converted,
                  total: u.total,
                  onDelete: () => _confirm(
                    context,
                    title: 'حذف الملفات المحوّلة؟',
                    body: 'سيتم حذف كل نتائج التحويل المكتملة.',
                    action: 'حذف',
                    onConfirm: conversionsStore.clearCompleted,
                    done: 'تم حذف الملفات المحوّلة',
                  ),
                ),
                const SizedBox(height: 8),
                _CategoryRow(
                  icon: Icons.cleaning_services_rounded,
                  color: _cacheColor,
                  title: 'الملفات المؤقتة',
                  subtitle: 'ذاكرة التخزين المؤقت',
                  mb: u.cache,
                  total: u.total,
                  onDelete: () => _clearCache(context, u.cache),
                ),
                const SizedBox(height: 18),
                _ActionButton(
                  icon: Icons.cleaning_services_rounded,
                  label: 'مسح الملفات المؤقتة',
                  fill: dark
                      ? const Color(0xFF3B9BFF)
                      : const Color(0xFFD9E8FF),
                  border: dark
                      ? const Color(0xFF3B9BFF)
                      : const Color(0xFF3B8DF8),
                  color: dark ? Colors.white : const Color(0xFF1F5FD6),
                  onTap: () => _clearCache(context, u.cache),
                ),
                const SizedBox(height: 10),
                _ActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'حذف كل الملفات المكتملة',
                  fill: dark
                      ? const Color(0xFF4B2234)
                      : const Color(0xFFFDE4E4),
                  border: dark
                      ? const Color(0xFFB5465A)
                      : const Color(0xFFF28B8B),
                  color: dark
                      ? const Color(0xFFFF7A84)
                      : const Color(0xFFE5303F),
                  onTap: () => _confirm(
                    context,
                    title: 'حذف كل الملفات؟',
                    body:
                        'سيتم حذف التنزيلات والتحويلات المكتملة والملفات المؤقتة. لا يمكن التراجع.',
                    action: 'حذف الكل',
                    onConfirm: () {
                      downloadsStore.removeCompleted();
                      conversionsStore.clearCompleted();
                      AppStorage.clearCache();
                      appCacheMb.value = 0;
                    },
                    done: 'تم تحرير المساحة',
                  ),
                ),
                const SizedBox(height: 12),
                const FlowInfoPill(
                  text: 'حذف الملفات يحرر مساحة على جهازك',
                  height: 48,
                  radius: 14,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ── summary (donut + total) ─────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.usage});

  final _Usage usage;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;
    final (number, unit) = _parts(usage.total);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? const Color(0xFF2C4C7E) : const Color(0xFFD3E4FC),
          width: 1.2,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1D3459), Color(0xFF14243D)]
              : const [Color(0xFFDCEAFF), Color(0xFFEAF2FF)],
        ),
      ),
      child: Row(
        children: [
          // RTL: first = right
          SizedBox(
            width: 128,
            height: 128,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(128),
                  painter: _DonutPainter(
                    values: [
                      usage.video,
                      usage.audio,
                      usage.converted,
                      usage.cache,
                    ],
                    colors: const [
                      _videoColor,
                      _audioColor,
                      _convertedColor,
                      _cacheColor,
                    ],
                    track: dark
                        ? const Color(0xFF2A3D5C)
                        : const Color(0xFFC9DBF5),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      number,
                      style: Hm.latin(
                        22,
                        weight: FontWeight.w800,
                        color: p.text,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      unit,
                      style: Hm.latin(
                        13,
                        weight: FontWeight.w600,
                        color: p.textSecondary,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.storage_rounded, color: p.accent, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'المساحة المستخدمة',
                      style: Hm.ar(
                        16,
                        weight: FontWeight.w700,
                        color: p.text,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _fmt(usage.total),
                  textDirection: TextDirection.ltr,
                  style: Hm.latin(
                    26,
                    weight: FontWeight.w800,
                    color: p.text,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_filesAr(usage.files)} + ملفات مؤقتة',
                  style: Hm.ar(13, color: p.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.colors,
    required this.track,
  });

  final List<double> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 15.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);

    final total = values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;

    final active = values.where((v) => v > 0).length;
    final gap = active > 1 ? 0.16 : 0.0; // radians between segments
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = (values[i] / total) * (math.pi * 2) - gap;
      if (sweep > 0.02) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          sweep,
          false,
          base..color = colors[i],
        );
      }
      start += (values[i] / total) * (math.pi * 2);
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

// ── category row ────────────────────────────────────────────────────────────

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.mb,
    required this.total,
    required this.onDelete,
    this.count,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final double mb;
  final double total;
  final VoidCallback onDelete;
  final int? count;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;
    final share = total <= 0 ? 0.0 : (mb / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF152032) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? const Color(0xFF233552) : const Color(0xFFE6EEFA),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            margin: const EdgeInsetsDirectional.only(start: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: dark ? 0.22 : 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Hm.ar(
                          16,
                          weight: FontWeight.w700,
                          color: p.text,
                          height: 1.4,
                        ),
                      ),
                    ),
                    Text(
                      _fmt(mb),
                      textDirection: TextDirection.ltr,
                      style: Hm.latin(
                        14,
                        weight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
                Text(
                  subtitle ?? _filesAr(count ?? 0),
                  style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(
                      alpha: dark ? 0.18 : 0.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: dark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.fill,
    required this.border,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color fill;
  final Color border;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 1.3),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 10),
              Text(
                label,
                style: Hm.ar(17, weight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
