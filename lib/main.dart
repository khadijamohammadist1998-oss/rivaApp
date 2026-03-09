import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'welcome_screen.dart';

void main() {
  runApp(const RivaAIApp());
}

class RivaAIApp extends StatelessWidget {
  const RivaAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RIVA AI',

      theme: ThemeData(
        useMaterial3: true,

        // 🎨 Color Scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.deepNavy,
          primary: AppColors.deepNavy,
          secondary: AppColors.tealCerulean,
        ),

        // ✏️ TextField styling
        inputDecorationTheme: InputDecorationTheme(
          floatingLabelStyle:
              const TextStyle(color: AppColors.deepNavy),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.deepNavy,
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade400,
            ),
          ),
        ),

        // 🔘 Radio Buttons
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? AppColors.deepNavy
                : Colors.grey,
          ),
        ),

        // ☑️ Checkboxes
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? AppColors.deepNavy
                : AppColors.gray2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        // 🔄 Switch
        switchTheme: SwitchThemeData(
          thumbColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? AppColors.deepNavy
                : AppColors.gray2,
          ),
          trackColor: MaterialStateProperty.resolveWith(
            (states) => states.contains(MaterialState.selected)
                ? AppColors.mintGreen
                : Colors.grey.shade300,
          ),
        ),

        // SnackBar 
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.deepNavy,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),

      home: const WelcomeScreen(),
    );
  }
}
