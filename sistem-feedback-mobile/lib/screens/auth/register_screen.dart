import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/loading_widget.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey1      = GlobalKey<FormState>(); // Step 1
  final _formKey2      = GlobalKey<FormState>(); // Step 2
  final _nameCtrl      = TextEditingController();
  final _nimNidnCtrl   = TextEditingController();
  final _jurusanCtrl   = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passCtrl      = TextEditingController();
  final _confirmCtrl   = TextEditingController();

  String _selectedRole = 'mahasiswa';
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  int _currentStep = 0; // 0 = step 1, 1 = step 2

  @override
  void dispose() {
    _nameCtrl.dispose(); _nimNidnCtrl.dispose(); _jurusanCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_formKey1.currentState!.validate()) {
        setState(() => _currentStep = 1);
      }
    }
  }

  void _prevStep() {
    if (_currentStep == 1) {
      setState(() => _currentStep = 0);
    }
  }

  Future<void> _submit() async {
    if (!_formKey2.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).register({
      'name':                  _nameCtrl.text.trim(),
      'email':                 _emailCtrl.text.trim(),
      'password':              _passCtrl.text,
      'password_confirmation': _confirmCtrl.text,
      'nim_nidn':              _nimNidnCtrl.text.trim(),
      'role':                  _selectedRole,
      'jurusan':               _jurusanCtrl.text.trim(),
    });

    if (!success && mounted) {
      final err = ref.read(authProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Registrasi gagal. Coba lagi.'),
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
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: authState.isLoading,
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar Custom ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
                      onPressed: _currentStep == 1 ? _prevStep : () => context.pop(),
                    ),
                    const Spacer(),
                    Text(
                      'Langkah ${_currentStep + 1} dari 2',
                      style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecond),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),

              // ── Progress Bar ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: AppRadius.pill,
                  child: LinearProgressIndicator(
                    value: (_currentStep + 1) / 2,
                    backgroundColor: AppColors.inputFill,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0.1, 0),
                        end: Offset.zero,
                      ).animate(animation);
                      return SlideTransition(position: slide, child: FadeTransition(opacity: animation, child: child));
                    },
                    child: _currentStep == 0
                        ? _buildStep1(key: const ValueKey('step1'))
                        : _buildStep2(key: const ValueKey('step2'), authState: authState),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            gradient: AppGradients.softPurple,
            borderRadius: AppRadius.medium,
          ),
          child: const Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 28),
        ),
        const SizedBox(height: 16),
        Text('Data Diri', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Lengkapi informasi dirimu terlebih dahulu.',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecond),
        ),
        const SizedBox(height: 24),

        Form(
          key: _formKey1,
          child: Column(
            children: [
              // Role selector
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  borderRadius: AppRadius.card,
                  boxShadow: AppShadows.card,
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daftar sebagai:', style: AppTextStyles.labelLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _RoleButton(
                          label: 'Mahasiswa',
                          icon: Icons.person_rounded,
                          isSelected: _selectedRole == 'mahasiswa',
                          onTap: () => setState(() => _selectedRole = 'mahasiswa'),
                        ),
                        const SizedBox(width: 12),
                        _RoleButton(
                          label: 'Dosen',
                          icon: Icons.school_rounded,
                          isSelected: _selectedRole == 'dosen',
                          onTap: () => setState(() => _selectedRole = 'dosen'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nama Lengkap
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 14),

              // NIM / NIDN
              TextFormField(
                controller: _nimNidnCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _selectedRole == 'mahasiswa' ? 'NIM' : 'NIDN',
                  prefixIcon: const Icon(Icons.numbers_rounded),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'NIM/NIDN wajib diisi' : null,
              ),
              const SizedBox(height: 14),

              // Jurusan
              TextFormField(
                controller: _jurusanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jurusan / Program Studi',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
              ),
              const SizedBox(height: 28),

              GradientButton(
                label: 'Lanjutkan',
                onPressed: _nextStep,
                icon: Icons.arrow_forward_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2({Key? key, required AuthState authState}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            gradient: AppGradients.softPurple,
            borderRadius: AppRadius.medium,
          ),
          child: const Icon(Icons.lock_outline_rounded, color: AppColors.primary, size: 28),
        ),
        const SizedBox(height: 16),
        Text('Buat Akun', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Masukkan email dan buat kata sandi yang kuat.',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecond),
        ),
        const SizedBox(height: 24),

        Form(
          key: _formKey2,
          child: Column(
            children: [
              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                enabled: !authState.isLoading,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email wajib diisi';
                  if (!v.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password
              TextFormField(
                controller:  _passCtrl,
                obscureText: _obscurePass,
                enabled: !authState.isLoading,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textSecond,
                    ),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                  if (v.length < 6) return 'Minimal 6 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Konfirmasi password
              TextFormField(
                controller:  _confirmCtrl,
                obscureText: _obscureConfirm,
                enabled: !authState.isLoading,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Kata Sandi',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textSecond,
                    ),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (v) => v != _passCtrl.text ? 'Kata sandi tidak cocok' : null,
              ),
              const SizedBox(height: 28),

              GradientButton(
                label: 'Daftar Sekarang',
                onPressed: authState.isLoading ? null : _submit,
                isLoading: authState.isLoading,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sudah punya akun? ',
              style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecond),
            ),
            GestureDetector(
              onTap: () => context.pop(),
              child: Text(
                'Masuk di sini',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected ? AppGradients.primary : null,
            color: isSelected ? null : AppColors.inputFill,
            borderRadius: AppRadius.button,
            border: isSelected
                ? null
                : Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : AppColors.textSecond, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecond,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

