import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_assets.dart';
import 'onboarding_style.dart';
import 'widgets/convert_art.dart';
import 'widgets/download_art.dart';
import 'widgets/onboarding_background.dart';
import 'widgets/subtitles_art.dart';

class _PageData {
  const _PageData({required this.title, required this.body, required this.art});

  final String title;
  final String body;
  final Widget art;
}

const _pages = <_PageData>[
  _PageData(
    title: 'حمِّل الوسائط بسهولة',
    body: 'نزّل الفيديوهات والصوتيات من المصادر المدعومة بكل سرعة وسهولة.',
    art: DownloadArt(),
  ),
  _PageData(
    title: 'حوّل ملفك بكل سهولة',
    body: 'حوّل الفيديو والصوت إلى الصيغ التي تحتاجها بجودة عالية وسرعة فائقة.',
    art: ConvertArt(),
  ),
  _PageData(
    title: 'استوديو الترجمة بالذكاء الاصطناعي',
    body: 'أنشئ ترجمات دقيقة، ترجمها إلى لغات متعددة، وصدّرها جاهزة للاستخدام.',
    art: SubtitlesArt(),
  ),
];

/// Onboarding — 3 pages, Arabic / RTL, dark and light themes.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  /// Called on "ابدأ" or "تخطي".
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    Ob.sync(context);
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final s = (size.width / 470).clamp(0.78, 1.2); // text scale vs. the design
    final logoWidth = size.width * 0.34;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Ob.dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: Ob.dark ? Brightness.dark : Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: Ob.bg,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const OnboardingBackground(),
              Column(
                children: [
                  SizedBox(height: size.height * 0.095),

                  // Logo (same on every page)
                  Image.asset(
                    Ob.dark ? AppAssets.logoDark : AppAssets.logoLight,
                    width: logoWidth,
                    cacheWidth: (logoWidth * dpr).round(),
                    filterQuality: FilterQuality.high,
                    semanticLabel: 'Mavora',
                  ),
                  SizedBox(height: size.height * 0.025),

                  // Illustration + title + body
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => _Page(data: _pages[i], scale: s),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),

                  _Dots(count: _pages.length, index: _index),
                  SizedBox(height: size.height * 0.04),

                  _BottomBar(
                    isLast: _isLast,
                    scale: s,
                    onNext: _next,
                    onSkip: widget.onFinished,
                  ),
                  SizedBox(height: bottomInset + size.height * 0.04),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.data, required this.scale});

  final _PageData data;
  final double scale;

  @override
  Widget build(BuildContext context) {
    Ob.sync(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          Expanded(
            child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: data.art)),
          ),
          SizedBox(height: 20 * scale),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: Ob.title(28 * scale),
          ),
          SizedBox(height: 12 * scale),
          Text(
            data.body,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Ob.bodyText(17 * scale),
          ),
        ],
      ),
    );
  }
}

/// Page dots. In the design the first page is the left-most dot.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    Ob.sync(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.ltr,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            width: i == index ? 34 : 18,
            height: 13,
            decoration: BoxDecoration(
              color: i == index ? Ob.sky : Ob.dotIdle,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isLast,
    required this.scale,
    required this.onNext,
    required this.onSkip,
  });

  final bool isLast;
  final double scale;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    Ob.sync(context);
    final w = MediaQuery.sizeOf(context).width;
    const duration = Duration(milliseconds: 350);

    return SizedBox(
      height: 66,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34),
        child: Stack(
          children: [
            // "تخطي" (hidden on the last page)
            PositionedDirectional(
              end: 4,
              top: 0,
              bottom: 0,
              child: Center(
                child: AnimatedOpacity(
                  opacity: isLast ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: isLast,
                    child: TextButton(
                      onPressed: onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: Ob.skipText,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      ),
                      child: Text('تخطي', style: Ob.skip(17 * scale)),
                    ),
                  ),
                ),
              ),
            ),

            // "التالي" / "ابدأ"
            AnimatedAlign(
              duration: duration,
              curve: Curves.easeOutCubic,
              alignment: isLast ? Alignment.center : AlignmentDirectional.centerStart,
              child: AnimatedContainer(
                duration: duration,
                curve: Curves.easeOutCubic,
                width: isLast ? w - 100 : w * 0.447,
                height: 66,
                decoration: BoxDecoration(
                  color: Ob.sky,
                  borderRadius: BorderRadius.circular(33),
                  boxShadow: [
                    BoxShadow(
                      color: Ob.sky.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(33),
                    onTap: onNext,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Padding(
                        key: ValueKey(isLast),
                        padding: EdgeInsets.symmetric(horizontal: isLast ? 0 : 30),
                        child: Row(
                          mainAxisAlignment: isLast
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.spaceBetween,
                          children: [
                            Text(isLast ? 'ابدأ' : 'التالي', style: Ob.button(21 * scale)),
                            if (isLast) const SizedBox(width: 14),
                            // arrow_forward flips with RTL, so it points left
                            Icon(
                              isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                              color: Ob.navy,
                              size: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
