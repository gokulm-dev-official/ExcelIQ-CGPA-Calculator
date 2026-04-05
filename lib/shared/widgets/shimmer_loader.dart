import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/color_tokens.dart';

class ShimmerLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const ShimmerLoader({
    super.key,
    this.width = double.infinity,
    this.height = 80,
    this.borderRadius = 16,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1F2937) : Colors.grey.shade200,
      highlightColor: isDark ? const Color(0xFF374151) : Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  /// Card-shaped shimmer loader
  static Widget card({double height = 120, EdgeInsetsGeometry? margin}) {
    return ShimmerLoader(
      height: height,
      borderRadius: 20,
      margin: margin ?? const EdgeInsets.only(bottom: 16),
    );
  }

  /// Circle shimmer (for avatars / rings)
  static Widget circle({double size = 60}) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Shimmer.fromColors(
          baseColor: isDark ? const Color(0xFF1F2937) : Colors.grey.shade200,
          highlightColor: isDark ? const Color(0xFF374151) : Colors.grey.shade100,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? AppColors.surface : Colors.white,
            ),
          ),
        );
      },
    );
  }

  /// Text line shimmer
  static Widget textLine({double width = 200, double height = 16}) {
    return ShimmerLoader(
      width: width,
      height: height,
      borderRadius: 8,
    );
  }

  /// Dashboard skeleton
  static Widget dashboardSkeleton() {
    return Column(
      children: [
        // Hero card
        card(height: 200, margin: const EdgeInsets.only(bottom: 24)),
        // Quick stats row
        Row(
          children: [
            Expanded(child: card(height: 80)),
            const SizedBox(width: 12),
            Expanded(child: card(height: 80)),
            const SizedBox(width: 12),
            Expanded(child: card(height: 80)),
          ],
        ),
        const SizedBox(height: 16),
        // Activity cards
        card(height: 60),
        card(height: 60),
        card(height: 60),
      ],
    );
  }
}
