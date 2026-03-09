import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';


class PatientFormPage extends StatefulWidget {
  const PatientFormPage({super.key});

  @override
  State<PatientFormPage> createState() => _PatientFormPageState();
}

class _PatientFormPageState extends State<PatientFormPage> {
  final PageController _pageController = PageController();
  int currentStep = 0;

  /// ================= DATA MODEL =================
  String age = '';
  String gender = '';
  String maritalStatus = '';
  bool isPregnant = false;

  Set<String> smokingExposure = {};
  bool isExSmoker = false;
  String exSmokerDuration = '';
  int exSmokerYears = 0;
  int exSmokerMonths = 0;
  String exSmokerDurationText = '';

  Set<String> mainSymptoms = {};
  String symptomsDuration = '';

  Set<String> coughDetails = {};
  String sputumColor = '';

  Set<String> pastMedicalHistory = {};
  String surgeryDetails = '';

  Set<String> familyHistory = {};

  /// ================= HELPERS =================
  
  bool canGoNext() {
      if (currentStep == 0) {
        return age.isNotEmpty &&
            gender.isNotEmpty &&
            maritalStatus.isNotEmpty;
      }
      if (currentStep == 1) {
        if (isExSmoker && exSmokerDurationText.isEmpty) {
          return false;
        }
        return smokingExposure.isNotEmpty;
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

    if (currentStep < 5) {
      setState(() => currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }


  void submitForm() {
    debugPrint("Age: $age");
    debugPrint("Gender: $gender");
    debugPrint("Pregnant: $isPregnant");
    debugPrint("Smoking: $smokingExposure");
    debugPrint("Symptoms: $mainSymptoms");
    debugPrint("Duration: $symptomsDuration");
    debugPrint("Cough: $coughDetails");
    debugPrint("Sputum: $sputumColor");
    debugPrint("PMH: $pastMedicalHistory");
    debugPrint("Surgery: $surgeryDetails");
    debugPrint("Family: $familyHistory");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Form submitted successfully")),
    );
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
      if (currentStep > 0) {
        setState(() => currentStep--);
        _pageController.previousPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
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
                  exSmokerDurationText =
                      formatExSmokerDuration(y, m);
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

  Widget checkboxItem(String label, Set<String> targetSet) {
    return CheckboxListTile(
      title: Text(label),
      value: targetSet.contains(label),
      onChanged: (value) {
        setState(() {
          value == true ? targetSet.add(label) : targetSet.remove(label);
        });
      },
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Patient Form")),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          step1(),
          step2(),
          step3(),
          step4(),
          step5(),
          step6(),
        ],
      ),
      bottomNavigationBar: Padding(padding: const EdgeInsets.all(16),
       child: Row(
          children: [
            if (currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: previousPage,
                  child: const Text("Back"),
                ),
              ),

            if (currentStep > 0)
              const SizedBox(width: 12),

            Expanded(
              child: ElevatedButton(
                onPressed: currentStep == 5 ? submitForm : nextPage,
                child: Text(currentStep == 5 ? "Submit" : "Next"),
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
          decoration: const InputDecoration(labelText: "Age"),
          keyboardType: TextInputType.number,
          onChanged: (v) => age = v,
        ),

        sectionTitle("Gender"),
        RadioListTile(
          title: const Text("Male"),
          value: "Male",
          groupValue: gender,
          onChanged: (v) => setState(() => gender = v!),
        ),
        RadioListTile(
          title: const Text("Female"),
          value: "Female",
          groupValue: gender,
          onChanged: (v) => setState(() => gender = v!),
        ),

        sectionTitle("Marital Status"),
        RadioListTile(
          title: const Text("Single"),
          value: "Single",
          groupValue: maritalStatus,
          onChanged: (v) => setState(() => maritalStatus = v!),
        ),
        RadioListTile(
          title: const Text("Married"),
          value: "Married",
          groupValue: maritalStatus,
          onChanged: (v) => setState(() => maritalStatus = v!),
        ),

        if (gender == "Female")
          SwitchListTile(
            title: const Text("Pregnant"),
            value: isPregnant,
            onChanged: (v) => setState(() => isPregnant = v),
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
        checkboxItem("Non-smoker", smokingExposure),
        //checkboxItem("Ex-smoker", smokingExposure),
        CheckboxListTile(
            title: const Text("Ex-smoker"),
            value: isExSmoker,
            onChanged: (value) {
              setState(() {
                isExSmoker = value ?? false;

                if (isExSmoker) {
                  smokingExposure.add("Ex-smoker");
                } else {
                  smokingExposure.remove("Ex-smoker");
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
                    exSmokerDurationText.isEmpty
                        ? "Select duration"
                        : exSmokerDurationText,
                  ),
                  onPressed: () => showExSmokerDialog(),
                ),
              ),
            ),

        checkboxItem("Current smoker", smokingExposure),
        checkboxItem("Passive smoking exposure", smokingExposure),
        checkboxItem("Biomass / pollution exposure", smokingExposure),
      ],
    );
  }

  /// 3️⃣ MAIN COMPLAINT
  Widget step3() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Main Symptoms"),
        ...[
          "Cough",
          "Shortness of breath",
          "Chest pain",
          "Wheezing",
          "Fever",
          "Runny nose",
          "Sneezing",
          "Sore throat",
          "Hoarseness",
          "Loss of smell or taste",
          "Nausea / vomiting",
          "Diarrhea",
          "Weight loss",
          "Fatigue"
        ].map((e) => checkboxItem(e, mainSymptoms)),

        sectionTitle("Duration"),
        RadioListTile(
          title: const Text("< 1 week"),
          value: "<1 week",
          groupValue: symptomsDuration,
          onChanged: (v) => setState(() => symptomsDuration = v!),
        ),
        RadioListTile(
          title: const Text("1–3 weeks"),
          value: "1–3 weeks",
          groupValue: symptomsDuration,
          onChanged: (v) => setState(() => symptomsDuration = v!),
        ),
        RadioListTile(
          title: const Text("> 1 month"),
          value: ">1 month",
          groupValue: symptomsDuration,
          onChanged: (v) => setState(() => symptomsDuration = v!),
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
        checkboxItem("Dry cough", coughDetails),
        checkboxItem("Productive cough", coughDetails),
        checkboxItem("Worse at night", coughDetails),
        checkboxItem("Worse in the morning", coughDetails),
        checkboxItem("Blood (Hemoptysis)", coughDetails),

        sectionTitle("Sputum Color"),
        ...["Clear", "White", "Yellow", "Green", "Bloody"].map(
          (e) => RadioListTile(
            title: Text(e),
            value: e,
            groupValue: sputumColor,
            onChanged: (v) => setState(() => sputumColor = v!),
          ),
        ),
      ],
    );
  }

  /// 5️⃣ PAST MEDICAL HISTORY
  Widget step5() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Past Medical History"),
        ...[
          "Asthma",
          "Allergy",
          "Hypertension",
          "Diabetes",
          "CKD",
          "Thyroid disease",
          "Heart disease"
        ].map((e) => checkboxItem(e, pastMedicalHistory)),

        const SizedBox(height: 10),
        TextField(
          decoration:
              const InputDecoration(labelText: "Any surgery (specify)"),
          onChanged: (v) => surgeryDetails = v,
        ),
      ],
    );
  }

  /// 6️⃣ FAMILY HISTORY
  Widget step6() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle("Family History"),
        checkboxItem("Allergic rhinitis", familyHistory),
        checkboxItem("Eczema / atopic dermatitis", familyHistory),
        checkboxItem("Asthma / allergy", familyHistory),
        checkboxItem("Seasonal symptoms", familyHistory),
      ],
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

