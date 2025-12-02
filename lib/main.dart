import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'shared/theme/app_theme.dart';
import 'shared/routing/app_router.dart';
import 'data/services/notification_service.dart';
import 'data/local/hive_registrar.dart';
import 'presentation/viewmodels/notification_viewmodel.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('🔔 Background message: ${message.notification?.title}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notification service
  await notificationService.initialize();

  // Initialize Hive for local storage
  await Hive.initFlutter();
  HiveRegistrar.registerAdapters();

  runApp(
    const ProviderScope(
      child: CoffeeRestaurantApp(),
    ),
  );
}

/// Main application widget
class CoffeeRestaurantApp extends ConsumerWidget {
  const CoffeeRestaurantApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    // Khởi tạo notification khi user đăng nhập
    final user = ref.watch(currentUserProvider);
    if (user != null) {
      // Trigger notification initialization khi có user
      ref.watch(notificationViewModelProvider);
    }

    return MaterialApp.router(
      title: 'Coffee & Restaurant',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
