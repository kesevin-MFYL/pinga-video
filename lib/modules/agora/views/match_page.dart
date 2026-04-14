import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pinga_video/config/color/colors.dart';
import 'package:pinga_video/generated/assets.dart';
import 'package:pinga_video/utils/fonts.dart';
import 'package:pinga_video/widget/button/common_button.dart';
import 'package:pinga_video/widget/image/common_image_view.dart';
import 'package:pinga_video/widget/page_base.dart';

/// 匹配页面
class MatchPage extends StatefulWidget {
  const MatchPage({super.key});

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  final Random _random = Random();
  late List<Orbit> _orbits;
  late List<AvatarPosition> _groupA;
  Timer? _switchTimer;
  bool _isSwitching = false;

  final _centerAvatarUrl = 'https://img0.baidu.com/it/u=4090671433,2993438630&fm=253&fmt=auto?w=830&h=800';

  @override
  void initState() {
    super.initState();
    _initializeOrbits();
    _initializeAvatarGroups();
    _startSwitchTimer();
  }

  @override
  void dispose() {
    _switchTimer?.cancel();
    super.dispose();
  }

  /// 初始化轨道数据
  void _initializeOrbits() {
    /// 轨道从内向外
    _orbits = [
      // 轨道1
      Orbit(
        radiusX: 0.07,
        radiusY: 0.07,
        rotation: 1.06,
        opacity: 0.90,
        dots: [OrbitDot(angle: 0.41, radius: 1.5)],
      ),
      // 轨道2
      Orbit(
        radiusX: 0.15,
        radiusY: 0.15,
        rotation: 1.06,
        opacity: 0.80,
        dots: [
          OrbitDot(angle: 0.72, radius: 2.0),
          OrbitDot(angle: 0.10, radius: 2.0),
        ],
      ),
      // 轨道3
      Orbit(
        radiusX: 0.23,
        radiusY: 0.23,
        rotation: 1.06,
        opacity: 0.60,
        dots: [
          OrbitDot(angle: 0.26, radius: 2.5),
          OrbitDot(angle: 0.98, radius: 2.0),
          OrbitDot(angle: 0.72, radius: 0.5, opacity: 0.6),
          OrbitDot(angle: 0.52, radius: 0.5, opacity: 0.6),
          OrbitDot(angle: 0.40, radius: 1.5, opacity: 0.8),
        ],
      ),
      // 轨道4
      Orbit(
        radiusX: 0.36,
        radiusY: 0.36,
        rotation: 1.06,
        opacity: 0.50,
        dots: [
          OrbitDot(angle: 0.12, radius: 3.0),
          OrbitDot(angle: 0.66, radius: 1.5, opacity: 0.6),
          OrbitDot(angle: 0.56, radius: 0.5, opacity: 0.5),
          OrbitDot(angle: 0.49, radius: 0.5, opacity: 0.8),
        ],
      ),
      // 轨道5
      Orbit(
        radiusX: 0.50,
        radiusY: 0.50,
        rotation: 1.06,
        opacity: 0.40,
        dots: [
          OrbitDot(angle: 0.472, radius: 1.5, opacity: 0.6),
          OrbitDot(angle: 0.632, radius: 0.5, opacity: 0.6),
          OrbitDot(angle: 0.545, radius: 0.5, opacity: 0.3),
        ],
      ),
    ];
  }

  /// 初始化两组头像（进入页面先展示一组）
  void _initializeAvatarGroups() {
    _groupA = _generateAvatarGroup();
  }

  /// 定时切换两组头像
  void _startSwitchTimer() {
    _switchTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _swapAvatarPositions();
    });
  }

  /// 每个头像位置和大小随机变化
  void _swapAvatarPositions() {
    if (_isSwitching) return;
    _isSwitching = true;

    setState(() {
      final normalAngles = <double>[];
      final fourOrbitAngles = <double>[];
      final fiveOrbitAngles = <double>[];

      // 为每个头像随机生成新位置和大小（保持在原轨道上）
      for (int i = 0; i < _groupA.length; i++) {
        final oldPos = _groupA[i];

        double angle;
        if (oldPos.orbitIndex == 3) {
          // 轨道4：角度区间 0.90-1.0、0.0-0.18、0.48-0.70
          angle = _randomSpecialAngle(fourOrbitAngles, 2);
          fourOrbitAngles.add(angle);
        } else if (oldPos.orbitIndex == 4) {
          // 轨道5：角度区间 0.95-1.0、0.0-0.14、0.47-0.63
          angle = _randomSpecialAngle(fiveOrbitAngles, 3);
          fiveOrbitAngles.add(angle);
        } else {
          angle = _randomNormalAngle(normalAngles);
          normalAngles.add(angle);
        }

        // 保持在同一轨道，随机改变角度和大小
        _groupA[i] = AvatarPosition(
          orbitIndex: oldPos.orbitIndex,
          avatarUrl: oldPos.avatarUrl,
          angle: angle, // 随机新角度
          size: 23.0 + _random.nextDouble() * (48.0 - 23.0), // 随机新大小
        );
      }
    });

    // 延迟重置标志，确保动画完成
    Future.delayed(const Duration(milliseconds: 500), () {
      _isSwitching = false;
    });
  }

  /// 生成一组头像数据（分布在轨道上）
  List<AvatarPosition> _generateAvatarGroup() {
    final List<AvatarPosition> avatars = [];
    // 可用头像URL列表（确保不重复）
    final sampleAvatars = [
      "https://img0.baidu.com/it/u=943600550,2725203741&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img1.baidu.com/it/u=2123294491,257682835&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img1.baidu.com/it/u=3531461935,1644697559&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img0.baidu.com/it/u=314987433,864582596&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img2.baidu.com/it/u=3393108717,2164312358&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img1.baidu.com/it/u=1608391429,3067568250&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img2.baidu.com/it/u=3763202793,1627758777&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img2.baidu.com/it/u=3280885062,2707279109&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img1.baidu.com/it/u=326411899,1575360699&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
      "https://img0.baidu.com/it/u=3530342342,767481791&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500",
    ];
    sampleAvatars.shuffle(_random);
    var urlIndex = 0;

    // 为每条轨道生成1-4个头像
    for (int orbitIndex = 0; orbitIndex < _orbits.length - 1; orbitIndex++) {
      var avatarCount = 1 + _random.nextInt(4); // 1-4个
      if (orbitIndex == 0) {
        avatarCount = 1;
      } else if (orbitIndex == 1) {
        avatarCount = 3;
      } else if (orbitIndex == 2) {
        avatarCount = 4;
      } else if (orbitIndex == 3) {
        avatarCount = 2;
      }

      final usedAngles = <double>[];
      for (int i = 0; i < avatarCount; i++) {
        double angle;
        if (orbitIndex == 2) {
          // 轨道4：角度区间 0.90-1.0、0.0-0.18、0.48-0.70
          angle = _randomSpecialAngle(usedAngles, 2);
        } else if (orbitIndex == 3) {
          // 轨道5：角度区间 0.95-1.0、0.0-0.14、0.47-0.63
          angle = _randomSpecialAngle(usedAngles, 3);
        } else {
          angle = _randomNormalAngle(usedAngles);
        }

        usedAngles.add(angle);

        final size = 23.0 + _random.nextDouble() * (48.0 - 23.0);
        // 保证每个头像使用不同的URL（若超出数量则循环使用，但当前数量足够）
        final avatarUrl = sampleAvatars[urlIndex % sampleAvatars.length];
        urlIndex++;

        avatars.add(
          AvatarPosition(
            orbitIndex: orbitIndex + 1, // 轨道索引从1开始
            angle: angle,
            size: size,
            avatarUrl: avatarUrl,
          ),
        );
      }
    }

    return avatars;
  }

  double _randomNormalAngle(List<double> usedAngles) {
    // 生成不重复的角度（按轨道限定区间）
    double angle;
    int attempts = 0;
    do {
      angle = _random.nextDouble();
      attempts++;
    } while (usedAngles.any((a) => (a - angle).abs() < 0.3) && attempts < 20);

    return angle;
  }

  double _randomSpecialAngle(List<double> usedAngles, int orbitIndex) {
    // 生成不重复的角度（按轨道限定区间）
    double angle;
    int attempts = 0;
    do {
      angle = _randomAngleForOrbit(orbitIndex);
      attempts++;
    } while (usedAngles.any((a) => (a - angle).abs() < 0.1) && attempts < 20);

    return angle;
  }

  /// 按轨道选择角度区间
  double _randomAngleForOrbit(int orbitIndex) {
    // 角度区间按 0.0-1.0 表示 0-2π
    List<List<double>> ranges;
    if (orbitIndex == 2) {
      ranges = [
        [0.90, 1.0],
        [0.0, 0.18],
        [0.48, 0.70],
      ];
    } else if (orbitIndex == 3) {
      ranges = [
        [0.95, 1.0],
        [0.0, 0.14],
        [0.47, 0.63],
      ];
    } else {
      return _random.nextDouble();
    }
    final picked = ranges[_random.nextInt(ranges.length)];
    return picked[0] + _random.nextDouble() * (picked[1] - picked[0]);
  }

  @override
  Widget build(BuildContext context) {
    return PageBase(
      isTransparentAppBar: true,
      backIconColor: CommonColors.white,
      backgroundColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: CommonColors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Stack(
        children: [
          // 背景
          _buildBackground(),
          // 星系图轨道
          _buildGalaxyOrbits(),
          // 中间头像
          _buildCenterAvatar(),
          // 头像层
          _buildAvatarLayer(),
          // 顶部标题
          _buildTitleSection(),
          // 底部控制按钮
          _buildControlButtons(),
        ],
      ),
    );
  }

  /// 背景
  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF0A0E27), const Color(0xFF000000)],
          ),
        ),
        child: Image.asset(
          Assets.videoMatchBg,
          width: Get.width,
          height: Get.height,
        ),
      ),
    );
  }

  /// 星系图轨道
  Widget _buildGalaxyOrbits() {
    return Positioned(
      top: 65.h,
      left: 0,
      right: 0,
      bottom: 75.h,
      child: CustomPaint(painter: GalaxyOrbitPainter(orbits: _orbits)),
    );
  }

  /// 中间头像
  Widget _buildCenterAvatar() {
    return Positioned(
      top: 65.h,
      left: 0,
      right: 0,
      bottom: 75.h,
      child: Center(
        child: ClipOval(
          child: CommonImageView.avatar(
            imageUrl: _centerAvatarUrl,
            width: 56.w,
            height: 56.w,
          ),
        ),
      ),
    );
  }

  /// 头像层
  Widget _buildAvatarLayer() {
    return Positioned(
      top: 65.h,
      left: 0,
      right: 0,
      bottom: 75.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centerX = constraints.maxWidth / 2;
          final centerY = constraints.maxHeight / 2;
          final rotation = 1.06; // 与轨道旋转角度一致

          return Stack(
            children: [
              _buildAvatarStack(
                _groupA,
                centerX,
                centerY,
                rotation,
                constraints,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatarStack(
    List<AvatarPosition> positions,
    double centerX,
    double centerY,
    double rotation,
    BoxConstraints constraints,
  ) {
    return Stack(
      children: List.generate(positions.length, (index) {
        final pos = positions[index];
        if (pos.orbitIndex < 1 || pos.orbitIndex > _orbits.length - 1) {
          return const SizedBox.shrink();
        }

        final orbit = _orbits[pos.orbitIndex];
        final radiusX = constraints.maxWidth * orbit.radiusX;
        final radiusY = constraints.maxHeight * orbit.radiusY;

        // 计算在椭圆轨道上的位置
        final angle = pos.angle * 2 * pi;
        final x = cos(angle) * radiusX;
        final y = sin(angle) * radiusY;

        // 应用旋转
        final rotatedX = x * cos(rotation) - y * sin(rotation);
        final rotatedY = x * sin(rotation) + y * cos(rotation);

        // 转换为全局坐标
        var globalX = centerX + rotatedX;
        var globalY = centerY + rotatedY;

        // 确保头像在屏幕范围内（考虑头像大小）
        final halfSize = pos.size / 2;
        globalX = globalX.clamp(halfSize, constraints.maxWidth - halfSize);
        globalY = globalY.clamp(halfSize, constraints.maxHeight - halfSize);

        return AnimatedPositioned(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          left: globalX - halfSize,
          top: globalY - halfSize,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            width: pos.size.w,
            height: pos.size.w,
            child: _buildAvatar(pos.avatarUrl, pos.size),
          ),
        );
      }),
    );
  }

  /// 构建头像
  Widget _buildAvatar(String avatarUrl, double size) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: CommonColors.white.withOpacity(0.2),
            blurRadius: 8.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: ClipOval(
        child: CommonImageView.avatar(
          imageUrl: avatarUrl,
          width: size.w,
          height: size.w,
        ),
      ),
    );
  }

  /// 顶部标题区域
  Widget _buildTitleSection() {
    return Positioned(
      top: 88.h,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 主标题带光晕效果
          Stack(
            alignment: Alignment.center,
            children: [
              // // 光晕背景
              // Container(
              //   width: 200.w,
              //   height: 60.h,
              //   decoration: BoxDecoration(
              //     shape: BoxShape.rectangle,
              //     borderRadius: BorderRadius.circular(30.r),
              //     boxShadow: [
              //       BoxShadow(
              //         color: CommonColors.white.withOpacity(0.3),
              //         blurRadius: 30.r,
              //         spreadRadius: 10.r,
              //       ),
              //     ],
              //   ),
              // ),
              // 标题文字
              CommonText.instance(
                'Spark a Crush',
                24.sp,
                color: CommonColors.white,
                fontWeight: CommonFontWeight.bold,
                shadows: [
                  Shadow(
                    color: CommonColors.white.withOpacity(0.5),
                    blurRadius: 10.r,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),
          // 副标题
          CommonText.instance(
            'Seek Your Soulmate~',
            14.sp,
            color: CommonColors.white.withOpacity(0.7),
            fontWeight: CommonFontWeight.regular,
          ),
        ],
      ),
    );
  }

  /// 底部控制按钮
  Widget _buildControlButtons() {
    return Positioned(
      bottom: 48.h,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(
                assetName: Assets.videoVideoOn,
                onPressed: () {},
              ),
              SizedBox(width: 64.w),
              _buildControlButton(
                assetName: Assets.videoLocalAudioOn,
                onPressed: () {},
              ),
              SizedBox(width: 64.w),
              _buildControlButton(
                assetName: Assets.videoRemoteAudioOn,
                onPressed: () {},
              ),
            ],
          ),
          SizedBox(height: 24.h),
          _buildControlButton(
            assetName: Assets.videoEndCall,
            bgColor: CommonColors.endCallBgColor,
            onPressed: () {
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  /// 控制按钮
  Widget _buildControlButton({
    required String assetName,
    required VoidCallback onPressed,
    Color? bgColor,
  }) {
    bgColor ??= CommonColors.white;
    return CommonButton(
      minSize: 56.w,
      borderRadius: BorderRadius.zero,
      onPressed: onPressed,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.24),
          border: Border.all(color: bgColor.withOpacity(0.5), width: 0.5),
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: Center(
          child: Image.asset(assetName, width: 28.w, height: 28.w),
        ),
      ),
    );
  }
}

/// 头像位置数据
class AvatarPosition {
  final int orbitIndex; // 轨道索引（1-4，0是最内层不显示头像）
  final double angle; // 角度（0.0-1.0，表示0-2π的比例）
  final double size; // 头像尺寸
  final String avatarUrl; // 头像地址

  AvatarPosition({
    required this.orbitIndex,
    required this.angle,
    required this.size,
    required this.avatarUrl,
  });
}

/// 轨道数据
class Orbit {
  final double radiusX;
  final double radiusY;
  final double rotation;
  final double opacity;
  final List<OrbitDot> dots;

  Orbit({
    required this.radiusX,
    required this.radiusY,
    required this.rotation,
    required this.opacity,
    required this.dots,
  });
}

/// 轨道圆点数据
class OrbitDot {
  final double angle; // 角度（0.0-1.0，表示0-2π的比例）
  final double radius; // 圆点半径
  final double opacity; // 透明度（0.0-1.0）

  OrbitDot({required this.angle, required this.radius, this.opacity = 1.0});
}

/// 星系轨道绘制器
class GalaxyOrbitPainter extends CustomPainter {
  GalaxyOrbitPainter({required this.orbits});

  final List<Orbit> orbits;

  @override
  void paint(Canvas canvas, Size size) {
    final baseColor = CommonColors.orbitColor;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    for (var orbit in orbits) {
      canvas.save();
      canvas.translate(centerX, centerY);
      canvas.rotate(orbit.rotation);

      final radiusX = size.width * orbit.radiusX;
      final radiusY = size.height * orbit.radiusY;
      final opacity = orbit.opacity;
      final dots = orbit.dots;

      final path = Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radiusX * 2,
            height: radiusY * 2,
          ),
        );

      // 轨道线：由内向外颜色逐渐变浅，使用径向渐变模拟
      final orbitRect = Rect.fromCenter(
        center: Offset.zero,
        width: radiusX * 2,
        height: radiusY * 2,
      );
      final gradientPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = RadialGradient(
          center: Alignment.centerLeft,
          radius: 2,
          colors: [baseColor.withOpacity(0), baseColor.withOpacity(opacity)],
          stops: const [0, 1.0],
        ).createShader(orbitRect);
      canvas.drawPath(path, gradientPaint);

      // 绘制圆点
      final dotPaint = Paint()..style = PaintingStyle.fill;
      for (final dot in dots) {
        final angle = dot.angle * 2 * pi;
        final x = cos(angle) * radiusX;
        final y = sin(angle) * radiusY;
        dotPaint.color = CommonColors.white.withOpacity(dot.opacity);
        canvas.drawCircle(Offset(x, y), dot.radius, dotPaint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
