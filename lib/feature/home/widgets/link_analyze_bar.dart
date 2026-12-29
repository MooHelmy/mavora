import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';
import '../home_style.dart';

/// "أدخل رابط الفيديو أو الوسائط..." input with the light-blue "تحليل" button.
class LinkAnalyzeBar extends StatefulWidget {
  const LinkAnalyzeBar({super.key, required this.onAnalyze});

  final ValueChanged<String> onAnalyze;

  @override
  State<LinkAnalyzeBar> createState() => _LinkAnalyzeBarState();
}

class _LinkAnalyzeBarState extends State<LinkAnalyzeBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final url = _controller.text.trim();
    if (url.isEmpty) {
      _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    widget.onAnalyze(url);
  }

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF0E1B35) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: dark ? const Color(0xFF22407A) : const Color(0xFFCFE0F7),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Hm.blue.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // "تحليل" button (right side in RTL)
          Padding(
            padding: const EdgeInsets.all(1.5),
            child: Material(
              color: Hm.sky,
              borderRadius: BorderRadius.circular(25),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _submit,
                child: SizedBox(
                  width: 94,
                  height: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // play triangle stays pointing right (as in the design)
                          const Icon(
                            Icons.play_arrow_outlined,
                            color: Hm.navy,
                            size: 26,
                            textDirection: TextDirection.ltr,
                          ),
                          const SizedBox(width: 6),
                          Text('تحليل', style: Hm.ar(17, weight: FontWeight.w700, color: Hm.navy)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // text field
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _submit(),
              cursorColor: Hm.sky,
              style: Hm.ar(15.5, color: dark ? Colors.white : const Color(0xFF14285C)),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'أدخل رابط الفيديو أو الوسائط...',
                hintStyle: Hm.ar(
                  15.5,
                  color: dark ? const Color(0xFF62708F) : const Color(0xFF8A97B3),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              ),
            ),
          ),

          // link icon (left side)
          Padding(
            padding: const EdgeInsets.only(left: 18, right: 4),
            child: Transform.rotate(
              angle: -0.785,
              child: const Icon(Icons.link_rounded, color: Hm.blue, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
