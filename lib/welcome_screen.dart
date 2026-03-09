import 'package:flutter/material.dart';
import '/app_colors.dart';
import 'package:f_new/intro_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 175, 243, 155),
              Color(0xFFFFFFFF),
              Color(0xFFF9FCFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App name
              /*  const Text(
                  'RIVA AI',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: AppColors.emeraldGreen,
                    letterSpacing: 1.5,
                  ),
                ),  */

                //const SizedBox(height: 24),
                
                // Logo
               Image.asset(
                  'assets/images/logo4.png',
                  height: 200,
                ), 
                const SizedBox(height: 32),

                // Subtitle
                const Text(
                  'Welcome to RIVA AI,\nYour Respiratory Health Assistant',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.deepNavy,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 48),

                // Language buttons
                _languageButton(
                  context,
                  text: 'العربية',
                  onTap: () => _goNext(context, 'ar'),
                ),

                const SizedBox(height: 16),

                _languageButton(
                  context,
                  text: 'English',
                  onTap: () => _goNext(context, 'en'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  static Widget 
  _languageButton(
    BuildContext context, {
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.tealCerulean,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 6,
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  static void _goNext(BuildContext context, String lang) {
    // هنا نمرر اللغة للواجهة التالية لاحقًا
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const IntroScreen(),
      ),
    );
  }
}
