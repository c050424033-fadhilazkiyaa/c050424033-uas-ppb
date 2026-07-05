import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/feedback_model.dart';
import '../../providers/feedback_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/feedback_card.dart';
import '../../widgets/shimmer_card.dart';

class RiwayatFeedbackScreen extends ConsumerStatefulWidget {
  const RiwayatFeedbackScreen({super.key});

  @override
  ConsumerState<RiwayatFeedbackScreen> createState() => _RiwayatFeedbackScreenState();
}

class _RiwayatFeedbackScreenState extends ConsumerState<RiwayatFeedbackScreen> {
  int _selectedFilter = 0;
  final _filters = ['Semua', 'Bulan Ini', 'Semester Ini'];

  List<FeedbackModel> _applyFilter(List<FeedbackModel> feedbacks) {
    if (_selectedFilter == 0) return feedbacks;

    final now = DateTime.now();
    return feedbacks.where((f) {
      if (f.createdAt == null) return false;
      final dt = DateTime.tryParse(f.createdAt!);
      if (dt == null) return false;

      if (_selectedFilter == 1) {
        // Bulan ini
        return dt.year == now.year && dt.month == now.month;
      } else {
        // Semester ini (Gasal: Jul-Des, Genap: Jan-Jun)
        final gasal = now.month >= 7;
        if (gasal) {
          return dt.year == now.year && dt.month >= 7;
        } else {
          return dt.year == now.year && dt.month <= 6;
        }
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final riwayatAsync = ref.watch(riwayatFeedbackProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Riwayat Feedback'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: () => ref.invalidate(riwayatFeedbackProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter Chips ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final isSelected = i == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppGradients.primary : null,
                          color: isSelected ? null : Colors.transparent,
                          borderRadius: AppRadius.pill,
                          border: isSelected
                              ? null
                              : Border.all(color: const Color(0xFFD1D5DB), width: 1),
                        ),
                        child: Text(
                          _filters[i],
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textSecond,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────────────────
          Expanded(
            child: riwayatAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ShimmerList(count: 4),
              ),
              error: (e, __) => ErrorStateWidget(
                message: e.toString(),
                onRetry: () => ref.invalidate(riwayatFeedbackProvider),
              ),
              data: (feedbacks) {
                final filtered = _applyFilter(feedbacks);

                if (feedbacks.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.feedback_outlined,
                    title: 'Belum Ada Riwayat',
                    subtitle: 'Kamu belum pernah mengirimkan feedback.\nMulai berikan feedback sekarang!',
                    actionLabel: 'Beri Feedback',
                    onAction: () => Navigator.of(context).pop(),
                  );
                }

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.filter_list_off_rounded,
                    title: 'Tidak Ada Data',
                    subtitle: 'Tidak ada feedback pada periode "${_filters[_selectedFilter]}".',
                    actionLabel: 'Tampilkan Semua',
                    onAction: () => setState(() => _selectedFilter = 0),
                    iconColor: AppColors.textSecond,
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async => ref.invalidate(riwayatFeedbackProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => FeedbackCard(feedback: filtered[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

