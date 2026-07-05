import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../utils/app_theme.dart';

/// ShimmerCard — mereplikasi shape FeedbackCard dengan animasi shimmer saat loading
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8EAFF),
      highlightColor: const Color(0xFFF5F6FF),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon placeholder
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.medium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.small,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Subtitle
                      Container(
                        height: 11,
                        width: 140,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppRadius.small,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Chip placeholder
                Container(
                  height: 26,
                  width: 70,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.pill,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Stars placeholder
            Row(
              children: List.generate(5, (_) => Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Container(
                  width: 18, height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menampilkan beberapa ShimmerCard sekaligus
class ShimmerList extends StatelessWidget {
  final int count;
  const ShimmerList({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (_) => const ShimmerCard()),
    );
  }
}

/// Shimmer untuk stats card kecil
class ShimmerStatCard extends StatelessWidget {
  const ShimmerStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8EAFF),
      highlightColor: const Color(0xFFF5F6FF),
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.medium,
              ),
            ),
            const SizedBox(height: 10),
            Container(height: 22, width: 40, color: Colors.white),
            const SizedBox(height: 6),
            Container(height: 10, width: 70, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

