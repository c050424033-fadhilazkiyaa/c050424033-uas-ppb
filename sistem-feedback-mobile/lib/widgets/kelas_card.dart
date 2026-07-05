import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/kelas_model.dart';
import '../utils/app_theme.dart';

/// KelasCard — tampilan kartu mata kuliah di halaman beranda mahasiswa
class KelasCard extends StatefulWidget {
  final KelasModel kelas;
  final VoidCallback? onTap;

  const KelasCard({super.key, required this.kelas, this.onTap});

  @override
  State<KelasCard> createState() => _KelasCardState();
}

class _KelasCardState extends State<KelasCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final sudah = widget.kelas.sudahFeedback ?? false;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        if (!sudah) widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: (_isPressed && !sudah && !reduceMotion) ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: AppRadius.card,
            boxShadow: AppShadows.card,
            border: sudah
                ? Border.all(color: AppColors.success.withValues(alpha: 0.3), width: 1)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ── Icon ─────────────────────────────────────────────────
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: sudah
                        ? const LinearGradient(colors: [Color(0xFFE6FBF5), Color(0xFFD0F7EE)])
                        : AppGradients.softPurple,
                    borderRadius: AppRadius.medium,
                  ),
                  child: Icon(
                    sudah ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                    color: sudah ? AppColors.success : AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),

                // ── Info ──────────────────────────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.kelas.mataKuliah?.namaMk ?? 'Mata Kuliah',
                        style: AppTextStyles.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Dosen: ${widget.kelas.dosen?.name ?? "-"}',
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.kelas.tahunAjaran,
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecond.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // ── Status ────────────────────────────────────────────────
                if (sudah)
                  _buildDoneChip()
                else
                  _buildActionChip(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: AppRadius.pill,
      ),
      child: Text(
        'Selesai',
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.success,
        ),
      ),
    );
  }

  Widget _buildActionChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: AppRadius.pill,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        'Isi Sekarang',
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

