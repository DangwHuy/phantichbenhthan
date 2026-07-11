import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';
import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';
import 'medical_diagnosis_screen.dart';

class SymptomScreeningScreen extends StatefulWidget {
  final Map<String, dynamic>? workflowContext;

  const SymptomScreeningScreen({super.key, this.workflowContext});

  @override
  State<SymptomScreeningScreen> createState() => _SymptomScreeningScreenState();
}

class _SymptomScreeningScreenState extends State<SymptomScreeningScreen> {
  bool _isLoading = false;

  int _nocturia = 0;
  int _foamyUrine = 0;
  int _edema = 0;
  int _fatigue = 0;
  int _brainFog = 0;
  int _itchySkin = 0;
  int _knownHypertension = 0;
  int _flankPain = 0;
  int _urineOutputChange = 0;
  int _historyUti = 0;

  Future<void> _submitData() async {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final lang = isEn ? 'en' : 'vi';
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/predict/symptoms?lang=$lang'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nocturia': _nocturia,
          'foamy_urine': _foamyUrine,
          'edema': _edema,
          'fatigue': _fatigue,
          'brain_fog': _brainFog,
          'itchy_skin': _itchySkin,
          'known_hypertension': _knownHypertension,
          'flank_pain': _flankPain,
          'urine_output_change': _urineOutputChange,
          'history_uti': _historyUti,
          'workflow_context': widget.workflowContext,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _showResultDialog(data);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showResultDialog(Map<String, dynamic> data) {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final workflowContext = (data['workflow_context'] as Map?)
        ?.cast<String, dynamic>();

    final riskLabel = data['risk_label'] ?? 'Unknown';
    final method = data['method'] == 'hybrid_ml_plus_weighted_heuristic'
        ? (isEn ? 'Hybrid ML + Weighted Rules' : 'Hybrid ML + Luật trọng số')
        : (isEn ? 'Rule-based fallback' : 'Luật trọng số minh bạch');
    final explanation = data['explanation'] ?? '';
    final factors = data['symptom_factors'] as List<dynamic>? ?? [];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEn
                    ? 'Symptom Screening Updated'
                    : 'Cập nhật sàng lọc triệu chứng',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.psychology,
                      size: 16,
                      color: Color(0xFF0F172A),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      method,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: riskLabel == 'High Risk'
                      ? Colors.red.withValues(alpha: 0.1)
                      : riskLabel == 'Moderate Risk'
                      ? Colors.orange.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isEn ? 'Screening Risk: ' : 'Mức độ Sàng lọc: ',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      riskLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: riskLabel == 'High Risk'
                            ? Colors.red
                            : riskLabel == 'Moderate Risk'
                            ? Colors.orange
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (factors.isNotEmpty) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Top Factors:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...factors
                    .take(3)
                    .map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 14,
                              color: Color(0xFF0891B2),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                f['name'].toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                f['source'].toString(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
              ],
              Text(
                explanation,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF0891B2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MedicalDiagnosisScreen(
                          workflowContext: workflowContext,
                          initialEgfr:
                              workflowContext?['inferred_medical_estimates']?['eGFR']
                                  ?.toDouble(),
                          initialCreatinine:
                              workflowContext?['inferred_medical_estimates']?['Creatinine']
                                  ?.toDouble(),
                          initialBp:
                              workflowContext?['inferred_medical_estimates']?['Systolic_BP']
                                  ?.toInt(),
                          initialAge:
                              workflowContext?['behavior_input']?['age']
                                  ?.toDouble() ??
                              30,
                          initialBMI:
                              workflowContext?['behavior_input']?['bmi']
                                  ?.toDouble() ??
                              22.0,
                          initialGender:
                              workflowContext?['behavior_input']?['gender']
                                  ?.toInt() ??
                              0,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    isEn
                        ? 'Continue to Clinical'
                        : 'Tiếp tục đánh giá Lâm sàng',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildToggle(
    String title,
    int value,
    ValueChanged<int> onChanged,
    bool isEn,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD7F3F8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          Switch(
            value: value == 1,
            onChanged: (val) => onChanged(val ? 1 : 0),
            activeThumbColor: const Color(0xFF0891B2),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Scaffold(
      body: Stack(
        children: [
          const MeshGradientBg(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Container(
                  margin: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD7F3F8)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0E7490).withValues(alpha: .08),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: TopNavBar(
                          title: isEn
                              ? 'Early Symptoms Screening'
                              : 'Sàng lọc triệu chứng sớm',
                          subtitle: isEn
                              ? 'Step 2: symptom signals before clinical inputs'
                              : 'Bước 2: dấu hiệu triệu chứng trước đánh giá lâm sàng',
                          flowLabel: isEn
                              ? 'Symptoms -> clinical'
                              : 'Triệu chứng -> lâm sàng',
                          flowIcon: Icons.psychology_alt_outlined,
                          showBack: true,
                          showHome: true,
                          currentStep: 2,
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          children: [
                            Text(
                              isEn
                                  ? 'Have you experienced any of these recently?'
                                  : 'Bạn có gặp phải các dấu hiệu này gần đây không?',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildToggle(
                              isEn
                                  ? 'Waking up at night to urinate'
                                  : 'Tiểu đêm nhiều lần',
                              _nocturia,
                              (val) => setState(() => _nocturia = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Foamy or bubbly urine'
                                  : 'Nước tiểu có bọt',
                              _foamyUrine,
                              (val) => setState(() => _foamyUrine = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Mild swelling around eyes/legs'
                                  : 'Phù nhẹ quanh mắt/chân',
                              _edema,
                              (val) => setState(() => _edema = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn ? 'Prolonged fatigue' : 'Mệt mỏi kéo dài',
                              _fatigue,
                              (val) => setState(() => _fatigue = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Difficulty concentrating'
                                  : 'Khó tập trung',
                              _brainFog,
                              (val) => setState(() => _brainFog = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn ? 'Itchy skin' : 'Ngứa da',
                              _itchySkin,
                              (val) => setState(() => _itchySkin = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Known hypertension'
                                  : 'Tăng huyết áp đã biết',
                              _knownHypertension,
                              (val) => setState(() => _knownHypertension = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Flank or lower back pain'
                                  : 'Đau lưng vùng hông',
                              _flankPain,
                              (val) => setState(() => _flankPain = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'Change in urine output'
                                  : 'Thay đổi lượng nước tiểu',
                              _urineOutputChange,
                              (val) => setState(() => _urineOutputChange = val),
                              isEn,
                            ),
                            _buildToggle(
                              isEn
                                  ? 'History of UTI'
                                  : 'Tiền sử nhiễm trùng tiểu',
                              _historyUti,
                              (val) => setState(() => _historyUti = val),
                              isEn,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: const Color(0xFF0891B2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: _isLoading ? null : _submitData,
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        isEn
                                            ? 'Analyze Symptoms'
                                            : 'Phân tích triệu chứng',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
