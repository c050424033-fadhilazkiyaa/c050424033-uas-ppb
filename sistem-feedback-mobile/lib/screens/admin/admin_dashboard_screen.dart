import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../utils/constants.dart';

import '../../providers/auth_provider.dart';
import '../../providers/feedback_provider.dart';
import '../../providers/kelas_provider.dart';
import '../../providers/rekap_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState   = ref.watch(authProvider);
    final kelasState  = ref.watch(kelasProvider);
    final periode     = ref.watch(periodeAktifProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(periodeAktifProvider);
          await ref.read(kelasProvider.notifier).fetchKelas();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Greeting ──────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primaryContainer, colorScheme.tertiaryContainer],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.admin_panel_settings_rounded, size: 36),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(authState.user?.name ?? 'Admin',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const Text('Administrator Sistem'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Statistik ─────────────────────────────────────────────────────
            Text('Statistik', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatCard(
                  icon:  Icons.class_rounded,
                  label: 'Total Kelas',
                  value: '${kelasState.kelasList.length}',
                  color: colorScheme.primaryContainer,
                ),
                const SizedBox(width: 12),
                periode.when(
                  loading: () => const Expanded(child: LoadingWidget()),
                  error:   (_, __) => const Expanded(child: SizedBox()),
                  data: (p) => _StatCard(
                    icon:  p != null ? Icons.check_circle_outline : Icons.block_outlined,
                    label: 'Periode Aktif',
                    value: p != null ? 'Aktif' : 'Tidak Ada',
                    color: p != null ? const Color(0xFFD1FAE5) : colorScheme.errorContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Periode Aktif Info ─────────────────────────────────────────────
            Text('Periode Feedback', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            periode.when(
              loading: () => const LoadingWidget(),
              error:   (_, __) => const ErrorStateWidget(message: 'Gagal memuat periode'),
              data: (p) => p != null
                  ? Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available_rounded),
                        title:    Text(p.namaPeriode, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${p.tanggalMulai} s/d ${p.tanggalSelesai}'),
                        trailing: const Chip(
                          label: Text('Aktif', style: TextStyle(fontSize: 12)),
                          backgroundColor: Color(0xFFD1FAE5),
                        ),
                      ),
                    )
                  : const EmptyStateWidget(
                      icon:     Icons.event_busy_rounded,
                      title:    'Tidak Ada Periode Aktif',
                      subtitle: 'Buat periode feedback baru untuk membuka pengisian.',
                    ),
            ),
            const SizedBox(height: 20),

            // ── Rekap Singkat Semua Kelas ─────────────────────────────────────
            Text('Rekap Semua Kelas', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Consumer(
              builder: (context, ref, _) {
                final rekapAsync = ref.watch(rekapSemuaProvider(null));
                return rekapAsync.when(
                  loading: () => const LoadingWidget(),
                  error:   (e, __) => ErrorStateWidget(message: e.toString()),
                  data: (kelas) {
                    if (kelas.isEmpty) {
                      return const EmptyStateWidget(
                        icon:     Icons.bar_chart_rounded,
                        title:    'Belum Ada Rekap',
                        subtitle: 'Data rekap akan muncul setelah mahasiswa mengisi feedback.',
                      );
                    }
                    return Column(
                      children: kelas.map((k) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colorScheme.primaryContainer,
                            child: Text('${k['total_responden'] ?? 0}',
                                style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold)),
                          ),
                          title: Text(k['nama_mk'] as String? ?? '-',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${k['dosen'] ?? '-'} • ${k['tahun_ajaran'] ?? '-'}'),
                          trailing: Text('${k['total_responden'] ?? 0} responden',
                              style: textTheme.bodySmall),
                        ),
                      )).toList(),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 8),
            Text(value, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

