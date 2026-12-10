import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/avis_cubit.dart';
import 'package:mool_e_task/core/cubits/categories_cubit.dart';
import 'package:mool_e_task/core/cubits/chat_cubit.dart';
import 'package:mool_e_task/core/cubits/demandes_service_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:mool_e_task/core/cubits/notifications_cubit.dart';
import 'package:mool_e_task/core/cubits/placements_cubit.dart';
import 'package:mool_e_task/core/cubits/services_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/auth/presentation/screens/checkStatus.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

final ValueNotifier<Locale> appLocale = ValueNotifier(const Locale('fr'));

Future<void> setLanguage(String code) async {
  appLocale.value = Locale(code);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('lang', code);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeFirebase();
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('lang');
  if (saved != null) appLocale.value = Locale(saved);
  runApp(const entryapp());
}

Future<void> _initializeFirebase() async {
  try {
    if (kIsWeb) {
      const apiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
      const appId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
      const messagingSenderId = String.fromEnvironment(
        'FIREBASE_WEB_MESSAGING_SENDER_ID',
      );
      const projectId = String.fromEnvironment('FIREBASE_WEB_PROJECT_ID');
      if (apiKey.isEmpty ||
          appId.isEmpty ||
          messagingSenderId.isEmpty ||
          projectId.isEmpty) {
        debugPrint(
          'Firebase Web is not configured. Set the FIREBASE_WEB_* '
          'dart-defines to enable web push notifications.',
        );
        return;
      }

      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: messagingSenderId,
          projectId: projectId,
          authDomain: String.fromEnvironment('FIREBASE_WEB_AUTH_DOMAIN'),
          storageBucket: String.fromEnvironment('FIREBASE_WEB_STORAGE_BUCKET'),
          measurementId: String.fromEnvironment('FIREBASE_WEB_MEASUREMENT_ID'),
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      await Firebase.initializeApp();
    }
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
  }
}

class entryapp extends StatelessWidget {
  const entryapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ServicesCubit()),
        BlocProvider(create: (_) => ChatCubit()),
        BlocProvider(create: (_) => AvisCubit()),
        BlocProvider(create: (_) => DemandesServiceCubit()),
        BlocProvider(create: (_) => CategoriesCubit()),
        BlocProvider(create: (_) => LocationCubit()),
        BlocProvider(create: (_) => NotificationsCubit()),
        BlocProvider(create: (_) => PlacementsCubit()),
      ],
      child: ValueListenableBuilder<Locale>(
        valueListenable: appLocale,
        builder: (_, locale, __) => MaterialApp(
          title: 'MouleTask',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            fontFamily: styling.fontFamily,
            scaffoldBackgroundColor: styling.cardSurface,
            useMaterial3: true,
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
