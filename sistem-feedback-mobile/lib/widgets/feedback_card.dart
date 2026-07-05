import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/feedback_model.dart';
import '../utils/app_theme.dart';

/// FeedbackCard reusable — menampilkan satu feedback dengan rating bintang, status chip
class FeedbackCard extends StatelessWidget {
  final FeedbackModel feedback;
  final VoidCallback? onTap;

  const FeedbackCard({super.key, required this.feedback, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = feedback.createdAt != null
        ? _formatDate(feedback.createdAt!)
        : '-';

    // Hitung rata-rata rating dari jawaban bertipe skala
    final skalaJawaban = feedback.jawaban
        .where((j) => j.tipe == 'skala')
        .map((j) => int.tryParse(j.jawaban) ?? 0)
        .toList();
    final avgRating = skalaJawaban.isEmpty
        ? 0.0
        : skalaJawaban.reduce((a, b) => a + b) / skalaJawaban.length;

    final namaKelas = feedback.kelas?.mataKuliah?.namaMk ?? 'Mata Kuliah';
    final namaDosen = feedback.kelas?.dosen?.name ?? '-';
    final isAnonim  = feedback.isAnonim;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon MK
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.softPurple,
                      borderRadius: AppRadius.medium,
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaKelas,
                          style: AppTextStyles.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          namaDosen,
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dateStr,
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecond.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Status chip
                  _StatusChip(isAnonim: isAnonim),
                ],
              ),

              const SizedBox(height: 12),

              // ── Rating Stars ─────────────────────────────────────────────
              Row(
                children: [
                  ...List.generate(5, (i) {
                    final filled = (i + 1) <= avgRating.round();
                    return Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: filled ? AppColors.warning : const Color(0xFFD1D5DB),
                      size: 18,
                    );
                  }),
                  const SizedBox(width: 8),
                  Text(
                    avgRating > 0
                        ? avgRating.toStringAsFixed(1)
                        : 'Belum ada rating',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecond, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return raw;
    }
  }
}

class _StatusChip extends StatelessWidget {
  final bool isAnonim;
  const _StatusChip({required this.isAnonim});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: AppRadius.pill,
      ),
      child: Text(
        isAnonim ? 'Anonim' : 'Terkirim',
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.success,
        ),
      ),
    );
  }
}

