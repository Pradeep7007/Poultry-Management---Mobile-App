import 'package:flutter/material.dart';
import 'smooth_circular_loader.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final loader = SmoothCircularLoader(
      size: 18,
      strokeWidth: 2.2,
      color: Theme.of(context).colorScheme.onPrimary,
    );

    if (icon != null) {
      return ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading ? loader : Icon(icon),
        label: Text(label),
      );
    }
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading ? loader : Text(label),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final loader = SmoothCircularLoader(
      size: 18,
      strokeWidth: 2.2,
      color: Theme.of(context).colorScheme.primary,
    );

    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading ? loader : Icon(icon),
        label: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading ? loader : Text(label),
    );
  }
}
