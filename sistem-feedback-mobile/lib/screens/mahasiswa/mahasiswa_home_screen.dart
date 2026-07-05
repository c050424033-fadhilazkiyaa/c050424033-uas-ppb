import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/auth_provider.dart';
import '../../providers/feedback_provider.dart';
import '../../providers/kelas_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/kelas_card.dart';
import '../../widgets/shimmer_card.dart';

class MahasiswaHomeScreen extends ConsumerWidget {
  const MahasiswaHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState  = ref.watch(authProvider);
    final kelasState = ref.watch(kelasProvider);
    final periode    = ref.watch(periodeAktifProvider);
    final user       = authState.user;

    // Statistik sederhana dari data kelas
    final totalKelas     = kelasState.kelasList.length;
    final sudahFeedback  = kelasState.kelasList.where((k) => k.sudahFeedback == true).length;
    final belumFeedback  = totalKelas - sudahFeedback;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(kelasProvider.notifier).fetchKelas(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── A. Header Greeting Card ─────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${user?.name.split(' ').first ?? "Mahasiswa"} 👋',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          periode.when(
                            data: (p) => Text(
                              p != null ? '📅 ${p.namaPeriode}' : 'Belum ada periode aktif',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    // Avatar inisial
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          (user?.name.isNotEmpty == true)
                              ? user!.name[0].toUpperCase()
                              : 'M',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── B. Quick Stats Row ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    _StatCard(
                      label: 'Terkirim',
                      value: '$sudahFeedback',
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: AppColors.success,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'Kelas Aktif',
                      value: '$totalKelas',
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'Perlu Diisi',
                      value: '$belumFeedback',
                      icon: Icons.pending_actions_rounded,
                      iconColor: AppColors.warning,
                    ),
                  ],
                ),
              ),
            ),

            // ── C. Section "Mata Kuliah Perlu Feedback" ─────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  children: [
                    Text('Perlu Feedback', style: AppTextStyles.titleMedium),
                    const Spacer(),
                    if (kelasState.kelasList.isNotEmpty)
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.riwayatFeedback),
                        child: Text(
                          'Lihat Riwayat',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── D. Daftar Kelas ─────────────────────────────────────────
            if (kelasState.isLoading && kelasState.kelasList.isEmpty)
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(child: ShimmerList(count: 3)),
              )
            else if (kelasState.errorMessage != null)
              SliverFillRemaining(
                child: ErrorStateWidget(
                  message: kelasState.errorMessage!,
                  onRetry: () => ref.read(kelasProvider.notifier).fetchKelas(),
                ),
              )
            else if (kelasState.kelasList.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateWidget(
                  icon:     Icons.class_outlined,
                  title:    'Belum Ada Kelas',
                  subtitle: 'Kamu belum terdaftar di kelas manapun saat ini.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= kelasState.kelasList.length) {
                        return kelasState.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                                ),
                              )
                            : null;
                      }
                      final kelas = kelasState.kelasList[index];
                      return KelasCard(
                        kelas: kelas,
                        onTap: () => context.push(
                          AppRoutes.formFeedback.replaceFirst(':kelasId', '${kelas.id}'),
                        ),
                      );
                    },
                    childCount: kelasState.kelasList.length + (kelasState.hasNextPage ? 1 : 0),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartu statistik kecil
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: AppRadius.small,
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecond,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

