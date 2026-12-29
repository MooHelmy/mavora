import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/app_prefs.dart';
import '../../core/app_theme.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../downloads/download_item.dart' show timeAgoAr;
import '../home/home_style.dart';

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime time;
  final IconData icon;
  final Color color;
  bool read;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'time': time.toIso8601String(),
        'iconCode': icon.codePoint,
        'colorValue': color.toARGB32(),
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final code = j['iconCode'] as int?;
    return AppNotification(
      id: j['id'] as String? ?? 'n',
      title: j['title'] as String? ?? '',
      body: j['body'] as String? ?? '',
      time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
      icon: _iconFromCode(code),
      color: Color(j['colorValue'] as int? ?? 0xFF3B8DF8),
      read: j['read'] as bool? ?? false,
    );
  }

  static IconData _iconFromCode(int? code) {
    const known = [
      Icons.file_download_done_rounded,
      Icons.subtitles_rounded,
      Icons.waving_hand_rounded,
      Icons.celebration_rounded,
      Icons.workspace_premium_rounded,
      Icons.card_giftcard_rounded,
      Icons.info_outline_rounded,
      Icons.error_outline_rounded,
      Icons.loop_rounded,
      Icons.notifications_none_rounded,
    ];
    for (final ic in known) {
      if (ic.codePoint == code) return ic;
    }
    return Icons.notifications_none_rounded;
  }
}

/// Persistent notifications store.
class NotificationsStore extends ChangeNotifier {
  static const _kStoreKey = 'notifications_items_v1';
  bool _loaded = false;

  NotificationsStore() {
    _seedDefaults();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    _items
      ..clear()
      ..addAll([
        AppNotification(
          id: 'n1',
          title: 'اكتمل التنزيل',
          body: 'تم تحميل "رحلة إلى الطبيعة" بنجاح.',
          time: now.subtract(const Duration(minutes: 10)),
          icon: Icons.file_download_done_rounded,
          color: const Color(0xFF3B8DF8),
        ),
        AppNotification(
          id: 'n2',
          title: 'الترجمة جاهزة',
          body: 'تم إنشاء ترجمة مشروعك، راجعها وصدّرها.',
          time: now.subtract(const Duration(hours: 1)),
          icon: Icons.subtitles_rounded,
          color: const Color(0xFF7C5CFF),
        ),
        AppNotification(
          id: 'n3',
          title: 'مرحبًا بك في Mavora',
          body: 'حمّل وحوّل وترجم وسائطك من مكان واحد.',
          time: now.subtract(const Duration(days: 1)),
          icon: Icons.waving_hand_rounded,
          color: const Color(0xFF1FB6D5),
          read: true,
        ),
      ]);
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final raw = AppPrefs.getString(_kStoreKey);
    if (raw == null || raw.isEmpty) {
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _items.clear();
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          _items.add(AppNotification.fromJson(item));
        }
      }
      notifyListeners();
    } catch (_) {
      _seedDefaults();
    }
  }

  final List<AppNotification> _items = [];

  List<AppNotification> get items => List.unmodifiable(_items);
  int get unread => _items.where((e) => !e.read).length;

  void add(AppNotification n) {
    _items.insert(0, n);
    _persist();
    notifyListeners();
  }

  void markRead(String id) {
    for (final n in _items) {
      if (n.id == id && !n.read) {
        n.read = true;
        _persist();
        notifyListeners();
      }
    }
  }

  void markAllRead() {
    for (final n in _items) {
      n.read = true;
    }
    _persist();
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((e) => e.id == id);
    _persist();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _persist();
    notifyListeners();
  }

  void _persist() {
    if (!_loaded) return;
    try {
      AppPrefs.setString(_kStoreKey, jsonEncode(_items.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }
}

final notificationsStore = NotificationsStore();

/// "الإشعارات": opened from the bell in every header.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      plainHeader: true,
      headerGap: 20,
      background: ColoredBox(
        color: dark ? const Color(0xFF0F1A2A) : const Color(0xFFF7F9FE),
      ),
      children: [
        Text(
          'الإشعارات',
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 4),
        Text(
          'آخر التنبيهات الخاصة بحسابك',
          textAlign: TextAlign.center,
          style: Hm.ar(15, color: p.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 18),
        ValueListenableBuilder<bool>(
          valueListenable: appNotifications,
          builder: (context, enabled, _) => enabled
              ? const SizedBox.shrink()
              : const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: FlowInfoPill(
                    text: 'الإشعارات متوقفة من الإعدادات',
                    height: 46,
                    radius: 14,
                  ),
                ),
        ),
        ListenableBuilder(
          listenable: notificationsStore,
          builder: (context, _) {
            final items = notificationsStore.items;
            if (items.isEmpty) return const _Empty();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      notificationsStore.unread == 0
                          ? 'لا توجد إشعارات جديدة'
                          : '${notificationsStore.unread} غير مقروءة',
                      style: Hm.ar(14, color: p.textSecondary),
                    ),
                    const Spacer(),
                    if (notificationsStore.unread > 0)
                      TextButton(
                        onPressed: notificationsStore.markAllRead,
                        child: Text(
                          'تحديد الكل كمقروء',
                          style: Hm.ar(
                            14,
                            weight: FontWeight.w700,
                            color: p.accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final n in items) ...[
                  _Tile(n: n),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 6),
                Center(
                  child: TextButton.icon(
                    onPressed: notificationsStore.clear,
                    icon: Icon(
                      Icons.delete_sweep_outlined,
                      color: dark
                          ? const Color(0xFFFF7A84)
                          : const Color(0xFFE5303F),
                      size: 22,
                    ),
                    label: Text(
                      'مسح كل الإشعارات',
                      style: Hm.ar(
                        14.5,
                        weight: FontWeight.w700,
                        color: dark
                            ? const Color(0xFFFF7A84)
                            : const Color(0xFFE5303F),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.n});

  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget swipeBg(AlignmentGeometry alignment) => Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE5303F).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE5303F)),
    );

    return Dismissible(
      key: ValueKey(n.id),
      onDismissed: (_) => notificationsStore.remove(n.id),
      background: swipeBg(AlignmentDirectional.centerStart),
      secondaryBackground: swipeBg(AlignmentDirectional.centerEnd),
      child: FlowCard(
        radius: 18,
        onTap: () => notificationsStore.markRead(n.id),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: n.color.withValues(alpha: p.isDark ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(n.icon, color: n.color, size: 24),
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
                          n.title,
                          style: Hm.ar(
                            15.5,
                            weight: n.read ? FontWeight.w600 : FontWeight.w700,
                            color: p.text,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (!n.read)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF2F8BFF),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    n.body,
                    style: Hm.ar(13.5, color: p.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeAgoAr(n.time),
                    style: Hm.ar(12, color: p.textSecondary),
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

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Column(
        children: [
          Icon(Icons.notifications_off_outlined, size: 56, color: p.radioIdle),
          const SizedBox(height: 12),
          Text(
            'لا توجد إشعارات',
            style: Hm.ar(16, weight: FontWeight.w600, color: p.text),
          ),
          Text('ستظهر تنبيهاتك هنا', style: Hm.ar(14, color: p.textSecondary)),
        ],
      ),
    );
  }
}
