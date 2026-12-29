import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/local/l10n.dart';
import '../../core.dart';

/// Modern branded splash overlay shown smoothly on top of the first frame
/// while the app settles, then fades and scales away cleanly leaving zero
/// residual layers in the widget tree.
class ModernSplashOverlay extends StatefulWidget {
  const ModernSplashOverlay({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ModernSplashOverlay> createState() => _ModernSplashOverlayState();
}

class _ModernSplashOverlayState extends State<ModernSplashOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _exitController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _lineProgress;
  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;

  Timer? _holdTimer;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.3, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _lineProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
    );

    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );

    _introController.forward();
    _holdTimer = Timer(const Duration(milliseconds: 1050), () {
      if (!mounted) return;
      _exitController.forward().whenComplete(() {
        if (mounted) {
          setState(() => _dismissed = true);
        }
      });
    });
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _introController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return widget.child;

    final isDark = context.isDark;
    final isArabic = context.isArabicLang;
    final appName = AppStrings.maybeOf(context)?.appName ?? '';
    final subtitle = HomeStrings.splashSubtitle(isArabic);

    final bgTop = isDark ? const Color(0xFF0E1A14) : const Color(0xFFF6F9F2);
    final bgBottom = isDark ? const Color(0xFF16281F) : const Color(0xFFE8F0E0);
    final accent = isDark ? const Color(0xFFB5E08C) : const Color(0xFF4C6B32);
    final titleColor = isDark ? const Color(0xFFF2F6EE) : const Color(0xFF1B2B18);
    final subtitleColor = isDark ? const Color(0xFFB3C4AD) : const Color(0xFF4F6249);
    final badgeSurface = isDark ? const Color(0xFF1B2E23) : Colors.white;

    return Stack(
      children: [
        widget.child,
        AnimatedBuilder(
          animation: Listenable.merge([_introController, _exitController]),
          builder: (context, _) {
            final isExiting = _exitController.value > 0.0;
            return IgnorePointer(
              ignoring: isExiting,
              child: Opacity(
                opacity: _exitFade.value,
                child: Transform.scale(
                  scale: _exitScale.value,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [bgTop, bgBottom],
                        ),
                      ),
                      child: SafeArea(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Subtle geometric decorative glow at top
                            Positioned(
                              top: -120,
                              child: Container(
                                width: 320,
                                height: 320,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      accent.withValues(alpha: isDark ? 0.14 : 0.12),
                                      accent.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Concentric subtle halo rings + elevated logo + titles
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 210,
                                  height: 210,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Opacity(
                                        opacity: _logoFade.value * 0.45,
                                        child: Container(
                                          width: 196,
                                          height: 196,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: accent.withValues(alpha: isDark ? 0.18 : 0.2),
                                              width: 1.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Opacity(
                                        opacity: _logoFade.value * 0.7,
                                        child: Container(
                                          width: 152,
                                          height: 152,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: accent.withValues(alpha: isDark ? 0.06 : 0.05),
                                            border: Border.all(
                                              color: accent.withValues(alpha: isDark ? 0.24 : 0.25),
                                              width: 1.1,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Opacity(
                                        opacity: _logoFade.value,
                                        child: Transform.scale(
                                          scale: _logoScale.value,
                                          child: Container(
                                            width: 108,
                                            height: 108,
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              color: badgeSurface,
                                              borderRadius: BorderRadius.circular(28),
                                              border: Border.all(
                                                color: accent.withValues(alpha: isDark ? 0.35 : 0.24),
                                                width: 1.4,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: isDark
                                                      ? Colors.black.withValues(alpha: 0.45)
                                                      : accent.withValues(alpha: 0.2),
                                                  blurRadius: 28,
                                                  offset: const Offset(0, 12),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(16),
                                              child: Image.asset(
                                                AppImages.appLogo,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                SlideTransition(
                                  position: _textSlide,
                                  child: Opacity(
                                    opacity: _textFade.value,
                                    child: Column(
                                      children: [
                                        Text(
                                          appName,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: AppFontsEnum.uthmanic.name,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            color: titleColor,
                                            height: 1.3,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 28),
                                          child: Text(
                                            subtitle,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: AppFontsEnum.uthmanic.name,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                              color: subtitleColor,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                // Delicate animated accent line
                                Container(
                                  width: 120,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: isDark ? 0.18 : 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  alignment: AlignmentDirectional.centerStart,
                                  child: FractionallySizedBox(
                                    widthFactor: _lineProgress.value.clamp(0.0, 1.0),
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
