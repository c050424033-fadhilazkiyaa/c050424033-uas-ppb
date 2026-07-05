import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/mahasiswa/main_shell_screen.dart';
import 'screens/mahasiswa/mahasiswa_home_screen.dart';
import 'screens/mahasiswa/feedback_list_screen.dart';
import 'screens/mahasiswa/form_feedback_screen.dart';
import 'screens/mahasiswa/riwayat_feedback_screen.dart';
import 'screens/mahasiswa/profil_screen.dart';
import 'screens/dosen/dosen_home_screen.dart';
import 'screens/dosen/rekap_kelas_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

void main() {
  runApp(
    const ProviderScope(child: FeedbackApp()),
  );
}

class FeedbackApp extends ConsumerStatefulWidget {
  const FeedbackApp({super.key});

  @override
  ConsumerState<FeedbackApp> createState() => _FeedbackAppState();
}

class _FeedbackAppState extends ConsumerState<FeedbackApp> {
  late final GoRouter _router;
  // ValueNotifier digunakan sebagai refreshListenable agar GoRouter
  // selalu re-evaluasi redirect setiap kali auth state berubah.
  final _routerRefresh = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();

    // Buat GoRouter SEKALI — bukan di build()
    _router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _routerRefresh,
      redirect: (context, state) {
        final authState = ref.read(authProvider);

        final isAuthenticated = authState.status == AuthStatus.authenticated;
        final isSplash   = state.matchedLocation == AppRoutes.splash;
        final isAuthRoute = state.matchedLocation == AppRoutes.login ||
                            state.matchedLocation == AppRoutes.register;

        // Biarkan splash tetap muncul — ia yang navigasi sendiri
        if (isSplash) return null;

        // Masih memuat auth state
        if (authState.status == AuthStatus.unknown) return null;

        // Belum login → paksa ke login
        if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;

        // Sudah login → arahkan ke halaman yang sesuai
        if (isAuthenticated && isAuthRoute) {
          final user = authState.user;
          if (user == null) return AppRoutes.login;
          if (user.isAdmin)  return AppRoutes.adminDashboard;
          if (user.isDosen)  return AppRoutes.dosenHome;
          return AppRoutes.mahasiswaHome;
        }

        return null;
      },
      routes: [
        // ── Splash ──────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (_, __) => _buildPage(const SplashScreen()),
        ),

        // ── Auth ────────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (_, __) => _buildPage(const LoginScreen()),
        ),
        GoRoute(
          path: AppRoutes.register,
          pageBuilder: (_, __) => _buildSlide(const RegisterScreen()),
        ),

        // ── Mahasiswa (StatefulShellRoute — Bottom Nav) ─────────────────
        StatefulShellRoute.indexedStack(
          builder: (_, __, shell) => MainShellScreen(navigationShell: shell),
          branches: [
            // Tab 0: Beranda
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.mahasiswaHome,
                  pageBuilder: (_, __) => _buildPage(const MahasiswaHomeScreen()),
                ),
              ],
            ),
            // Tab 1: Feedback
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.mahasiswaFeedback,
                  pageBuilder: (_, __) => _buildPage(const FeedbackListScreen()),
                ),
              ],
            ),
            // Tab 2: Riwayat
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.riwayatFeedback,
                  pageBuilder: (_, __) => _buildPage(const RiwayatFeedbackScreen()),
                ),
              ],
            ),
            // Tab 3: Profil
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.mahasiswaProfil,
                  pageBuilder: (_, __) => _buildPage(const ProfilScreen()),
                ),
              ],
            ),
          ],
        ),

        // Form feedback (di luar shell agar full screen tanpa bottom nav)
        GoRoute(
          path: AppRoutes.formFeedback,
          pageBuilder: (_, state) => _buildSlide(
            FormFeedbackScreen(kelasId: int.parse(state.pathParameters['kelasId']!)),
          ),
        ),

        // ── Dosen ────────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.dosenHome,
          pageBuilder: (_, __) => _buildPage(const DosenHomeScreen()),
        ),
        GoRoute(
          path: AppRoutes.rekapKelas,
          pageBuilder: (_, state) => _buildSlide(
            RekapKelasScreen(kelasId: int.parse(state.pathParameters['kelasId']!)),
          ),
        ),

        // ── Admin ─────────────────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.adminDashboard,
          pageBuilder: (_, __) => _buildPage(const AdminDashboardScreen()),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _routerRefresh.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pantau perubahan auth state dan notify GoRouter untuk re-evaluasi redirect
    ref.listen<AuthState>(authProvider, (_, __) {
      _routerRefresh.value++;
    });

    return MaterialApp.router(
      title: 'FeedbackKu — Sistem Feedback Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: _router,
    );
  }
}

/// Fade transition sederhana (untuk tab switch)
CustomTransitionPage<void> _buildPage(Widget child) {
  return CustomTransitionPage<void>(
    child: child,
    transitionsBuilder: (_, animation, __, page) {
      return FadeTransition(opacity: animation, child: page);
    },
    transitionDuration: const Duration(milliseconds: 200),
  );
}

/// Slide dari kanan (untuk push navigasi)
CustomTransitionPage<void> _buildSlide(Widget child) {
  return CustomTransitionPage<void>(
    child: child,
    transitionsBuilder: (_, animation, __, page) {
      final slide = Tween<Offset>(
        begin: const Offset(1.0, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut));
      return SlideTransition(position: slide, child: page);
    },
    transitionDuration: const Duration(milliseconds: 250),
  );
}
