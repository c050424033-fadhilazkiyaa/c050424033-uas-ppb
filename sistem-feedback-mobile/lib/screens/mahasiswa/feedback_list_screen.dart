import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/kelas_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/kelas_card.dart';
import '../../widgets/shimmer_card.dart';

/// Halaman tab "Feedback" — daftar semua kelas yang bisa diberikan feedback
class FeedbackListScreen extends ConsumerWidget {
  const FeedbackListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kelasState = ref.watch(kelasProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Beri Feedback'),
      ),
      body: Column(
        children: [
          // Deskripsi
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                gradient: AppGradients.softPurple,
                borderRadius: AppRadius.medium,
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pilih mata kuliah yang ingin kamu berikan feedback.',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ref.read(kelasProvider.notifier).fetchKelas(),
              child: kelasState.isLoading && kelasState.kelasList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: ShimmerList(count: 4),
                    )
                  : kelasState.errorMessage != null
                      ? ErrorStateWidget(
                          message: kelasState.errorMessage!,
                          onRetry: () => ref.read(kelasProvider.notifier).fetchKelas(),
                        )
                      : kelasState.kelasList.isEmpty
                          ? const EmptyStateWidget(
                              icon:     Icons.class_outlined,
                              title:    'Belum Ada Kelas',
                              subtitle: 'Kamu belum terdaftar di kelas manapun saat ini.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: kelasState.kelasList.length,
                              itemBuilder: (_, i) {
                                final kelas = kelasState.kelasList[i];
                                return KelasCard(
                                  kelas: kelas,
                                  onTap: () => context.push(
                                    AppRoutes.formFeedback.replaceFirst(':kelasId', '${kelas.id}'),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

