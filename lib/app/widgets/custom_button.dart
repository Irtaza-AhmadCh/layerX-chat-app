import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/app_colors.dart';
import '../config/app_text_style.dart';

class CustomAnimatedButton extends StatefulWidget {
  final String title;
  final VoidCallback onPressed;
  final Gradient? gradient;
  final double? borderRadius;
  final double? height;
  final double? width;
  final TextStyle? textStyle;
  final Widget? icon;
  final bool isGradientEnabled;
  final Color? bgColor;
  final Color? borderColor;
  final GlobalKey? textKey;
  final EdgeInsetsGeometry? padding;
  final bool showShadow;

  const CustomAnimatedButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.gradient,
    this.borderRadius,
    this.height,
    this.width,
    this.textStyle,
    this.padding,
    this.icon,
    this.isGradientEnabled = false,
    this.bgColor = AppColors.black,
    this.borderColor,
    this.textKey,
    this.showShadow = true,
  });

  @override
  State<CustomAnimatedButton> createState() => _CustomAnimatedButtonState();
}

class _CustomAnimatedButtonState extends State<CustomAnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _pressController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _heightAnimation;
  late Animation<double> _widthAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _paddingAnimation;
  late Animation<double> _shadowBlurAnimation;
  late Animation<Offset> _shadowOffsetAnimation;
  late Animation<double> _innerShadowAnimation;

  bool _isPressed = false;

  @override
  void initState() {
    super.initState();

    // Press animation controller
    _pressController = AnimationController(duration: const Duration(milliseconds: 60), vsync: this);

    // Scale animation for subtle size change
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));

    // Height animation for vertical compression
    _heightAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOutQuart));

    // Width animation for horizontal expansion
    _widthAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOutBack));

    // Elevation animation
    _elevationAnimation = Tween<double>(begin: 6.0, end: 1.0).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));

    // Color animation for press feedback
    _colorAnimation = ColorTween(
      begin: widget.bgColor ?? AppColors.black,
      end: (widget.bgColor ?? AppColors.black).withOpacity(0.85),
    ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));

    // Padding animation for content adjustment
    _paddingAnimation = Tween<double>(begin: 0.0, end: 4.0).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic));

    // Shadow blur animation for neumorphism
    _shadowBlurAnimation = Tween<double>(begin: 12.0, end: 4.0).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));

    // Shadow offset animation for depth
    _shadowOffsetAnimation = Tween<Offset>(
      begin: const Offset(0, 6),
      end: const Offset(0, 2),
    ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));

    // Inner shadow animation for pressed effect
    _innerShadowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic));
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.selectionClick();
    setState(() => _isPressed = true);
    _pressController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _pressController.reverse();

    // Slight delay for better feel
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.selectionClick();
      widget.onPressed();
    });
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final double defaultHeight = widget.height ?? 55.h;
    final double defaultWidth = widget.width ?? double.infinity;
    final double borderRadius = widget.borderRadius ?? 50.sp;

    return Container(
      height: defaultHeight,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _scaleAnimation,
          _heightAnimation,
          _widthAnimation,
          _elevationAnimation,
          _colorAnimation,
          _paddingAnimation,
          _shadowBlurAnimation,
          _shadowOffsetAnimation,
          _innerShadowAnimation,
        ]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(borderRadius),
              elevation: _elevationAnimation.value,
              shadowColor: widget.isGradientEnabled ? AppColors.primary.withOpacity(0.3) : Colors.black.withOpacity(0.15),
              child: GestureDetector(
                onTapDown: _handleTapDown,
                onTapUp: _handleTapUp,
                onTapCancel: _handleTapCancel,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutQuart,
                  height: defaultHeight * _heightAnimation.value,
                  width: defaultWidth == double.infinity ? defaultWidth : defaultWidth * _widthAnimation.value,
                  margin: EdgeInsets.symmetric(horizontal: _paddingAnimation.value),
                  padding: widget.padding ?? EdgeInsets.symmetric(horizontal: 16.w + _paddingAnimation.value, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: widget.isGradientEnabled ? null : _colorAnimation.value,
                    gradient: !widget.isGradientEnabled
                        ? null
                        : widget.gradient ??
                        LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primary, AppColors.primary.withOpacity(0.85), AppColors.white.withOpacity(0.9)],
                          stops: const [0.0, 0.6, 1.0],
                        ),
                    border: Border.all(color: widget.borderColor ?? AppColors.transparent, width: _isPressed ? 0.5 : 1.0),
                    borderRadius: BorderRadius.circular(borderRadius),
                    boxShadow: widget.showShadow
                        ? [
                      // Main outer shadow (light source from top-left)
                      BoxShadow(
                        color: widget.isGradientEnabled
                            ? AppColors.primary.withOpacity(0.3 * (1 - _innerShadowAnimation.value))
                            : Colors.black.withOpacity(0.15 * (1 - _innerShadowAnimation.value)),
                        blurRadius: _shadowBlurAnimation.value,
                        offset: _shadowOffsetAnimation.value,
                        spreadRadius: _isPressed ? -1 : 0,
                      ),
                      // Secondary shadow for depth (darker, offset differently)
                      BoxShadow(
                        color: widget.isGradientEnabled
                            ? AppColors.primary.withOpacity(0.15 * (1 - _innerShadowAnimation.value))
                            : Colors.black.withOpacity(0.08 * (1 - _innerShadowAnimation.value)),
                        blurRadius: _shadowBlurAnimation.value * 1.5,
                        offset: Offset(_shadowOffsetAnimation.value.dx * 1.5, _shadowOffsetAnimation.value.dy * 1.2),
                        spreadRadius: _isPressed ? -2 : -1,
                      ),
                      // Highlight shadow (light from top-left)
                      if (!_isPressed) BoxShadow(color: Colors.white.withOpacity(0.1), blurRadius: 4, offset: const Offset(-2, -2), spreadRadius: 0),
                    ]
                        : [],
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null)
                              AnimatedScale(
                                scale: _isPressed ? 0.95 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutBack,
                                child: widget.icon!,
                              ),
                            if (widget.icon != null) AnimatedContainer(duration: const Duration(milliseconds: 180), width: _isPressed ? 4.w : 6.w),
                            Flexible(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeInOutCubic,
                                style: (widget.textStyle ?? AppTextStyles.customText14(color: AppColors.white, fontWeight: FontWeight.w500)).copyWith(
                                  letterSpacing: _isPressed ? 0.2 : 0.5,
                                  fontSize: _isPressed ? (widget.textStyle?.fontSize ?? 15) * 0.98 : (widget.textStyle?.fontSize ?? 15),
                                ),
                                child: Text(widget.title, key: widget.textKey, overflow: TextOverflow.ellipsis, maxLines: 1, textAlign: TextAlign.center),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
