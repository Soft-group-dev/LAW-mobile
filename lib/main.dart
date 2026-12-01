import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'design.dart';
import 'legal_data.dart';
import 'mobile_design.dart';
import 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    Platform.isAndroid || Platform.isIOS
        ? lightSystemBars.copyWith(systemNavigationBarColor: mobileCanvas)
        : darkSystemBars,
  );
  final LocalData data;
  var storageError = false;
  try {
    data = await LocalData.load();
  } catch (_) {
    storageError = true;
    runApp(MainApp(data: LocalData(null), storageError: storageError));
    return;
  }
  runApp(MainApp(data: data));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.data, this.storageError = false});

  final LocalData data;
  final bool storageError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LEGAL AI',
      debugShowCheckedModeBanner: false,
      locale: const Locale('uz'),
      supportedLocales: const [Locale('uz')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          surface: light,
          onSurface: ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: darkSystemBars,
          titleTextStyle: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 49),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFCBD8F3)),
          ),
        ),
      ),
      home: Platform.isAndroid || Platform.isIOS
          ? MobileDesign(
              data: data,
              storageError: storageError,
              fallback: StartScreen(data: data, storageError: storageError),
            )
          : StartScreen(data: data, storageError: storageError),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({
    super.key,
    required this.data,
    required this.storageError,
  });

  final LocalData data;
  final bool storageError;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    if (widget.storageError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showMessage(
            context,
            'Mahalliy xotira ochilmadi. Joriy o‘zgarishlar shu seansda qoladi.',
          );
        }
      });
    }
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    try {
      await widget.data.finishOnboarding();
    } on Exception {
      if (mounted) {
        showMessage(
          context,
          'Boshlash holatini saqlab bo‘lmadi. Qayta urinib ko‘ring.',
        );
      }
    } finally {
      _starting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.data,
      builder: (context, _) => widget.data.onboarded
          ? MainShell(data: widget.data)
          : OnboardingScreen(onFinish: _start),
    );
  }
}
