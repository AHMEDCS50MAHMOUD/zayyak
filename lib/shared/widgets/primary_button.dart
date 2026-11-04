import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';

enum _ButtonVariant { filled, outlined, text }

/// Single consistent button with loading state.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.width,
    this.height = 52,
    super.key,
  }) : _variant = _ButtonVariant.filled;

  const PrimaryButton.outlined({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.width,
    this.height = 52,
    super.key,
  }) : _variant = _ButtonVariant.outlined;

  const PrimaryButton.text({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.width,
    this.height = 44,
    super.key,
  }) : _variant = _ButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Widget? icon;
  final double? width;
  final double height;
  final _ButtonVariant _variant;

  Widget get _child => loading
      ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(AppColors.white),
          ),
        )
      : icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [icon!, const SizedBox(width: 8), Text(label)],
            );

  @override
  Widget build(BuildContext context) {
    final minSize = Size(width ?? double.infinity, height);
    switch (_variant) {
      case _ButtonVariant.filled:
        return SizedBox(
          width: width,
          child: FilledButton(
            onPressed: loading ? null : onPressed,
            style: FilledButton.styleFrom(minimumSize: minSize),
            child: _child,
          ),
        );
      case _ButtonVariant.outlined:
        return SizedBox(
          width: width,
          child: OutlinedButton(
            onPressed: loading ? null : onPressed,
            style: OutlinedButton.styleFrom(minimumSize: minSize),
            child: _child,
          ),
        );
      case _ButtonVariant.text:
        return SizedBox(
          width: width,
          child: TextButton(
            onPressed: loading ? null : onPressed,
            child: _child,
          ),
        );
    }
  }
}
