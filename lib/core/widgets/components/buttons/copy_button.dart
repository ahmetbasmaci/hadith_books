import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core.dart';

class CopyButton extends StatefulWidget {
  const CopyButton({super.key, required this.content, this.onDone});
  final String content;
  final VoidCallback? onDone;
  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> with SingleTickerProviderStateMixin {
  bool isCopyed = false;
  late final AnimationController _animationController;

  @override
  void initState() {
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

    super.initState();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final neutral = colors.onBackground.withValues(alpha: 0.68);
    return AnimatedIconParent(
      color: isCopyed ? colors.success : neutral,
      isActive: isCopyed,
      child: isCopyed
          ? AppIcons.copyFillIcon(key: const ValueKey('key1'), color: colors.success)
          : AppIcons.copyIcon(key: const ValueKey('key2'), color: neutral),
      onPressed: () => copyPressed(),
    );
  }

  Future<void> copyPressed() async {
    HapticFeedback.lightImpact();
    if (mounted) {
      _animationController.forward();
    }
    ClipboardHelper.copyText(widget.content);
    setState(() => isCopyed = true);
    widget.onDone?.call();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted && _animationController.isCompleted) {
      _animationController.reverse();
    }

    if (mounted) setState(() => isCopyed = false);
  }
}
