import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:f_new/user/login_screen.dart';
import 'package:record/record.dart';
import 'models/patient_form_model.dart';
import 'Result_page.dart';
import 'services/api_service.dart';
import 'Waiting Page.dart';
import 'dart:async';


class PatientFormPage extends StatefulWidget {
  const PatientFormPage({super.key});

  @override
  State<PatientFormPage> createState() => _PatientFormPageState();
}

class _PatientFormPageState extends State<PatientFormPage> {
  final PageController _pageController = PageController();
  int currentStep = 0;
  
  late PatientFormModel patientForm;
   
   // as getter
   bool get isExSmoker => patientForm.smokingExposure.contains("Ex-smoker");

  /// ================= DATA MODEL =================
  String country = '';
  String age = '';
  String gender = '';
  String maritalStatus = '';
  bool isPregnant = false;

  Set<String> smokingExposure = {};
  String exSmokerDuration = '';
  int exSmokerYears = 0;
  int exSmokerMonths = 0;
  String exSmokerDurationText = '';
  
final List<String> mainSymptoms = [
  "Cough",
  "Rhinorrahea",
  "Fever",
  "Asthma",
  "Chest pain / tightness",
  "Wheezing",
 /* "Cough",
  "Shortness of breath",
  "Chest pain / tightness",
  "Wheezing",
  "Fever",
  "Chills",
  "Night sweats",
  "Runny nose",
  "Sputum",
  "Dizziness",
  "Dyspnea",
  "Leg swelling",
  "Fatigue",
  "Sneezing",
  "Snoring",
  "Hemoptysis",
  "Sore throat",
  "Headache",
  "Abdominal pain",
  "Joint pain",
  "Back pain",
  "Muscle pain",
  "Rash",
  "Vomiting",
  "Loss of appetite",
  "Choking sensation",
  "Hoarseness",
  "Nasal congestion",
  "Weight loss",
  "Loss of smell or taste",
  "Nausea",
  "Diarrhea",
  "Heartburn",
  "Nasal block", */
];
final List<String> additionalSymptoms = [
  
  "Shortness of breath",
  "Chills",
  "Night sweats",
  "Runny nose",
  "Sputum",
  "Dizziness",
  "Dyspnea",
  "Leg swelling",
  "Fatigue",
  "Sneezing",
  "Snoring",
  "Hemoptysis",
  "Sore throat",
  "Headache",
  "Abdominal pain",
  "Joint pain",
  "Back pain",
  "Muscle pain",
  "Rash",
  "Vomiting",
  "Loss of appetite",
  "Choking sensation",
  "Hoarseness",
  "Nasal congestion",
  "Weight loss",
  "Loss of smell or taste",
  "Nausea",
  "Diarrhea",
  "Heartburn",
  "Nasal block",
];
  final Set<String> selectedSymptoms = {};
  String symptomsDuration = '';

  Set<String> coughDetails = {};
  String sputumColor = '';

  Set<String> pastMedicalHistory = {};
  String surgeryDetails = '';

  Set<String> familyHistory = {};
  
  final AudioRecorder _recorder = AudioRecorder(); 
  bool isRecordingCough = false;
  bool isRecordingBreath = false;

  String? coughAudioPath;
  String? breathAudioPath;
  
  Timer? recordingTimer;
  int recordingSeconds = 0;
  
  String user_id = "";
  String name = "";
  String email = "";
   /////////////// 
   
   @override
   void initState() {
      super.initState();
      loadUserData();
      patientForm = PatientFormModel();
   }


  Future<void> loadUserData() async {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        user_id = prefs.getString("user_id") ?? "";
        name = prefs.getString("name") ?? "";
        email = prefs.getString("email") ?? "";
      });
    }

  /// ================= HELPERS =================
  
 bool canGoNext() {
    /// STEP 0 – Basic info
    if (currentStep == 0) {
      return patientForm.country.trim().isNotEmpty &&
          patientForm.age.trim().isNotEmpty &&
          patientForm.gender.isNotEmpty &&
          patientForm.maritalStatus.isNotEmpty;
    }
    /// STEP 1 – Smoking
    if (currentStep == 1) {
      final bool isExSmoker =
          patientForm.smokingExposure.contains("Ex-smoker");
      if (isExSmoker &&
          (patientForm.exSmokerDuration == null ||
              patientForm.exSmokerDuration!.isEmpty)) {
        return false;
      }
      return patientForm.smokingExposure.isNotEmpty;
    }
    /// STEP 0 – final
    if (currentStep == 6) {
      return breathAudioPath != null && coughAudioPath != null;

    }

    return true;
  }

  void nextPage() {
    if (!canGoNext()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete required fields"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void submitForm() async {
      
      if (!canGoNext()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please record the sound of your cough and your breathing"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
      patientForm.user_id = user_id;
      debugPrint("===== PATIENT FORM SUBMITTED =====");

      // Step 1
      debugPrint("Country: ${patientForm.country}");
      debugPrint("Age: ${patientForm.age}");
      debugPrint("Gender: ${patientForm.gender}");
      debugPrint("Marital Status: ${patientForm.maritalStatus}");
      debugPrint("Pregnant: ${patientForm.isPregnant}");

      // Step 2
      debugPrint("Smoking Exposure: ${patientForm.smokingExposure}");
      debugPrint("Ex-smoker Duration: ${patientForm.exSmokerDuration}");

      // Step 3
      debugPrint("Main Symptoms: ${patientForm.mainSymptoms}");
      debugPrint("Symptoms Duration: ${patientForm.symptomsDuration}");

      // Step 4
      debugPrint("Cough Details: ${patientForm.coughDetails}");
      debugPrint("Sputum Color: ${patientForm.sputumColor}");

      // Step 5
      debugPrint("Past Medical History: ${patientForm.pastMedicalHistory}");
      debugPrint("Surgery Details: ${patientForm.surgeryDetails}");

      // Step 6
      debugPrint("Family History: ${patientForm.familyHistory}");

      // Step 7
      debugPrint("Cough Audio Path: ${patientForm.coughAudioPath}");
      debugPrint("Breath Audio Path: ${patientForm.breathAudioPath}");
      debugPrint("Additional note: ${patientForm.additionalNotes}");


      debugPrint("=================================");
      
      final jsonData = patientForm.toJson();
      debugPrint(jsonData.toString());

      // navigation
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const WaitingForAnalysisPage(),
        ),
      );
      try { 
              debugPrint("==============Try===================");
              //patientForm.user_id = user_id;
              //final result = await ApiService.analyzePatient(patientForm);
              final result = await ApiService.analyzePatient2(patientForm, coughAudioPath, breathAudioPath,);
              //final result = response['result'];
              debugPrint("AI RESULT: $result");
 
              // After the result arrives, we move to the results page.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ResultPage(result: result),
                ),
              );
            } catch (e) {
              debugPrint("API ERROR: $e");

              // if error, rturn 
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("An error occurred while analyzing the data. Please try again."),
                ),
              );
            }
    }

  String formatExSmokerDuration(int years, int months) {
      if (years == 0 && months == 0) return '';

      List<String> parts = [];

      if (years > 0) {
        parts.add('$years year${years > 1 ? 's' : ''}');
      }

      if (months > 0) {
        parts.add('$months month${months > 1 ? 's' : ''}');
      }

      return parts.join(' ');
   }

  void previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void showExSmokerDialog() {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Ex-smoker duration",
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final scale = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );

      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: scale,
          child: Center(
            child: _ExSmokerDialog(
              years: exSmokerYears,
              months: exSmokerMonths,
              onConfirm: (y, m) {
                setState(() {
                      exSmokerYears = y;
                      exSmokerMonths = m;
                      patientForm.exSmokerDuration = "$exSmokerYears year(s) $exSmokerMonths month(s)";
                     /* exSmokerDurationText = formatExSmokerDuration(y, m); */
                });
                Navigator.pop(context);
              },
            ),
          ),
        ),
      );
    },
  );
 }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

 Widget Smokingcheckbox(String label, List<String> targetList) {
      return CheckboxListTile(
        title: Text(label),
        value: targetList.contains(label),
        onChanged: (value) { 
          setState(() {  
            if (value == true) { targetList.add(label);} 
            else { targetList.remove(label); }});},);
  }
 
 Widget coughCheckbox(String label, String key) {
    return CheckboxListTile(
      title: Text(label),
      value: patientForm.coughDetails[key] ?? false,
      onChanged: (value) {
        setState(() {
          patientForm.coughDetails[key] = value ?? false;
        });
      },
    );
  }
 
 Widget medicalHistoryCheckbox(String label) {
    return CheckboxListTile(
      title: Text(label),
      value: patientForm.pastMedicalHistory.contains(label),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            patientForm.pastMedicalHistory.add(label);
          } else {
            patientForm.pastMedicalHistory.remove(label);

            // إذا أزال Previous surgery نمسح التفاصيل
            if (label == "Previous surgery") {
              patientForm.surgeryDetails = null;
            }
          }
        });
      },
    );
  }
 
 Widget familyHistoryCheckbox(String label) {
    return CheckboxListTile(
      title: Text(label),
      value: patientForm.familyHistory.contains(label),
      onChanged: (value) {
        setState(() {
          if (value == true) {
            patientForm.familyHistory.add(label);
          } else {
            patientForm.familyHistory.remove(label);
          }
        });
      },
    );
  }
 
 Widget subsectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1B365D), // Deep Navy
        ),
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     /* appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      iconTheme: const IconThemeData(color: Color(0xFF1B365D)),
                    ), */
                   /* appBar: PreferredSize(
                                preferredSize: Size.zero,
                                child: AppBar(
                                  elevation: 0,
                                  backgroundColor: Colors.transparent,
                                ),
                              ), */ 
      
              /// AppBar مع زر القائمة
              appBar: AppBar(
                //title: const Text("Medical Form"),
                centerTitle: true,
              ),

              /// Drawer
              drawer: Drawer(
                child: Column(
                  children: [

                    /// Header
                    UserAccountsDrawerHeader(
                      accountName:  Text(name),
                      accountEmail: Text(email), 
                      currentAccountPicture: CircleAvatar(
                        //child: Icon(Icons.person, size: 40),
                        child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : "",
                            style: TextStyle(fontSize: 24),
                          ),
                      ),
                    ),

                    const Spacer(),

                    /// Logout
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.red),
                      ),
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove("email");
                        await prefs.remove("name");
                        await prefs.remove("token");
                        await prefs.remove("user_id");

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),


      body: Column(
              children: [
                // Patient Form Card Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Card(
                    elevation: 3,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF008B9B).withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.medical_information,
                              color: Color(0xFF008B9B),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                "Patient Form",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1B365D),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Enter patient medical information",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Steps content
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        currentStep = index;
                      });
                    },
                    children: [
                      step1(),
                      step2(),
                      step3(),
                      step4(),
                      step5(),
                      step6(),
                      step7(),
                    ],
                  ),
                ),
              ],
            ),

      bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              //  Back
              if (currentStep > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1B365D), // Deep Navy
                      side: const BorderSide(color: Color(0xFF1B365D)),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: previousPage,
                    child: const Text("Back"),
                  ),
                ),

              if (currentStep > 0)
                const SizedBox(width: 12),

              // ➡️ Next / ✅ Submit
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentStep == 6
                        ? const Color(0xFF2ECC71) // Emerald Green (Submit)
                        : const Color(0xFF008B9B), // Teal (Next)
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: currentStep == 6 ? submitForm : nextPage,
                  child: Text(
                    currentStep == 6 ? "Submit" : "Next",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),

    );
  }

  /// ================= STEPS =================

  /// 1️⃣ BASIC INFO
  Widget step1() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Basic Information"),
        TextField(
          decoration: const InputDecoration(labelText: "Country"),
          keyboardType: TextInputType.text,
          onChanged: (v) => patientForm.country = v,
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(labelText: "Age"),
          keyboardType: TextInputType.number,
          onChanged: (v) => patientForm.age = v,
        ),

        sectionTitle("Gender"),
        RadioListTile(
          title: const Text("Male"),
          value: "Male",
          groupValue: patientForm.gender,
          onChanged: (v) => setState(() => patientForm.gender = v!),
        ),
        RadioListTile(
          title: const Text("Female"),
          value: "Female",
          groupValue: patientForm.gender,
          onChanged: (v) => setState(() => patientForm.gender = v!),
        ),

        sectionTitle("Marital Status"),
        RadioListTile(
          title: const Text("Single"),
          value: "Single",
          groupValue: patientForm.maritalStatus,
          onChanged: (v) => setState(() => patientForm.maritalStatus = v!),
        ),
        RadioListTile(
          title: const Text("Married"),
          value: "Married",
          groupValue: patientForm.maritalStatus,
          onChanged: (v) => setState(() => patientForm.maritalStatus = v!),
        ),

        if (patientForm.gender == "Female")
          SwitchListTile(
            title: const Text("Pregnant"),
            value: patientForm.isPregnant,
            onChanged: (v) => setState(() => patientForm.isPregnant = v),
          ),
      ],
    );
  }

  /// 2️⃣ SMOKING & EXPOSURE
  Widget step2() {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          sectionTitle("Smoking & Exposure"),

          Smokingcheckbox("Non-smoker", patientForm.smokingExposure),

          CheckboxListTile(
            title: const Text("Ex-smoker"),
            value: isExSmoker,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  patientForm.smokingExposure.add("Ex-smoker");
                } else {
                  patientForm.smokingExposure.remove("Ex-smoker");
                  patientForm.exSmokerDuration = null; // تنظيف المدة
                  exSmokerYears = 0;
                  exSmokerMonths = 0;
                  exSmokerDurationText = '';
                }
              });
            },
          ),

          if (isExSmoker)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    patientForm.exSmokerDuration == null ||
                            patientForm.exSmokerDuration!.isEmpty
                        ? "Select duration"
                        : patientForm.exSmokerDuration!,
                  ),
                  onPressed: () => showExSmokerDialog(),
                ),
              ),
            ),

          Smokingcheckbox("Current smoker", patientForm.smokingExposure),
          Smokingcheckbox("Passive smoking exposure", patientForm.smokingExposure),
          Smokingcheckbox(
              "Biomass / pollution exposure", patientForm.smokingExposure),
        ],
      );
    }

  /// 3️⃣ MAIN COMPLAINT
  Widget step3() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Main Symptoms"),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: mainSymptoms.map((symptom) {
              final bool isSelected =
                  patientForm.mainSymptoms.contains(symptom);

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      patientForm.mainSymptoms.remove(symptom);
                    } else {
                      patientForm.mainSymptoms.add(symptom);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.teal.withOpacity(0.15)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSelected ? Colors.teal : Colors.grey.shade400,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    symptom,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected
                          ? Colors.teal.shade800
                          : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 24),
        /// **** add 
        sectionTitle("Additional Symptoms"),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: additionalSymptoms.map((symptom) {
              final bool isSelected =
                  patientForm.mainSymptoms.contains(symptom);

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      patientForm.mainSymptoms.remove(symptom);
                    } else {
                      patientForm.mainSymptoms.add(symptom);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.teal.withOpacity(0.15)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSelected ? Colors.teal : Colors.grey.shade400,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    symptom,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected
                          ? Colors.teal.shade800
                          : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 24),
        /// 
        sectionTitle("Duration"),
        const SizedBox(height: 8),

        RadioListTile<String>(
          title: const Text("< 1 week (suddenly)"),
          value: "<1 week",
          groupValue: patientForm.symptomsDuration,
          onChanged: (v) =>
              setState(() => patientForm.symptomsDuration = v!),
        ),
        RadioListTile<String>(
          title: const Text("1–3 weeks (gradually)"),
          value: "1–3 weeks",
          groupValue: patientForm.symptomsDuration,
          onChanged: (v) =>
              setState(() => patientForm.symptomsDuration = v!),
        ),
        RadioListTile<String>(
          title: const Text("> 1 month (chronic)"),
          value: ">1 month",
          groupValue: patientForm.symptomsDuration,
          onChanged: (v) =>
              setState(() => patientForm.symptomsDuration = v!),
        ),
      ],
    );
  }

  /// 4️⃣ COUGH DETAILS
  Widget step4() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Cough Details"),

        // 🫁 TYPE
        const SizedBox(height: 8),
        subsectionTitle("Type"),
        coughCheckbox("Dry cough", "dry_cough"),
        coughCheckbox("Productive cough (with sputum)", "productive_cough"),

        //  TIMING
        const SizedBox(height: 12),
        subsectionTitle("Timing"),
        coughCheckbox("Worse at night", "worse_at_night"),
        coughCheckbox("Worse in the morning", "worse_in_morning"),
        coughCheckbox("Continuous all day", "continuous_all_day"),

        // ASSOCIATED WITH
        const SizedBox(height: 12),
        subsectionTitle("Associated with"),
        coughCheckbox("Blood (Hemoptysis)", "hemoptysis"),
        coughCheckbox("Choking episodes", "choking_episodes"),
        coughCheckbox(
            "Post-nasal drip sensation", "post_nasal_drip"),

        //  SPUTUM COLOR
        const SizedBox(height: 16),
        sectionTitle("Sputum Color"),

        ...[
          "Clear",
          "White",
          "Yellow",
          "Green",
          "Bloody (with blood)"
        ].map(
          (color) => RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: Text(color),
            value: color,
            groupValue: patientForm.sputumColor,
            onChanged: (v) {
              setState(() {
                patientForm.sputumColor = v!;
              });
            },
          ),
        ),
      ],
    );
  }


  /// 5️⃣ PAST MEDICAL HISTORY
  Widget step5() {
    final bool hasSurgery =
        patientForm.pastMedicalHistory.contains("Previous surgery");

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Past Medical History"),
        ... [
          "Asthma",
          "Allergy",
          "Hypertension",
          "Diabetes",
          "CKD",
          "Thyroid disease",
          "Heart disease",
          "Previous surgery",
          ].map(
          (e) => medicalHistoryCheckbox(e),
        ),

        if (hasSurgery) ...[
          const SizedBox(height: 16),

          TextField(
            decoration: const InputDecoration(
              labelText: "Surgery details",
              hintText: "e.g. Appendectomy in 2018",
              border: OutlineInputBorder(),
            ),
            onChanged: (v) =>
                setState(() => patientForm.surgeryDetails = v),
          ),
        ],
      ],
    );
  }

  /// 6️⃣ FAMILY HISTORY
  Widget step6() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Family History"),

        familyHistoryCheckbox("Allergic rhinitis"),
        familyHistoryCheckbox("Eczema / atopic dermatitis"),
        familyHistoryCheckbox("Asthma / allergy"),
        familyHistoryCheckbox("Seasonal symptoms"),
      ],
    );
  }

  Widget step7() {
  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      sectionTitle("Audio Recording"),

      const SizedBox(height: 8),
      Text(
        "Please record the following sounds if possible.",
        style: TextStyle(color: Colors.grey.shade700),
      ),

      const SizedBox(height: 24),

      audioCard(
            title: "Cough Sound",
            description: "Record a sample of your cough",
            isRecording: isRecordingCough,
            hasAudio: coughAudioPath != null,
            onRecord: () async {
              await _startRecording("cough_audio.m4a");
              setState(() => isRecordingCough = true);
            },
            onStop: () async {
              final path = await _stopRecording();
              setState(() {
                isRecordingCough = false;
                coughAudioPath = path;
                patientForm.coughAudioPath = path;
              });
            },
          ),

      const SizedBox(height: 16),

      audioCard(
            title: "Breathing Sound",
            description: "Record normal breathing for few seconds",
            isRecording: isRecordingBreath,
            hasAudio: breathAudioPath != null,
            onRecord: () async {
              await _startRecording("breath_audio.m4a");
              setState(() => isRecordingBreath = true);
            },
            onStop: () async {
              final path = await _stopRecording();
              setState(() {
                isRecordingBreath = false;
                breathAudioPath = path;
                patientForm.breathAudioPath = path;
              });
            },
        ),

      const SizedBox(height: 40),
      ////////////// 
      sectionTitle("Additional Information (Optional)"),

      TextField(
        maxLines: 4,
        decoration: InputDecoration(
          hintText:
              "Would you like to explain more about your situation that you didn't find above?",
          filled: true,
          fillColor: const Color(0xFFF7F9FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (v) {
          patientForm.additionalNotes = v;
        },
      ),
    ],
  );
 }
  
  Widget audioCard({
      required String title,
      required String description,
      required bool isRecording,
      required bool hasAudio,
      required VoidCallback onRecord,
      required VoidCallback onStop,
    }) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.help_outline),
                  onPressed: showRecordingInstructions,
                ),
              ],
            ),

            Text(
              description,
              style: TextStyle(color: Colors.grey.shade700),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                ElevatedButton.icon(
                  icon: Icon(isRecording ? Icons.stop : Icons.mic),
                  label: Text(isRecording ? "Stop" : "Record"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isRecording ? Colors.red : const Color.fromARGB(255, 255, 255, 255),
                  ),
                  onPressed: () {
                    if (isRecording) {
                      stopTimer();
                      onStop();
                    } else {
                      startTimer();
                      onRecord();
                    }
                  },
                ),

                const SizedBox(width: 16),

                if (isRecording)
                  Text(
                    formatTime(recordingSeconds),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                if (hasAudio && !isRecording)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ],
        ),
      );
    }

  void startTimer() {
      recordingSeconds = 0;
      recordingTimer?.cancel();

      recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          recordingSeconds++;
        });
      });
    }

  void stopTimer() {
      recordingTimer?.cancel();
  }
  
Future<String> _getFilePath(String fileName) async {
  final dir = await getApplicationDocumentsDirectory();
  return "${dir.path}/$fileName.m4a";
}

Future<void> _startRecording(String fileName) async {
  if (await _recorder.hasPermission()) {
    final path = await _getFilePath(fileName);

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );
  }
}

Future<String?> _stopRecording() async {
  return await _recorder.stop();
}

  String formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  
  void showRecordingInstructions() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.info_outline, color: Colors.teal),
                    SizedBox(width: 8),
                    Text(
                      "Recording Instructions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                instructionItem(
                    "Make sure the environment is quiet and free of noise"),
                instructionItem(
                    "Ensure the recording lasts at least 5 seconds"),
                instructionItem(
                    "Keep the phone microphone close to your mouth"),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    child: const Text("Got it"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget instructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
  
}

class _ExSmokerDialog extends StatefulWidget {
  final int years;
  final int months;
  final Function(int, int) onConfirm;

  const _ExSmokerDialog({
    required this.years,
    required this.months,
    required this.onConfirm,
  });

  @override
  State<_ExSmokerDialog> createState() => _ExSmokerDialogState();
}

class _ExSmokerDialogState extends State<_ExSmokerDialog> {
  late int tempYears;
  late int tempMonths;

  @override
  void initState() {
    super.initState();
    tempYears = widget.years;
    tempMonths = widget.months;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Stopped smoking since",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    const Text("Years"),
                    NumberPicker(
                      minValue: 0,
                      maxValue: 50,
                      value: tempYears,
                      onChanged: (value) {
                        setState(() => tempYears = value);
                      },
                    ),
                  ],
                ),

                const SizedBox(width: 24),

                Column(
                  children: [
                    const Text("Months"),
                    NumberPicker(
                      minValue: 0,
                      maxValue: 11,
                      value: tempMonths,
                      onChanged: (value) {
                        setState(() => tempMonths = value);
                      },
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    child: const Text("Confirm"),
                    onPressed: () {
                      widget.onConfirm(tempYears, tempMonths);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

