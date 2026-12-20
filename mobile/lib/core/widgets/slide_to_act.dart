import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:smart_delivery/core/theme/app_gradients.dart';

// "Slide to continue" pill
class SlideToAct extends StatefulWidget {
  const SlideToAct({super.key, required this.label, required this.onCompleted});

  final String label;
  final VoidCallback onCompleted;

  @override
  State<SlideToAct> createState() => _SlideToActState();
}

class _SlideToActState extends State<SlideToAct> with SingleTickerProviderStateMixin {
  static const _thumb = 56.0;

  double _dx = 0;
  double _from = 0;
  late final AnimationController _reset =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void initState() {
    super.initState();
    _reset.addListener(() {
      setState(() => _dx = _from * (1 - Curves.easeOut.transform(_reset.value)));
    });
  }

  @override
  void dispose() {
    _reset.dispose();
    super.dispose();
  }

  void _release(double progress) {
    if (progress > 0.85) {
      HapticFeedback.mediumImpact();
      widget.onCompleted();
    }
    _from = _dx;
    _reset.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, box) {
        final max = box.maxWidth - _thumb - 8;
        final progress = max <= 0 ? 0.0 : (_dx / max).clamp(0.0, 1.0).toDouble();

        return Container(
          height: 64,
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(90),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withAlpha(50)),
          ),
          child: Stack(
            children: [
              Center(
                child: Opacity(
                  opacity: 1 - progress,
                  child: Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 4 + _dx,
                top: 4,
                child: GestureDetector(
                  onHorizontalDragStart: (_) => _reset.stop(),
                  onHorizontalDragUpdate: (d) {
                    final delta = isRtl ? -d.delta.dx : d.delta.dx;
                    setState(() => _dx = (_dx + delta).clamp(0.0, max).toDouble());
                  },
                  onHorizontalDragEnd: (_) => _release(progress),
                  child: Container(
                    width: _thumb,
                    height: _thumb,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: AppGradients.button),
                      boxShadow: [
                        BoxShadow(
                          color: AppGradients.button.first.withAlpha(120),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.keyboard_double_arrow_left_rounded, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}