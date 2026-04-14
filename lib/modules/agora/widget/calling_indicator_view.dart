import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinga_video/config/color/colors.dart';

class CallingIndicatorView extends StatefulWidget {
  CallingIndicatorView({
    super.key,
    this.bubbleColor = CommonColors.white,
  });

  Color bubbleColor;


  @override
  State<CallingIndicatorView> createState() => _CallingIndicatorViewState();
}

class _CallingIndicatorViewState extends State<CallingIndicatorView> with TickerProviderStateMixin {

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // 加载动画控制器
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final delay = index * 0.2;
            final animationValue = (_animationController.value + delay) % 1.0;
            final opacity = (animationValue < 0.5)
                ? 0.3 + (animationValue * 2 * 0.7)
                : 1.0 - ((animationValue - 0.5) * 2 * 0.7);
            return Container(
              margin: EdgeInsets.only(right: index != 2 ? 6.w : 0),
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(opacity),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
