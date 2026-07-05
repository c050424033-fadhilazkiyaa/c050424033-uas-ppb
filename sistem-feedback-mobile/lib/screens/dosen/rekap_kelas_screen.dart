import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/rekap_model.dart';
import '../../providers/rekap_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';

class RekapKelasScreen extends ConsumerWidget {
  final int kelasId;

  const RekapKelasScreen({super.key, required this.kelasId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rekapAsync = ref.watch(rekapKelasProvider((kelasId: kelasId, periodeId: null)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Feedback'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(rekapKelasProvider),
          ),
        ],
      ),
      body: rekapAsync.when(
        loading: () => const LoadingWidget(message: 'Memuat rekap...'),
        error: (e, __) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(rekapKelasProvider),
        ),
        data: (rekap) => _RekapBody(rekap: rekap),
      ),
    );
  }
}

class _RekapBody extends StatelessWidget {
  final RekapModel rekap;

  const _RekapBody({required this.rekap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Summary Card ─────────────────────────────────────────────────────
        Card(
          color: colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.people_rounded, size: 28),
                const SizedBox(width: 12),
                Column(
                  children: [
                    Text(
                      '${rekap.totalResponden}',
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text('Total Responden', style: textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // ── Rekap Skala (Bar Chart) ───────────────────────────────────────────
        if (rekap.rekapSkala.isNotEmpty) ...[
          Text('⭐ Penilaian Skala 1-5',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...rekap.rekapSkala.map((r) => _SkalaBarCard(rekap: r)),
          const SizedBox(height: 20),
        ],

        // ── Rekap Pilihan Ganda (Pie Chart) ──────────────────────────────────
        if (rekap.rekapPilihanGanda.isNotEmpty) ...[
          Text('🔘 Pilihan Ganda',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...rekap.rekapPilihanGanda.map((r) => _PieChartCard(rekap: r)),
          const SizedBox(height: 20),
        ],

        // ── Rekap Esai ────────────────────────────────────────────────────────
        if (rekap.rekapEsai.isNotEmpty) ...[
          Text('📝 Jawaban Esai',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...rekap.rekapEsai.map((r) => _EsaiCard(rekap: r)),
        ],

        if (rekap.rekapSkala.isEmpty && rekap.rekapPilihanGanda.isEmpty && rekap.rekapEsai.isEmpty)
          const EmptyStateWidget(
            icon:     Icons.bar_chart_rounded,
            title:    'Belum Ada Data',
            subtitle: 'Belum ada mahasiswa yang mengirimkan feedback untuk kelas ini.',
          ),
      ],
    );
  }
}

// ─── Skala Bar Card ───────────────────────────────────────────────────────────

class _SkalaBarCard extends StatelessWidget {
  final RekapSkalaModel rekap;

  const _SkalaBarCard({required this.rekap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;
    final pct         = rekap.rataRata / 5.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rekap.pertanyaan, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: pct.clamp(0.0, 1.0),
                      minHeight: 14,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(
                        rekap.rataRata >= 4 ? Colors.green : rekap.rataRata >= 3 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${rekap.rataRata.toStringAsFixed(1)} / 5',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${rekap.jumlah} responden', style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

// ─── Pie Chart Card ───────────────────────────────────────────────────────────

class _PieChartCard extends StatelessWidget {
  final RekapPilihanGandaModel rekap;

  const _PieChartCard({required this.rekap});

  static const _colors = [
    Color(0xFF4F46E5), Color(0xFF06B6D4), Color(0xFF10B981),
    Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total     = rekap.totalJawaban;
    final entries   = rekap.distribusi.entries.toList();

    final sections = entries.asMap().entries.map((entry) {
      final i     = entry.key;
      final e     = entry.value;
      final pct   = total > 0 ? (e.value / total * 100) : 0.0;
      return PieChartSectionData(
        value:     e.value.toDouble(),
        title:     '${pct.toStringAsFixed(0)}%',
        color:     _colors[i % _colors.length],
        radius:    60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rekap.pertanyaan, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            const SizedBox(height: 14),
            if (sections.isEmpty)
              const Text('Belum ada jawaban')
            else
              SizedBox(
                height: 160,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PieChart(PieChartData(
                        sections:    sections,
                        sectionsSpace: 2,
                        centerSpaceRadius: 30,
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: entries.asMap().entries.map((entry) {
                          final i = entry.key;
                          final e = entry.value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Container(
                                  width: 12, height: 12,
                                  decoration: BoxDecoration(
                                    color:        _colors[i % _colors.length],
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${e.key} (${e.value})',
                                    style: textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Esai Card ────────────────────────────────────────────────────────────────

class _EsaiCard extends StatelessWidget {
  final RekapEsaiModel rekap;

  const _EsaiCard({required this.rekap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme   = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(rekap.pertanyaan,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        subtitle: Text('${rekap.jawabanList.length} jawaban', style: textTheme.bodySmall),
        children: rekap.jawabanList.asMap().entries.map((e) => ListTile(
          dense: true,
          leading: CircleAvatar(
            radius: 12,
            backgroundColor: colorScheme.primaryContainer,
            child: Text('${e.key + 1}', style: TextStyle(fontSize: 10, color: colorScheme.primary)),
          ),
          title: Text(e.value, style: textTheme.bodySmall),
        )).toList(),
      ),
    );
  }
}

