import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/storage_provider.dart';

// ═══════════════════════════════════════════════════════════════════
// CHECK LOGIN STATUS
// ═══════════════════════════════════════════════════════════════════
Future<void> checkLoginStatus() async {
  final storage = StorageProvider();

  final String? token = await storage.getToken();
  final String? role = await storage.getRole();

  await Future.delayed(Duration.zero);

  if (token != null) {
    if (role == 'admin') {
      Get.offAllNamed(AppRoutes.adminDashboard);
    } else {
      Get.offAllNamed(AppRoutes.wargaDashboard);
    }
  } else {
    Get.offAllNamed(AppRoutes.login);
  }
}

// ═══════════════════════════════════════════════════════════════════
// MAIN
// ═══════════════════════════════════════════════════════════════════
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── ENV ──
  await dotenv.load(fileName: '.env');

  // ── SUPABASE ──
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // ── STORAGE ──
  await StorageProvider().init();

  // ── NOTIFICATION ──
  await NotificationService().init();

  // ── LOCK ORIENTATION ──
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // ── STATUS BAR ──
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const RTDigitalApp());
}

// ═══════════════════════════════════════════════════════════════════
// ROOT APP
// ═══════════════════════════════════════════════════════════════════
class RTDigitalApp extends StatelessWidget {
  const RTDigitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pos Kamling',
      debugShowCheckedModeBanner: false,

      // ── THEME ──
      theme: AppTheme.lightTheme,

      // ── ROUTES ──
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,

      // ── TRANSITION ──
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),

      // ── APP BEHAVIOR ──
      smartManagement: SmartManagement.keepFactory,
      scrollBehavior: const _AppScrollBehavior(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SCROLL BEHAVIOR
// ═══════════════════════════════════════════════════════════════════
class _AppScrollBehavior extends ScrollBehavior {
  const _AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}