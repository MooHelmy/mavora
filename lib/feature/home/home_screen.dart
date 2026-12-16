import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../download_flow/flow_palette.dart';
import '../downloads/downloads_store.dart';
import '../shell/app_bottom_nav.dart';
import '../studio/studio_store.dart';
import 'home_style.dart';
import 'recent_activity.dart';
import 'widgets/credits_banner.dart';
import 'widgets/feature_cards.dart';
import 'widgets/home_background.dart';
import 'widgets/home_header.dart';
import 'widgets/link_analyze_bar.dart';
import 'widgets/recent_activity_section.dart';

/// Home / dashboard screen (Arabic, RTL, light + dark).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.aiCredits,
    this.recent,
    this.onAnalyze,
    this.onDownload,
    this.onConvert,
    this.onSubtitles,
    this.onUpgrade,
    this.onViewAll,
    this.onProfile,
    this.onSettings,
    this.onActivityTap,
    this.onActivityMenu,
    this.onTabSelected,
  });

  /// Defaults to the studio balance (`studioStore.credits`).
  final int? aiCredits;

  /// Defaults to the downloads store (new downloads show up here).
  final List<RecentActivity>? recent;

  final ValueChanged<String>? onAnalyze;
  final VoidCallback? onDownload;
  final VoidCallback? onConvert;
  final VoidCallback? onSubtitles;
  final VoidCallback? onUpgrade;
  final VoidCallback? onViewAll;
  final VoidCallback? onProfile;
  final VoidCallback? onSettings;
  final ValueChanged<RecentActivity>? onActivityTap;
  final ValueChanged<RecentActivity>? onActivityMenu;

  /// Optional override of the bottom-bar taps (0 الرئيسية · 1 التنزيلات ·
  /// 2 التحويل · 3 استوديو AI · 4 مكتبتي). By default the shared
  /// [TabNavigator] handles them.
  final ValueChanged<int>? onTabSelected;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final media = MediaQuery.of(context);
    final top = media.padding.top + 12 > 55 ? media.padding.top + 12 : 55.0;
    final navBottom = (media.padding.bottom > 12 ? media.padding.bottom : 12.0) + 8;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: p.isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: p.isDark ? Brightness.dark : Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: p.isDark ? const Color(0xFF050D1E) : const Color(0xFFF8FBFF),
          body: Stack(
            fit: StackFit.expand,
            children: [
              const HomeBackground(),

              // scrollable content
              SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  16,
                  top,
                  16,
                  AppBottomNav.height + navBottom + 26,
                ),
                child: Column(
                  children: [
                    HomeHeader(
                      onProfile: widget.onProfile,
                      onSettings: widget.onSettings,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'مرحبًا بك مجددًا!',
                      textAlign: TextAlign.center,
                      style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.25),
                    ),
                    Text(
                      'كل ما تحتاجه لتحميل، تحويل وفهم الوسائط',
                      textAlign: TextAlign.center,
                      style: Hm.ar(16, color: p.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 21),
                    LinkAnalyzeBar(onAnalyze: (url) => widget.onAnalyze?.call(url)),
                    const SizedBox(height: 20),
                    FeatureCards(
                      onDownload: widget.onDownload,
                      onConvert: widget.onConvert,
                      onSubtitles: widget.onSubtitles,
                    ),
                    const SizedBox(height: 20),
                    ListenableBuilder(
                      listenable: studioStore,
                      builder: (_, _) => CreditsBanner(
                        credits: widget.aiCredits ?? studioStore.credits ?? 0,
                        onUpgrade: widget.onUpgrade,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ListenableBuilder(
                      listenable: downloadsStore,
                      builder: (_, _) => RecentActivitySection(
                        items: widget.recent ?? downloadsStore.recent,
                        onViewAll: widget.onViewAll,
                        onItemTap: widget.onActivityTap,
                        onItemMenu: widget.onActivityMenu,
                      ),
                    ),
                  ],
                ),
              ),

              // fixed bottom navigation (shared by the whole app)
              Positioned(
                left: 16,
                right: 16,
                bottom: navBottom,
                child: AppBottomNav(
                  currentIndex: 0,
                  onTap: widget.onTabSelected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
