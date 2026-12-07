import 'package:flutter/material.dart';
import 'Presentation/splash.dart';
import 'app_theme.dart';
void main() {
  runApp(const GalisApp());
}

class GalisApp extends StatefulWidget {
  const GalisApp({super.key});

  @override
  State<GalisApp> createState() => _GalisAppState();

  static _GalisAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_GalisAppState>();
}

class _GalisAppState extends State<GalisApp> {
  bool _isArabic = true;

  void toggleLanguage() {
    setState(() {
      _isArabic = !_isArabic;
    });
  }

  bool get isArabic => _isArabic;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galis - جليس',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme.copyWith(
        textTheme: AppTheme.lightTheme.textTheme.apply(fontFamily: 'Cairo'),
        primaryTextTheme: AppTheme.lightTheme.primaryTextTheme.apply(fontFamily: 'Cairo'),
      ),

      builder: (context, child) {
        return Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: const SplashScreen(),
    );
  }
}