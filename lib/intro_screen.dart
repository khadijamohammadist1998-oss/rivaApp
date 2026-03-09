import 'package:flutter/material.dart';
import '/app_colors.dart';
import '/patient_form_page.dart';
import 'package:f_new/user/login_screen.dart';
import 'package:f_new/user/register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white ,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //  Image
              ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepNavy.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/intro.jpeg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),


              const SizedBox(height: 32),

              //  Text
              const Text(
                'RIVA AI is an advanced medical companion that transforms your smartphone into a powerful disease detection tool.\n\n'
                'By blending cutting-edge Artificial Intelligence with medical expertise, we provide instant, non-invasive insights into your lung health.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.deepNavy,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              // Get Started Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child:SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                            final prefs = await SharedPreferences.getInstance();
                            final token = prefs.getString("token");

                            if (token != null) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PatientFormPage(),
                                ),
                              );
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginScreen(),
                                ),
                              );
                            }
                          },
                            child: Ink(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    AppColors.deepNavy,
                                    AppColors.emeraldGreen,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.deepNavy.withOpacity(0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

              ),
            ],
          ),
        ),
      ),
    );
  }
}
