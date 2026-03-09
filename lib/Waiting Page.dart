import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';
import 'models/patient_form_model.dart';
import 'dart:async';

class WaitingForAnalysisPage extends StatelessWidget {
  const WaitingForAnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              "Analyzing your data...\nPlease wait",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
