import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

if "import 'symptom_screening_screen.dart';" not in code:
    code = code.replace(
        "import 'medical_diagnosis_screen.dart';", 
        "import 'medical_diagnosis_screen.dart';\nimport 'symptom_screening_screen.dart';"
    )

old_nav = """                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MedicalDiagnosisScreen(
                              initialAge: _age,
                              initialGender: _genderChoice,
                              initialBMI: _bmi,
                              initialEgfr: (estimates['eGFR'] as num?)
                                  ?.toDouble(),
                              initialCreatinine:
                                  (estimates['Creatinine'] as num?)?.toDouble(),
                              initialBp: (estimates['Systolic_BP'] as num?)
                                  ?.toInt(),
                              workflowContext: workflowContext,
                            ),
                          ),
                        );"""
new_nav = """                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SymptomScreeningScreen(
                              workflowContext: workflowContext,
                            ),
                          ),
                        );"""
code = code.replace(old_nav, new_nav)
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)


med_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\medical_diagnosis_screen.dart'
with open(med_path, 'r', encoding='utf-8') as f:
    med_code = f.read()

if "import 'action_plan_screen.dart';" not in med_code:
    med_code = med_code.replace(
        "import 'xai_explanation_screen.dart';",
        "import 'xai_explanation_screen.dart';\nimport 'action_plan_screen.dart';"
    )

old_btn = """              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple.shade50,
                    foregroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    side: BorderSide(
                      color: Colors.purple.withValues(alpha: 0.3),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => XaiExplanationScreen(
                          riskLevel: riskText,
                          shapData: shapData,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.analytics),
                  label: Text(
                    isEn
                        ? 'View AI Explanation (XAI)'
                        : 'Xem giải thích AI (XAI)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),"""
new_btns = """              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        foregroundColor: Colors.purple,
                        side: BorderSide(color: Colors.purple.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => XaiExplanationScreen(
                              riskLevel: riskText,
                              shapData: shapData,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.analytics),
                      label: Text(isEn ? 'View XAI' : 'Xem XAI'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        backgroundColor: const Color(0xFF0891B2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ActionPlanScreen(
                              workflowContext: workflowContext ?? {},
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.favorite),
                      label: Text(isEn ? 'Action Plan' : 'Kế hoạch', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),"""
med_code = med_code.replace(old_btn, new_btns)
with open(med_path, 'w', encoding='utf-8') as f:
    f.write(med_code)

print("Navigations patched successfully!")
