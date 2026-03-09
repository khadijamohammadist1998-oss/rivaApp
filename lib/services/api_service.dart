import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/patient_form_model.dart';

class ApiService {
  static const String baseUrl = "http://10.176.244.30:8000"; 
  // real mobil "http://192.168.1.4:8000"; 
  // android emulator "http://10.0.2.2:8000"; 
  // web: http://127.0.0.1:8000

  static Future<Map<String, dynamic>> analyzePatient( PatientFormModel patient) async {
   
    debugPrint("============== analyzePatient ===================");
    final response = await http.post(
      Uri.parse("$baseUrl/analyze"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(patient.toJson()),
    ); 
      if (response.statusCode == 200) {
       debugPrint("***response.statusCode == 200*****");
       return jsonDecode(response.body);

      } 
      else {
        debugPrint("***response.statusCode !!!= 200*****");
        throw Exception("Failed to analyze patient");
      }
    }

    /// with audio
    
  static Future<Map<String, dynamic>> analyzePatient2(
              PatientFormModel patient,
              String? coughAudioPath,
              String? breathAudioPath,
                  ) async {

        debugPrint("===== Sending multipart request =====");

        final uri = Uri.parse("$baseUrl/analyze");
        final request = http.MultipartRequest("POST", uri);

        // 1️⃣ patient_data as JSON string
        request.fields["patient_data"] = jsonEncode(patient.toJson());

        // 2️⃣ cough audio
        if (coughAudioPath != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              "cough_audio",
              coughAudioPath,
            ),
          );
        }

        // 3️⃣ breath audio
        if (breathAudioPath != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              "breath_audio",
              breathAudioPath,
            ),
          );
        }

        final response = await request.send();
        final responseBody = await response.stream.bytesToString();

        if (response.statusCode == 200) {
          debugPrint("✅ Success");
          return jsonDecode(responseBody);
        } else {
          debugPrint("❌ Error: ${response.statusCode}");
          throw Exception("Failed to analyze patient");
        }
      }
 
       
  }

/*
 final response = await http.post(
        Uri.parse("http://YOUR_IP:8000/analyze"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(patientForm.toJson()),
      ); 
  */