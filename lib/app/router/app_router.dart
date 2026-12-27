import 'package:familyshield/features/auth/presentation/language_welcome_screen.dart';
import 'package:familyshield/features/emergency/presentation/emergency_screen.dart';
import 'package:familyshield/features/family/presentation/family_screen.dart';
import 'package:familyshield/features/history/presentation/history_screen.dart';
import 'package:familyshield/features/home/presentation/home_screen.dart';
import 'package:familyshield/features/scan_image/presentation/screenshot_scan_screen.dart';
import 'package:familyshield/features/scan_message/presentation/check_message_screen.dart';
import 'package:familyshield/features/scan_message/presentation/scan_result_screen.dart';
import 'package:familyshield/features/scan_url/presentation/check_url_screen.dart';
import 'package:go_router/go_router.dart';

/// Declarative app routes.
final GoRouter appRouter = GoRouter(
  initialLocation: '/welcome',
  routes: [
    GoRoute(path: '/welcome', builder: (_, _) => const LanguageWelcomeScreen()),
    GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
    GoRoute(
      path: '/scan/message',
      builder: (_, state) {
        final shared = state.extra;
        return CheckMessageScreen(
          initialText: shared is String ? shared : null,
        );
      },
    ),
    GoRoute(
      path: '/scan/screenshot',
      builder: (_, _) => const ScreenshotScanScreen(),
    ),
    GoRoute(path: '/scan/url', builder: (_, _) => const CheckUrlScreen()),
    GoRoute(path: '/result', builder: (_, _) => const ScanResultScreen()),
    GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
    GoRoute(path: '/family', builder: (_, _) => const FamilyScreen()),
    GoRoute(path: '/emergency', builder: (_, _) => const EmergencyScreen()),
  ],
);
