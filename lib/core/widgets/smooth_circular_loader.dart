import 'package:flutter/material.dart';

class SmoothCircularLoader extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;
  final String? label;

  const SmoothCircularLoader({
    super.key,
    this.size = 36.0,
    this.strokeWidth = 3.0,
    this.color,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).colorScheme.primary;

    final loaderWidget = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(themeColor),
        strokeCap: StrokeCap.round,
      ),
    );

    if (label != null && label!.isNotEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          loaderWidget,
          const SizedBox(height: 12),
          Text(
            label!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      );
    }

    return Center(child: loaderWidget);
  }
}
