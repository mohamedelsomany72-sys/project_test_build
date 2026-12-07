import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project/presentation/homescreen.dart';

import '../Login_Screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 10), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen (),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [

          // Background Image
          Image.asset(
            'assets/galis.jpeg',
            fit: BoxFit.fill,
          ),

          // Loading Indicator
          Positioned(
            bottom: 35,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [

                CircularProgressIndicator(
                  color: Colors.blue,
                ),

                SizedBox(height: 15),

                Text(
                  'جاري التحميل...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),

              ],
            ),
          ),

        ],
      ),
    );
  }
}