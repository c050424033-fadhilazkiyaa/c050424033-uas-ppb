import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/pertanyaan_model.dart';
import '../../providers/feedback_provider.dart';
import '../../providers/kelas_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

class FormFeedbackScreen extends ConsumerStatefulWidget {
  final int kelasId;

  const FormFeedbackScreen({super.key, required this.kelasId});

  @override
  ConsumerState<FormFeedbackScreen> createState() => _FormFeedbackScreenState();
}

class _FormFeedbackScreenState extends ConsumerState<FormFeedbackScreen>
    with SingleTickerProviderStateMixin {
  final Map<int, String> _jawaban = {};
  bool _isAnonim  = false;
  int  _currentStep = 0; // 0=Penilaian, 1=Komentar, 2=Konfirmasi
  final _komentarCtrl = TextEditingController();

  // Untuk success animation
  bool _showSuccess = false;
  late AnimationController _successCtrl;
  late Animation<double> _successScale;
  late Animation<double> _successFade;

  @override
  void initState() {
    super.initState();
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _successScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut),
    );
    _successFade = CurvedAnimation(parent: _successCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _komentarCtrl.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(List<PertanyaanModel> pertanyaanList, int periodeId) async {
    // Validasi step 1: semua skala & pilihan ganda harus dijawab
    final wajib = pertanyaanList.where((p) => !p.isEsai);
    final belumDijawab = wajib.where((p) => !_jawaban.containsKey(p.id)).toList();
    if (belumDijawab.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Masih ada ${belumDijawab.length} penilaian yang belum diisi.'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    // Masukkan komentar jika ada
    if (_komentarCtrl.text.trim().isNotEmpty) {
      final esai = pertanyaanList.where((p) => p.isEsai).toList();
      if (esai.isNotEmpty) _jawaban[esai.first.id] = _komentarCtrl.text.trim();
    }

    await ref.read(feedbackProvider.notifier).submit(
      kelasId:   widget.kelasId,
      periodeId: periodeId,
      isAnonim:  _isAnonim,
      jawaban: _jawaban.entries
          .map((e) => {'pertanyaan_id': e.key, 'jawaban': e.value})
          .toList(),
    );

    final state = ref.read(feedbackProvider);
    if (state.isSuccess && mounted) {
      ref.read(feedbackProvider.notifier).reset();
      // Refresh daftar kelas agar status sudahFeedback diperbarui
      ref.read(kelasProvider.notifier).fetchKelas();
      // Show success overlay
      setState(() => _showSuccess = true);
      _successCtrl.forward();
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      context.pop();
    } else if (state.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pertanyaanAsync = ref.watch(pertanyaanProvider);
    final periodeAsync    = ref.watch(periodeAktifProvider);
    final feedbackState   = ref.watch(feedbackProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Isi Feedback'),
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: Stack(
        children: [
          pertanyaanAsync.when(
            loading: () => const LoadingWidget(message: 'Memuat pertanyaan...'),
            error: (e, __) => ErrorStateWidget(message: e.toString()),
            data: (pertanyaanList) => periodeAsync.when(
              loading: () => const LoadingWidget(),
              error: (e, __) => ErrorStateWidget(message: e.toString()),
              data: (periode) {
                if (periode == null) {
                  return const EmptyStateWidget(
                    icon:     Icons.lock_clock,
                    title:    'Periode Tidak Aktif',
                    subtitle: 'Belum ada periode feedback yang sedang berjalan.',
                  );
                }

                // Filter pertanyaan berdasarkan tipe
                final skalaList    = pertanyaanList.where((p) => p.isSkala).toList();
                final pilihanList  = pertanyaanList.where((p) => p.isPilihanGanda).toList();
                final esaiList     = pertanyaanList.where((p) => p.isEsai).toList();

                return Column(
                  children: [
                    // ── Stepper Indicator ─────────────────────────────
                    _StepperIndicator(currentStep: _currentStep),

                    // ── Periode Banner ────────────────────────────────
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: AppRadius.medium,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${periode.namaPeriode}  ·  s/d ${periode.tanggalSelesai}',
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Content Per Step ──────────────────────────────
                    Expanded(
                      child: LoadingOverlay(
                        isLoading: feedbackState.isLoading,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _currentStep == 0
                              ? _buildStep1(skalaList, pilihanList, key: const ValueKey('s1'))
                              : _currentStep == 1
                                  ? _buildStep2(esaiList, key: const ValueKey('s2'))
                                  : _buildStep3(pertanyaanList, periode.id, feedbackState, key: const ValueKey('s3')),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ── Success Overlay ──────────────────────────────────────────
          if (_showSuccess)
            Container(
              color: Colors.black54,
              child: Center(
                child: FadeTransition(
                  opacity: _successFade,
                  child: ScaleTransition(
                    scale: _successScale,
                    child: Container(
                      width: 220,
                      padding: const EdgeInsets.all(32),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: AppRadius.large,
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded, color: AppColors.success, size: 40),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Feedback\nTerkirim!',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Terima kasih atas kontribusimu\nuntuk kualitas pembelajaran.',
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecond, height: 1.5),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Step 1: Penilaian ──────────────────────────────────────────────────────

  Widget _buildStep1(List<PertanyaanModel> skalaList, List<PertanyaanModel> pilihanList, {Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (skalaList.isNotEmpty) ...[
            Text('Penilaian Bintang', style: AppTextStyles.titleMedium),
            const SizedBox(height: 4),
            Text('Berikan rating untuk setiap aspek pembelajaran.', style: AppTextStyles.bodySmall),
            const SizedBox(height: 16),
            ...skalaList.asMap().entries.map((e) => _StarRatingItem(
              nomor: e.key + 1,
              pertanyaan: e.value,
              currentValue: _jawaban[e.value.id] != null
                  ? int.tryParse(_jawaban[e.value.id]!) ?? 0
                  : 0,
              onChanged: (v) => setState(() => _jawaban[e.value.id] = '$v'),
            )),
          ],

          if (pilihanList.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Pilihan Ganda', style: AppTextStyles.titleMedium),
            const SizedBox(height: 16),
            ...pilihanList.asMap().entries.map((e) => _PilihanGandaItem(
              nomor: skalaList.length + e.key + 1,
              pertanyaan: e.value,
              current: _jawaban[e.value.id],
              onChanged: (v) => setState(() => _jawaban[e.value.id] = v),
            )),
          ],

          const SizedBox(height: 24),
          GradientButton(
            label: 'Lanjut ke Komentar',
            onPressed: () => setState(() => _currentStep = 1),
            icon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }

  // ── Step 2: Komentar ───────────────────────────────────────────────────────

  Widget _buildStep2(List<PertanyaanModel> esaiList, {Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Komentar & Saran', style: AppTextStyles.titleMedium),
          const SizedBox(height: 4),
          Text('Bagikan pendapat atau saran yang membangun.', style: AppTextStyles.bodySmall),
          const SizedBox(height: 20),

          // Textarea komentar
          _KomentarField(controller: _komentarCtrl),
          const SizedBox(height: 20),

          // Anonim toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              borderRadius: AppRadius.card,
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                const Icon(Icons.person_off_outlined, color: AppColors.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kirim sebagai Anonim', style: AppTextStyles.labelLarge),
                      const SizedBox(height: 2),
                      Text(
                        'Identitasmu tidak akan ditampilkan kepada dosen.',
                        style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecond),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isAnonim,
                  onChanged: (v) => setState(() => _isAnonim = v),
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          GradientButton(
            label: 'Lanjut ke Konfirmasi',
            onPressed: () => setState(() => _currentStep = 2),
            icon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }

  // ── Step 3: Konfirmasi ─────────────────────────────────────────────────────

  Widget _buildStep3(List<PertanyaanModel> pertanyaanList, int periodeId, FeedbackState feedbackState, {Key? key}) {
    // Rata-rata rating
    final skalaJawaban = _jawaban.entries
        .where((e) {
          final p = pertanyaanList.firstWhere((p) => p.id == e.key, orElse: () => pertanyaanList.first);
          return p.isSkala;
        })
        .map((e) => int.tryParse(e.value) ?? 0)
        .toList();
    final avgRating = skalaJawaban.isEmpty ? 0.0 : skalaJawaban.reduce((a, b) => a + b) / skalaJawaban.length;

    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan Feedback', style: AppTextStyles.titleMedium),
          const SizedBox(height: 4),
          Text('Periksa kembali sebelum mengirim.', style: AppTextStyles.bodySmall),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.card,
              borderRadius: AppRadius.card,
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rating rata-rata
                Row(
                  children: [
                    Text('Rating Rata-rata', style: AppTextStyles.labelMedium),
                    const Spacer(),
                    ...List.generate(5, (i) => Icon(
                      (i + 1) <= avgRating.round()
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: (i + 1) <= avgRating.round() ? AppColors.warning : const Color(0xFFD1D5DB),
                      size: 20,
                    )),
                    const SizedBox(width: 6),
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 14),

                // Komentar preview
                Text('Komentar', style: AppTextStyles.labelMedium),
                const SizedBox(height: 8),
                Text(
                  _komentarCtrl.text.trim().isNotEmpty
                      ? _komentarCtrl.text.trim()
                      : '(Tidak ada komentar)',
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecond, height: 1.5),
                ),

                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 14),

                // Status anonim
                Row(
                  children: [
                    Text('Mode Pengiriman', style: AppTextStyles.labelMedium),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isAnonim
                            ? AppColors.textSecond.withValues(alpha: 0.1)
                            : AppColors.success.withValues(alpha: 0.1),
                        borderRadius: AppRadius.pill,
                      ),
                      child: Text(
                        _isAnonim ? 'Anonim' : 'Publik',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _isAnonim ? AppColors.textSecond : AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          GradientButton(
            label: 'Kirim Feedback',
            onPressed: feedbackState.isLoading ? null : () => _submit(pertanyaanList, periodeId),
            isLoading: feedbackState.isLoading,
            icon: Icons.send_rounded,
          ),
        ],
      ),
    );
  }
}

// ─── Stepper Indicator ─────────────────────────────────────────────────────────

class _StepperIndicator extends StatelessWidget {
  final int currentStep;
  const _StepperIndicator({required this.currentStep});

  static const _steps = ['Penilaian', 'Komentar', 'Konfirmasi'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: List.generate(_steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Connector line
            final stepIndex = i ~/ 2;
            return Expanded(
              child: Container(
                height: 2,
                color: stepIndex < currentStep ? AppColors.primary : const Color(0xFFE5E7EB),
              ),
            );
          }
          final stepIndex = i ~/ 2;
          final isActive   = stepIndex == currentStep;
          final isDone     = stepIndex < currentStep;

          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: isActive || isDone ? AppGradients.primary : null,
                  color: isActive || isDone ? null : const Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                      : Text(
                          '${stepIndex + 1}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : AppColors.textSecond,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _steps[stepIndex],
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? AppColors.primary : AppColors.textSecond,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Star Rating Item ──────────────────────────────────────────────────────────

class _StarRatingItem extends StatelessWidget {
  final int nomor;
  final PertanyaanModel pertanyaan;
  final int currentValue;
  final ValueChanged<int> onChanged;

  const _StarRatingItem({
    required this.nomor,
    required this.pertanyaan,
    required this.currentValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.card,
        border: currentValue > 0
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$nomor. ${pertanyaan.isiPertanyaan}',
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              if (currentValue > 0)
                const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(5, (i) {
              final star = i + 1;
              final isFilled = star <= currentValue;
              return GestureDetector(
                onTap: () => onChanged(star),
                child: AnimatedScale(
                  scale: isFilled ? 1.0 : 0.85,
                  duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 150),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isFilled ? AppColors.warning : const Color(0xFFD1D5DB),
                      size: 32,
                    ),
                  ),
                ),
              );
            }),
            // Label
          ),
          if (currentValue > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _ratingLabel(currentValue),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _ratingLabel(int v) => const ['', 'Sangat Buruk', 'Buruk', 'Cukup', 'Baik', 'Sangat Baik'][v];
}

// ─── Pilihan Ganda Item ────────────────────────────────────────────────────────

class _PilihanGandaItem extends StatelessWidget {
  final int nomor;
  final PertanyaanModel pertanyaan;
  final String? current;
  final ValueChanged<String> onChanged;

  const _PilihanGandaItem({
    required this.nomor,
    required this.pertanyaan,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.card,
        border: current != null
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$nomor. ${pertanyaan.isiPertanyaan}',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ...(pertanyaan.opsiJawaban ?? []).map((opsi) {
            final isSelected = current == opsi;
            return GestureDetector(
              onTap: () => onChanged(opsi),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.inputFill,
                  borderRadius: AppRadius.medium,
                  border: isSelected
                      ? Border.all(color: AppColors.primary, width: 1.5)
                      : Border.all(color: Colors.transparent),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: isSelected ? AppColors.primary : AppColors.textSecond,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        opsi,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.primary : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Komentar Field ────────────────────────────────────────────────────────────

class _KomentarField extends StatefulWidget {
  final TextEditingController controller;
  const _KomentarField({required this.controller});

  @override
  State<_KomentarField> createState() => _KomentarFieldState();
}

class _KomentarFieldState extends State<_KomentarField> {
  static const int _maxChars = 500;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final charCount = widget.controller.text.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextFormField(
          controller: widget.controller,
          maxLines: 5,
          maxLength: _maxChars,
          buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          decoration: const InputDecoration(
            hintText: 'Tuliskan komentar atau saran kamu untuk dosen dan mata kuliah ini...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$charCount/$_maxChars',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: charCount > _maxChars * 0.9 ? AppColors.warning : AppColors.textSecond,
          ),
        ),
      ],
    );
  }
}

