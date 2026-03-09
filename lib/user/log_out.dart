import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:f_new/user/login_screen.dart';
import 'package:f_new/user/register_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';
Future<void> logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove("token");
  await prefs.remove("email");

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => LoginScreen()),
  );
}