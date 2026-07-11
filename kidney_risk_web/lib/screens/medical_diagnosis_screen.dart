import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/mesh_gradient_bg.dart';
import '../widgets/number_input_counter.dart';
import '../widgets/top_nav_bar.dart';
import 'xai_explanation_screen.dart';
import 'action_plan_screen.dart';

class MedicalDiagnosisScreen extends StatefulWidget {
  final int? initialAge;
  final int? initialGender;
  final double? initialBMI;
  final double? initialEgfr;
  final double? initialCreatinine;
  final int? initialBp;
  final Map<String, dynamic>? workflowContext;

  const MedicalDiagnosisScreen({
    super.key,
    this.initialAge,
    this.initialGender,
    this.initialBMI,
    this.initialEgfr,
    this.initialCreatinine,
    this.initialBp,
    this.workflowContext,
  });

  @override
  State<MedicalDiagnosisScreen> createState() => _MedicalDiagnosisScreenState();
}

class _MedicalDiagnosisScreenState extends State<MedicalDiagnosisScreen> {
  late int _age;
  late int _height;
  late int _weight;
  late int _genderChoice;
  late double _egfr;
  late double _creatinine;
  late int _systolicBp;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _age = widget.initialAge ?? 45;
    _genderChoice = widget.initialGender ?? 0;

    _height = 170;
    _weight = widget.initialBMI == null
        ? 70
        : (widget.initialBMI! * ((170 / 100) * (170 / 100))).round();

    _egfr = widget.initialEgfr ?? 90.0;
    _creatinine = widget.initialCreatinine ?? 0.9;
    _systolicBp = widget.initialBp ?? 120;
  }

  double get _bmi => _weight / ((_height / 100) * (_height / 100));

  Future<void> _submitData() async {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final lang = isEn ? 'en' : 'vi';
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/predict/medical?lang=$lang'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'age': _age.toDouble(),
          'gender': _genderChoice,
          'bmi': _bmi,
          'egfr': _egfr,
          'creatinine': _creatinine,
          'systolic_bp': _systolicBp.toDouble(),
          if (widget.workflowContext != null)
            'behavior_context': widget.workflowContext,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Server Error ${response.statusCode}');
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (mounted) {
        _showResultDialog(data);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Khong goi duoc API: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showResultDialog(Map<String, dynamic> data) {
    final recommendations = (data['recommendations'] as List<dynamic>?) ?? [];
    final shapData = (data['shap_data'] as List<dynamic>?) ?? [];
    final workflowContext = (data['workflow_context'] as Map?)
        ?.cast<String, dynamic>();
    final riskText = data['risk_level']?.toString() ?? 'Unknown';
    final riskLabel = data['risk_label']?.toString() ?? riskText;
    final isLowRisk = riskLabel == 'Minimal Risk' || riskLabel == 'Low Risk';
    final isHighRisk =
        riskLabel == 'High Risk' || riskLabel == 'Very High Risk';
    final riskColor = isLowRisk
        ? Colors.green
        : (isHighRisk ? Colors.red : Colors.orange);

    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isEn
                          ? 'Medical Diagnosis Result'
                          : 'Kết quả chẩn đoán y khoa',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: riskColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      isLowRisk
                          ? Icons.check_circle_outline
                          : Icons.warning_amber_rounded,
                      color: riskColor,
                      size: 40,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Risk Diagnosis:' : 'Chẩn đoán rủi ro:',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            riskText,
                            style: TextStyle(
                              fontSize: 22,
                              color: riskColor,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Text(
                isEn ? 'Detailed Indicators' : 'Chi tiết chỉ số',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 15),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: recommendations.length,
                  itemBuilder: (context, index) {
                    final item = recommendations[index] as Map<String, dynamic>;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.science_outlined,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item['desc']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isEn
                    ? '*Note: Results are for screening purposes only and do not replace professional medical diagnosis.'
                    : '*Lưu ý: Kết quả chỉ mang tính chất sàng lọc, không thay thế chẩn đoán của bác sĩ.',
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Colors.black45,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        foregroundColor: Colors.purple,
                        side: BorderSide(
                          color: Colors.purple.withValues(alpha: 0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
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
                              journeyStep: 3,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.analytics),
                      label: Text(
                        isEn ? 'Optional explanation' : 'Giải thích tùy chọn',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        backgroundColor: const Color(0xFF0891B2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ActionPlanScreen(
                              workflowContext: workflowContext ?? {},
                              shapData: shapData,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.favorite),
                      label: Text(
                        isEn ? 'Continue to Step 4' : 'Tiếp tục bước 4',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: Stack(
        children: [
          const MeshGradientBg(),
          Scrollbar(
            interactive: true,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 960),
                  margin: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 20,
                    vertical: 24,
                  ),
                  padding: EdgeInsets.all(isDesktop ? 34 : 22),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD7F3F8)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0E7490).withValues(alpha: 0.08),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TopNavBar(
                        title: isEn
                            ? 'Clinical Assessment'
                            : 'Đánh giá lâm sàng',
                        subtitle: isEn
                            ? 'Step 3: use actual lab values for clinical risk classification'
                            : 'Bước 3: dùng chỉ số xét nghiệm thực tế để phân loại rủi ro lâm sàng',
                        flowLabel: isEn
                            ? 'Clinical diagnosis'
                            : 'Đánh giá lâm sàng',
                        flowIcon: Icons.science_outlined,
                        showBack: true,
                        showHome: true,
                        currentStep: 3,
                      ),
                      if (widget.workflowContext != null) ...[
                        const SizedBox(height: 18),
                        Padding(
                          padding: EdgeInsets.only(
                            left: isDesktop ? 45 : 10,
                            right: isDesktop ? 45 : 10,
                          ),
                          child: _WorkflowContextPanel(
                            contextData: widget.workflowContext!,
                            isEnglish: isEn,
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                      Padding(
                        padding: EdgeInsets.only(
                          left: isDesktop ? 45 : 10,
                          right: isDesktop ? 45 : 10,
                        ),
                        child: isDesktop
                            ? Row(
                                children: [
                                  Expanded(
                                    child: NumberInputCounter(
                                      label: isEn ? 'Age' : 'Tuổi',
                                      value: _age,
                                      unit: isEn ? ' years' : ' tuổi',
                                      onChanged: (val) =>
                                          setState(() => _age = val),
                                      min: 15,
                                      max: 90,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: NumberInputCounter(
                                      label: isEn ? 'Height' : 'Chiều cao',
                                      value: _height,
                                      unit: ' cm',
                                      onChanged: (val) =>
                                          setState(() => _height = val),
                                      min: 100,
                                      max: 220,
                                      step: 5,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: NumberInputCounter(
                                      label: isEn ? 'Weight' : 'Cân nặng',
                                      value: _weight,
                                      unit: ' kg',
                                      onChanged: (val) =>
                                          setState(() => _weight = val),
                                      min: 30,
                                      max: 150,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  NumberInputCounter(
                                    label: isEn ? 'Age' : 'Tuổi',
                                    value: _age,
                                    unit: isEn ? ' years' : ' tuổi',
                                    onChanged: (val) =>
                                        setState(() => _age = val),
                                    min: 15,
                                    max: 90,
                                  ),
                                  NumberInputCounter(
                                    label: isEn ? 'Height' : 'Chiều cao',
                                    value: _height,
                                    unit: ' cm',
                                    onChanged: (val) =>
                                        setState(() => _height = val),
                                    min: 100,
                                    max: 220,
                                    step: 5,
                                  ),
                                  NumberInputCounter(
                                    label: isEn ? 'Weight' : 'Cân nặng',
                                    value: _weight,
                                    unit: ' kg',
                                    onChanged: (val) =>
                                        setState(() => _weight = val),
                                    min: 30,
                                    max: 150,
                                  ),
                                ],
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: isDesktop ? 45 : 10,
                          right: isDesktop ? 45 : 10,
                          bottom: 20,
                        ),
                        child: _buildChoiceGroup(
                          isEn ? 'Biological sex' : 'Giới tính sinh học',
                          _genderChoice,
                          [
                            {
                              'icon': Icons.male_rounded,
                              'label': isEn ? 'Male' : 'Nam',
                            },
                            {
                              'icon': Icons.female_rounded,
                              'label': isEn ? 'Female' : 'Nữ',
                            },
                          ],
                          (val) => setState(() => _genderChoice = val),
                          isDesktop,
                        ),
                      ),
                      const Divider(height: 40),
                      Padding(
                        padding: EdgeInsets.only(left: isDesktop ? 45 : 10),
                        child: Text(
                          isEn
                              ? 'Clinical Indicators'
                              : 'Chỉ số Xét nghiệm Y khoa',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: EdgeInsets.only(
                          left: isDesktop ? 45 : 10,
                          right: isDesktop ? 45 : 10,
                        ),
                        child: Column(
                          children: [
                            _buildSlider(
                              'eGFR',
                              _egfr,
                              10.0,
                              150.0,
                              'mL/min',
                              (val) => setState(() => _egfr = val),
                            ),
                            _buildSlider(
                              isEn
                                  ? 'Serum Creatinine'
                                  : 'Creatinine huyết thanh',
                              _creatinine,
                              0.5,
                              10.0,
                              'mg/dL',
                              (val) => setState(() => _creatinine = val),
                              divisions: 95,
                            ),
                            _buildSlider(
                              isEn
                                  ? 'Systolic Blood Pressure'
                                  : 'Huyết áp tâm thu',
                              _systolicBp.toDouble(),
                              90,
                              200,
                              'mmHg',
                              (val) =>
                                  setState(() => _systolicBp = val.toInt()),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Align(
                        alignment: isDesktop
                            ? Alignment.centerRight
                            : Alignment.center,
                        child: SizedBox(
                          width: isDesktop ? null : double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0891B2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 18,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _isLoading ? null : _submitData,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.science,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              _isLoading
                                  ? (isEn ? 'Processing...' : 'Đang xử lý...')
                                  : (isEn
                                        ? 'Analyze Risk Level'
                                        : 'Chẩn đoán Cấp độ Y khoa'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    String unit,
    Function(double) onChanged, {
    int? divisions,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${value.toStringAsFixed(1)} $unit',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.blue,
              inactiveTrackColor: Colors.blue.withValues(alpha: 0.2),
              thumbColor: Colors.white,
              trackHeight: 8.0,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceGroup(
    String title,
    int selectedIndex,
    List<Map<String, dynamic>> options,
    Function(int) onChanged,
    bool isDesktop,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 10),
        isDesktop
            ? Row(
                children: options.asMap().entries.map((entry) {
                  return Expanded(
                    child: _buildChoiceCard(
                      entry.key,
                      entry.value,
                      selectedIndex == entry.key,
                      onChanged,
                      isDesktop,
                    ),
                  );
                }).toList(),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: options.asMap().entries.map((entry) {
                  return _buildChoiceCard(
                    entry.key,
                    entry.value,
                    selectedIndex == entry.key,
                    onChanged,
                    isDesktop,
                  );
                }).toList(),
              ),
      ],
    );
  }

  Widget _buildChoiceCard(
    int index,
    Map<String, dynamic> option,
    bool isSelected,
    Function(int) onChanged,
    bool isDesktop,
  ) {
    return GestureDetector(
      onTap: () => onChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(
          right: isDesktop ? 15 : 0,
          bottom: isDesktop ? 0 : 10,
        ),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade700 : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.black12,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              option['icon'] as IconData,
              color: isSelected ? Colors.white : Colors.black87,
            ),
            const SizedBox(width: 10),
            Text(
              option['label'].toString(),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkflowContextPanel extends StatelessWidget {
  final Map<String, dynamic> contextData;
  final bool isEnglish;

  const _WorkflowContextPanel({
    required this.contextData,
    required this.isEnglish,
  });

  @override
  Widget build(BuildContext context) {
    final estimates =
        (contextData['inferred_medical_estimates'] as Map?) ?? const {};
    final riskLabel = contextData['behavior_risk_label']?.toString() ?? '--';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6FFFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA5F3FC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, color: Color(0xFF0891B2)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'Linked from lifestyle screening'
                      : 'Liên kết từ bước tầm soát lối sống',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF164E63),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isEnglish
                ? 'The clinical form was prefilled with inferred values from the previous step. You can adjust them if real lab results are available.'
                : 'Biểu mẫu y khoa đã được điền sẵn bằng các chỉ số nội suy từ bước trước. Bạn có thể chỉnh lại nếu đã có kết quả xét nghiệm thật.',
            style: const TextStyle(
              height: 1.45,
              fontSize: 13,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _WorkflowChip(label: 'Risk', value: riskLabel),
              _WorkflowChip(
                label: 'eGFR',
                value: '${estimates['eGFR'] ?? '--'}',
              ),
              _WorkflowChip(
                label: 'Creatinine',
                value: '${estimates['Creatinine'] ?? '--'}',
              ),
              _WorkflowChip(
                label: 'Systolic BP',
                value: '${estimates['Systolic_BP'] ?? '--'}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WorkflowChip extends StatelessWidget {
  final String label;
  final String value;

  const _WorkflowChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFA5F3FC)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF164E63),
        ),
      ),
    );
  }
}
