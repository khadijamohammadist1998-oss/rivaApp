import 'package:flutter/material.dart';

class PatientFormModel {
  
  String user_id;

  // Step 1
  String country;
  String age;
  String gender;
  String maritalStatus;
  bool isPregnant;

  // Step 2
  List<String> smokingExposure;
  String? exSmokerDuration;

  // Step 3
  List<String> mainSymptoms;
  String symptomsDuration;

  // Step 4
  Map<String, bool> coughDetails;
  String sputumColor;

  // Step 5
  List<String> pastMedicalHistory;
  String? surgeryDetails;

  // Step 6
  List<String> familyHistory;

  // Step 7 (Audio)
  String? coughAudioPath;
  String? breathAudioPath;
  String? additionalNotes;

  PatientFormModel({
    this.user_id = '',
    this.country = '',
    this.age = '',
    this.gender = '',
    this.maritalStatus = '',
    this.isPregnant = false,

    List<String>? smokingExposure,
    this.exSmokerDuration,

    List<String>? mainSymptoms,
    this.symptomsDuration = '',

    Map<String, bool>? coughDetails,
    this.sputumColor = '',

    List<String>? pastMedicalHistory,
    this.surgeryDetails,

    List<String>? familyHistory,

    this.coughAudioPath,
    this.breathAudioPath,
    this.additionalNotes = '',
  })  : smokingExposure = smokingExposure ?? [],
        mainSymptoms = mainSymptoms ?? [],
        pastMedicalHistory = pastMedicalHistory ?? [],
        familyHistory = familyHistory ?? [],
        coughDetails = coughDetails ??
            {
              // Type
              "dry_cough": false,
              "productive_cough": false,

              // Timing
              "worse_at_night": false,
              "worse_in_morning": false,
              "continuous_all_day": false,

              // Associated with
              "hemoptysis": false,
              "choking_episodes": false,
              "post_nasal_drip": false,
            };

    Map<String, dynamic> toJson() {
        return {
        
          "user_id" : user_id,
          // Step 1
          "country": country,
          "age": age,
          "gender": gender,
          "marital_status": maritalStatus,
          "is_pregnant": isPregnant,

          // Step 2
          "smoking_exposure": smokingExposure,
          "ex_smoker_duration": exSmokerDuration,

          // Step 3
          "main_symptoms": mainSymptoms,
          "symptoms_duration": symptomsDuration,

          // Step 4
          "cough_details": coughDetails,
          "sputum_color": sputumColor,

          // Step 5
          "past_medical_history": pastMedicalHistory,
          "surgery_details": surgeryDetails,

          // Step 6
          "family_history": familyHistory,

          // Step 7
          "cough_audio_path": coughAudioPath,
          "breath_audio_path": breathAudioPath,

          // Additional notes
          "additional_notes": additionalNotes,
        };
      }

}
