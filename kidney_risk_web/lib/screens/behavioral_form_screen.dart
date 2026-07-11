import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/mesh_gradient_bg.dart';
import '../widgets/number_input_counter.dart';
import '../widgets/top_nav_bar.dart';
import 'symptom_screening_screen.dart';
import 'xai_explanation_screen.dart';

class BehavioralFormScreen extends StatefulWidget {
  const BehavioralFormScreen({super.key});

  @override
  State<BehavioralFormScreen> createState() => _BehavioralFormScreenState();
}

class _BehavioralFormScreenState extends State<BehavioralFormScreen> {
  int _age = 25;
  int _height = 170;
  int _weight = 65;

  int _sleepChoice = 1;
  int _dietChoice = 1;
  int _physicalChoice = 1;
  int _genderChoice = 0;
  int _smokingChoice = 0;
  int _alcoholChoice = 0;
  int _nsaidsChoice = 0;
  int _waterChoice = 1;
  int _checkupChoice = 1;

  bool _familyKidney = false;
  bool _familyHyper = false;
  bool _familyDiab = false;
  bool _isLoading = false;

  double get _bmi => _weight / ((_height / 100) * (_height / 100));
  double get _sleepValue => [4.0, 7.0, 9.0][_sleepChoice];
  double get _dietValue => [3.0, 6.0, 9.0][_dietChoice];
  double get _physicalValue => [3.0, 6.0, 9.0][_physicalChoice];
  double get _smokingValue => [0.0, 0.5, 1.0][_smokingChoice];
  double get _alcoholValue => [0.0, 4.0, 8.0][_alcoholChoice];
  double get _nsaidsValue => [0.0, 5.0, 10.0][_nsaidsChoice];
  double get _waterValue => [0.0, 1.0][_waterChoice];
  double get _checkupValue => [0.0, 2.0, 4.0][_checkupChoice];

  Future<void> _submitData() async {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final lang = isEn ? 'en' : 'vi';
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/predict/behavior?lang=$lang'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'age': _age.toDouble(),
          'gender': _genderChoice,
          'bmi': _bmi,
          'sleep': _sleepValue,
          'diet': _dietValue,
          'physical': _physicalValue,
          'smoking': _smokingValue,
          'alcohol': _alcoholValue,
          'family_kidney': _familyKidney ? 1.0 : 0.0,
          'family_hypertension': _familyHyper ? 1.0 : 0.0,
          'family_diabetes': _familyDiab ? 1.0 : 0.0,
          'nsaids': _nsaidsValue,
          'water': _waterValue,
          'checkups': _checkupValue,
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
        ).showSnackBar(SnackBar(content: Text('Cannot reach API: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showResultDialog(Map<String, dynamic> data) {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final analysisList = (data['analysis_list'] as List<dynamic>?) ?? [];
    final shapData = (data['shap_data'] as List<dynamic>?) ?? [];
    final estimates =
        (data['medical_estimates'] as Map<String, dynamic>?) ?? {};
    final workflowContext = (data['workflow_context'] as Map?)
        ?.cast<String, dynamic>();
    final riskText = data['risk_level']?.toString() ?? 'Unknown';
    final riskLabel = data['risk_label']?.toString() ?? '';
    final isLowRisk = riskLabel == 'Minimal Risk' || riskLabel == 'Low Risk';
    final isHighRisk =
        riskLabel == 'High Risk' || riskLabel == 'Very High Risk';
    final riskColor = isLowRisk
        ? const Color(0xFF059669)
        : (isHighRisk ? const Color(0xFFDC2626) : const Color(0xFFD97706));

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 680,
          padding: const EdgeInsets.all(28),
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
                          ? 'Lifestyle screening result'
                          : 'Kết quả tầm soát lối sống',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: riskColor.withValues(alpha: 0.24)),
                ),
                child: Row(
                  children: [
                    Icon(
                      isLowRisk
                          ? Icons.check_circle_outline_rounded
                          : Icons.warning_amber_rounded,
                      color: riskColor,
                      size: 36,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Estimated CKD risk'
                                : 'Mức rủi ro CKD dự kiến',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            riskText,
                            style: TextStyle(
                              fontSize: 21,
                              color: riskColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _EstimateRow(estimates: estimates),
              const SizedBox(height: 18),
              Text(
                isEn ? 'Key notes' : 'Lưu ý chính',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: analysisList.length,
                  itemBuilder: (context, index) {
                    final item = analysisList[index] as Map<String, dynamic>;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.checklist_rounded,
                            color: Color(0xFF0891B2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['desc']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    height: 1.45,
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
              const SizedBox(height: 18),
              Text(
                isEn
                    ? 'This is a screening estimate from machine-learning models. It does not replace a clinical diagnosis.'
                    : 'Đây là ước tính từ mô hình học máy. Nó không thay thế chẩn đoán y khoa.',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFFA5F3FC)),
                        foregroundColor: const Color(0xFF0891B2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => XaiExplanationScreen(
                              riskLevel: riskText,
                              shapData: shapData,
                              journeyStep: 1,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.insights_rounded),
                      label: Text(
                        isEn ? 'Optional explanation' : 'Giải thích tùy chọn',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SymptomScreeningScreen(
                              workflowContext: workflowContext,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.science_rounded),
                      label: Text(
                        isEn ? 'Continue clinical' : 'Đánh giá lâm sàng',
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
    final isDesktop = size.width > 850;
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;

    return Scaffold(
      body: Stack(
        children: [
          const MeshGradientBg(),
          SafeArea(
            child: Scrollbar(
              interactive: true,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 18,
                      vertical: 24,
                    ),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 940),
                      padding: EdgeInsets.all(isDesktop ? 34 : 22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFD7F3F8)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF0E7490,
                            ).withValues(alpha: 0.08),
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
                                ? 'Lifestyle screening'
                                : 'Tầm soát lối sống',
                            subtitle: isEn
                                ? 'Answer a short set of lifestyle questions. The result is a soft nudge that can guide users toward clinical testing.'
                                : 'Trả lời một số câu hỏi về lối sống. Kết quả giúp đưa ra hướng dẫn người dùng tới các bài kiểm tra lâm sàng.',
                            flowLabel: isEn
                                ? 'Step 1: behavior screening'
                                : 'Bước 1: tầm soát hành vi',
                            flowIcon: Icons.monitor_heart_outlined,
                            showBack: true,
                            showHome: true,
                            currentStep: 1,
                          ),
                          const SizedBox(height: 28),
                          _SectionTitle(
                            title: isEn ? 'Basic profile' : 'Thông tin cơ bản',
                            subtitle: isEn
                                ? 'Used to calculate BMI and normalize model inputs.'
                                : 'Dùng để tính BMI và chuẩn hóa đầu vào mô hình.',
                          ),
                          const SizedBox(height: 16),
                          isDesktop
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: NumberInputCounter(
                                        label: isEn ? 'Age' : 'Tuổi',
                                        value: _age,
                                        unit: isEn ? ' y' : ' tuổi',
                                        onChanged: (val) =>
                                            setState(() => _age = val),
                                        min: 15,
                                        max: 90,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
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
                                    const SizedBox(width: 16),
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
                                      unit: isEn ? ' y' : ' tuổi',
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
                          const SizedBox(height: 8),
                          _BmiBadge(bmi: _bmi),
                          const SizedBox(height: 28),
                          _SectionTitle(
                            title: isEn
                                ? 'Lifestyle signals'
                                : 'Dấu hiệu lối sống',
                            subtitle: isEn
                                ? 'Choose the option that best represents the user today.'
                                : 'Chọn câu trả lời phản ánh đúng nhất tình trạng của người dùng hiện tại.',
                          ),
                          const SizedBox(height: 18),
                          _buildChoiceGroup(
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
                          _buildChoiceGroup(
                            isEn ? 'Sleep quality' : 'Chất lượng giấc ngủ',
                            _sleepChoice,
                            [
                              {
                                'icon': Icons.bedtime_off_rounded,
                                'label': isEn ? '< 6 hours' : '< 6 giờ',
                              },
                              {
                                'icon': Icons.bedtime_rounded,
                                'label': isEn ? '6-8 hours' : '6-8 giờ',
                              },
                              {
                                'icon': Icons.hotel_rounded,
                                'label': isEn ? '> 8 hours' : '> 8 giờ',
                              },
                            ],
                            (val) => setState(() => _sleepChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn ? 'Diet pattern' : 'Chế độ ăn',
                            _dietChoice,
                            [
                              {
                                'icon': Icons.fastfood_rounded,
                                'label': isEn
                                    ? 'High salt or fast food'
                                    : 'Nhiều muối hoặc đồ ăn nhanh',
                              },
                              {
                                'icon': Icons.restaurant_rounded,
                                'label': isEn
                                    ? 'Mixed meals'
                                    : 'Khẩu phần hỗn hợp',
                              },
                              {
                                'icon': Icons.spa_rounded,
                                'label': isEn
                                    ? 'Balanced and green'
                                    : 'Cân bằng và ăn chay',
                              },
                            ],
                            (val) => setState(() => _dietChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn ? 'Physical activity' : 'Hoạt động thể chất',
                            _physicalChoice,
                            [
                              {
                                'icon': Icons.chair_rounded,
                                'label': isEn
                                    ? 'Mostly sedentary'
                                    : 'Phần lớn là ít vận động',
                              },
                              {
                                'icon': Icons.directions_walk_rounded,
                                'label': isEn
                                    ? 'Light activity'
                                    : 'Vận động nhẹ',
                              },
                              {
                                'icon': Icons.fitness_center_rounded,
                                'label': isEn
                                    ? 'Regular exercise'
                                    : 'Tập luyện thường xuyên',
                              },
                            ],
                            (val) => setState(() => _physicalChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn ? 'Smoking' : 'Hút thuốc',
                            _smokingChoice,
                            [
                              {
                                'icon': Icons.smoke_free_rounded,
                                'label': isEn ? 'No' : 'Không',
                              },
                              {
                                'icon': Icons.remove_circle_outline_rounded,
                                'label': isEn ? 'Occasional' : 'Thỉnh thoảng',
                              },
                              {
                                'icon': Icons.warning_amber_rounded,
                                'label': isEn ? 'Frequent' : 'Thường xuyên',
                              },
                            ],
                            (val) => setState(() => _smokingChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn ? 'Alcohol use' : 'Sử dụng rượu/bia',
                            _alcoholChoice,
                            [
                              {
                                'icon': Icons.local_cafe_rounded,
                                'label': isEn ? 'None' : 'Không',
                              },
                              {
                                'icon': Icons.local_bar_rounded,
                                'label': isEn ? 'Occasional' : 'Thỉnh thoảng',
                              },
                              {
                                'icon': Icons.report_problem_outlined,
                                'label': isEn ? 'Frequent' : 'Thường xuyên',
                              },
                            ],
                            (val) => setState(() => _alcoholChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn
                                ? 'NSAID painkiller use'
                                : 'Sử dụng thuốc giảm đau NSAID',
                            _nsaidsChoice,
                            [
                              {
                                'icon': Icons.medication_liquid_rounded,
                                'label': isEn ? 'None' : 'Không',
                              },
                              {
                                'icon': Icons.medication_rounded,
                                'label': isEn ? 'Occasional' : 'Thỉnh thoảng',
                              },
                              {
                                'icon': Icons.warning_rounded,
                                'label': isEn ? 'Frequent' : 'Thường xuyên',
                              },
                            ],
                            (val) => setState(() => _nsaidsChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn
                                ? 'Main drinking water source'
                                : 'Nguồn nước uống chính',
                            _waterChoice,
                            [
                              {
                                'icon': Icons.water_drop_outlined,
                                'label': isEn ? 'Untreated' : 'Chưa xử lý',
                              },
                              {
                                'icon': Icons.water_drop_rounded,
                                'label': isEn ? 'Filtered' : 'Đã lọc',
                              },
                            ],
                            (val) => setState(() => _waterChoice = val),
                            isDesktop,
                          ),
                          _buildChoiceGroup(
                            isEn ? 'Health checkups' : 'Kiểm tra sức khỏe',
                            _checkupChoice,
                            [
                              {
                                'icon': Icons.event_busy_rounded,
                                'label': isEn ? 'Rarely' : 'Hiếm khi',
                              },
                              {
                                'icon': Icons.event_available_rounded,
                                'label': isEn
                                    ? '1-2 per year'
                                    : '1-2 lần mỗi năm',
                              },
                              {
                                'icon': Icons.fact_check_rounded,
                                'label': isEn ? 'Regular' : 'Thường xuyên',
                              },
                            ],
                            (val) => setState(() => _checkupChoice = val),
                            isDesktop,
                          ),
                          const SizedBox(height: 4),
                          _SectionTitle(
                            title: isEn ? 'Family history' : 'Tiền sử gia đình',
                            subtitle: isEn
                                ? 'Select known family risk factors.'
                                : 'Chọn các yếu tố nguy cơ tiền sử gia đình.',
                          ),
                          const SizedBox(height: 12),
                          _buildFamilyCheckbox(
                            isEn
                                ? 'Kidney disease in family'
                                : 'Tiền sử bệnh thận trong gia đình',
                            _familyKidney,
                            (val) =>
                                setState(() => _familyKidney = val ?? false),
                          ),
                          _buildFamilyCheckbox(
                            isEn
                                ? 'Hypertension in family'
                                : 'Tiền sử tăng huyết áp trong gia đình',
                            _familyHyper,
                            (val) =>
                                setState(() => _familyHyper = val ?? false),
                          ),
                          _buildFamilyCheckbox(
                            isEn
                                ? 'Diabetes in family'
                                : 'Tiền sử bệnh tiểu đường trong gia đình',
                            _familyDiab,
                            (val) => setState(() => _familyDiab = val ?? false),
                          ),
                          const SizedBox(height: 26),
                          Align(
                            alignment: isDesktop
                                ? Alignment.centerRight
                                : Alignment.center,
                            child: SizedBox(
                              width: isDesktop ? null : double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _submitData,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.health_and_safety_rounded,
                                      ),
                                label: Text(
                                  _isLoading
                                      ? isEn
                                            ? 'Analyzing...'
                                            : 'Đang xử lý...'
                                      : isEn
                                      ? 'Run lifestyle screening'
                                      : 'Tiến hành tầm soát lối sống',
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyCheckbox(
    String title,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF0891B2),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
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
      ),
    );
  }

  Widget _buildChoiceCard(
    int index,
    Map<String, dynamic> option,
    bool isSelected,
    Function(int) onChanged,
    bool isDesktop,
  ) {
    return Padding(
      padding: EdgeInsets.only(
        right: isDesktop ? 12 : 0,
        bottom: isDesktop ? 0 : 10,
      ),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: option['label'].toString(),
        child: InkWell(
          onTap: () => onChanged(index),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE6FFFB) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF0891B2)
                    : const Color(0xFFE2E8F0),
                width: isSelected ? 1.7 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  option['icon'] as IconData,
                  color: isSelected
                      ? const Color(0xFF0891B2)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    option['label'].toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF164E63)
                          : const Color(0xFF334155),
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      fontSize: 14,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
      ],
    );
  }
}

class _BmiBadge extends StatelessWidget {
  final double bmi;

  const _BmiBadge({required this.bmi});

  @override
  Widget build(BuildContext context) {
    final label = bmi < 18.5
        ? 'Underweight'
        : (bmi < 25 ? 'Normal range' : 'Elevated BMI');
    final color = bmi > 25 ? const Color(0xFFDC2626) : const Color(0xFF059669);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Text(
        'BMI ${bmi.toStringAsFixed(1)} - $label',
        style: TextStyle(fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}

class _EstimateRow extends StatelessWidget {
  final Map<String, dynamic> estimates;

  const _EstimateRow({required this.estimates});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _EstimateTile(label: 'eGFR', value: '${estimates['eGFR'] ?? '--'}'),
        const SizedBox(width: 10),
        _EstimateTile(
          label: 'Creatinine',
          value: '${estimates['Creatinine'] ?? '--'}',
        ),
        const SizedBox(width: 10),
        _EstimateTile(
          label: 'Systolic BP',
          value: '${estimates['Systolic_BP'] ?? '--'}',
        ),
      ],
    );
  }
}

class _EstimateTile extends StatelessWidget {
  final String label;
  final String value;

  const _EstimateTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE6FFFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFA5F3FC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF164E63),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
