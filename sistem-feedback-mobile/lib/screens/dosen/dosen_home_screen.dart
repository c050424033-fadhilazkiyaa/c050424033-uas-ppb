import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/kelas_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kelas_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/shimmer_card.dart';

class DosenHomeScreen extends ConsumerWidget {
  const DosenHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState  = ref.watch(authProvider);
    final kelasState = ref.watch(kelasProvider);
    final user       = authState.user;

    final inisial = user?.name.isNotEmpty == true
        ? user!.name.split(' ').take(2).map((w) => w[0].toUpperCase()).join()
        : 'D';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(kelasProvider.notifier).fetchKelas(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Header Greeting ─────────────────────────────────────────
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
                            'Halo, ${user?.name.split(' ').first ?? "Dosen"} 👋',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${kelasState.kelasList.length} kelas yang Anda ajar',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Avatar + logout
                    Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              inisial,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            await ref.read(authProvider.notifier).logout();
                            if (context.mounted) {
                              context.go(AppRoutes.login);
                            }
                          },
                          child: Text(
                            'Keluar',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Section Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text('Kelas Saya', style: AppTextStyles.titleMedium),
              ),
            ),

            // ── Daftar Kelas ─────────────────────────────────────────────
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
                  subtitle: 'Anda belum mengajar kelas manapun saat ini.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final kelas = kelasState.kelasList[index];
                      return _DosenKelasCard(
                        kelas: kelas,
                        onRekapTap: () => context.push(
                          AppRoutes.rekapKelas.replaceFirst(':kelasId', '${kelas.id}'),
                        ),
                      );
                    },
                    childCount: kelasState.kelasList.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DosenKelasCard extends StatelessWidget {
  final KelasModel kelas;
  final VoidCallback onRekapTap;

  const _DosenKelasCard({required this.kelas, required this.onRekapTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
                      kelas.displayName,
                      style: AppTextStyles.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${kelas.mataKuliah?.sks ?? "-"} SKS  ·  Semester ${kelas.mataKuliah?.semester ?? "-"}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),

          Row(
            children: [
              // Jumlah mahasiswa
              const Icon(Icons.people_outline_rounded, size: 14, color: AppColors.textSecond),
              const SizedBox(width: 4),
              Text(
                '${kelas.jumlahMahasiswa ?? "-"} mahasiswa',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(width: 14),
              // Tahun ajaran
              const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecond),
              const SizedBox(width: 4),
              Text(kelas.tahunAjaran, style: AppTextStyles.bodySmall),
              const Spacer(),
              // Tombol Lihat Rekap
              GestureDetector(
                onTap: onRekapTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
                    'Lihat Rekap',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

