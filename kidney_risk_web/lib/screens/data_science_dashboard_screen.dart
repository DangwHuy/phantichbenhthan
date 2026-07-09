import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';
import 'dart:math' as math;

class DataScienceDashboardScreen extends StatefulWidget {
  const DataScienceDashboardScreen({super.key});

  @override
  State<DataScienceDashboardScreen> createState() =>
      _DataScienceDashboardScreenState();
}

class _DataScienceDashboardScreenState
    extends State<DataScienceDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _researchData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchResearchData();
  }

  Future<void> _fetchResearchData() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/research/summary'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('message')) {
          setState(() {
            _errorMessage = data['message'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _researchData = data;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage =
              'Failed to load research data. Server returned ${response.statusCode}.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error connecting to API. Is the server running?';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          const MeshGradientBg(),
          SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0891B2)),
                  )
                : _errorMessage.isNotEmpty
                ? _buildErrorState(context)
                : _buildDashboard(context),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(_errorMessage, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Quay lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;

    final summary = _researchData?['dataset_summary'] ?? {};
    final behaviorMetrics =
        _researchData?['behavior_metrics'] as List<dynamic>? ?? [];
    final medicalMetrics =
        _researchData?['medical_metrics'] as List<dynamic>? ?? [];
    final perClassMetrics =
        _researchData?['per_class_metrics'] as List<dynamic>? ?? [];
    final leakageAblation =
        _researchData?['leakage_ablation'] as List<dynamic>? ?? [];
    final beforeAfter = _researchData?['before_after'] as List<dynamic>? ?? [];
    final symptomModule =
        _researchData?['symptom_module'] as Map<String, dynamic>?;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ListView(
          padding: EdgeInsets.all(isDesktop ? 32 : 16),
          children: [
            TopNavBar(
              title: 'Data Science Evaluation',
              subtitle: isEn
                  ? 'Model metrics, dataset story and CKD screening evidence'
                  : 'Metric mô hình, câu chuyện dữ liệu và bằng chứng tầm soát CKD',
              flowLabel: isEn
                  ? 'Research dashboard'
                  : 'Bảng phân tích khoa học dữ liệu',
              flowIcon: Icons.query_stats_rounded,
              showBack: true,
              showHome: true,
            ),
            const SizedBox(height: 32),
            _buildExecutiveSummary(),
            const SizedBox(height: 40),
            _buildScientificStory(),
            const SizedBox(height: 40),
            if (beforeAfter.isNotEmpty) ...[
              _buildBeforeAfterSection(beforeAfter, isDesktop),
              const SizedBox(height: 40),
            ],
            _buildProcessingOutcomeFlow(isDesktop),
            const SizedBox(height: 40),
            _buildTimeline(isDesktop),
            const SizedBox(height: 40),
            _buildDatasetOverview(summary, isDesktop),
            const SizedBox(height: 40),
            if (symptomModule != null) ...[
              _buildSymptomModule(symptomModule, isDesktop),
              const SizedBox(height: 40),
            ],
            _buildBehaviorMetrics(behaviorMetrics, isDesktop),
            const SizedBox(height: 40),
            _buildMedicalMetrics(medicalMetrics, isDesktop),
            const SizedBox(height: 40),
            _buildPerClassMetrics(perClassMetrics, isDesktop),
            const SizedBox(height: 40),
            _buildLeakageAblation(leakageAblation),
            const SizedBox(height: 40),
            _buildThesisTakeaways(),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0891B2).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF0891B2), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExecutiveSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('1. Executive Summary', Icons.insights),
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 800;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildInsightCard(
                  'Dữ liệu hành vi bị lệch nhãn mạnh.',
                  Icons.warning_amber_rounded,
                  Colors.orange,
                  isDesktop,
                ),
                _buildInsightCard(
                  'Mô hình hành vi phù hợp vai trò sàng lọc, không phù hợp chẩn đoán.',
                  Icons.filter_alt,
                  Colors.blue,
                  isDesktop,
                ),
                _buildInsightCard(
                  'Chỉ số y khoa như eGFR, Creatinine quyết định phân tầng rủi ro.',
                  Icons.science,
                  Colors.teal,
                  isDesktop,
                ),
                _buildInsightCard(
                  'Mô hình nhận diện nhóm Very High Risk tốt hơn nhóm Minimal Risk.',
                  Icons.trending_up,
                  Colors.purple,
                  isDesktop,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildInsightCard(
    String text,
    IconData icon,
    Color color,
    bool isDesktop,
  ) {
    return Container(
      width: isDesktop ? 275 : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScientificStory() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_stories, color: Color(0xFF38BDF8), size: 32),
              SizedBox(width: 16),
              Text(
                'Câu chuyện khoa học dữ liệu chính',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Dự án không cố ép hành vi sống trở thành công cụ chẩn đoán bệnh thận. Kết quả phân tích cho thấy tín hiệu hành vi yếu và dữ liệu bị mất cân bằng. "
            "Vì vậy, hệ thống được thiết kế theo hướng an toàn hơn: hành vi dùng để sàng lọc sớm và khuyến nghị kiểm tra, còn chỉ số y khoa như eGFR, Creatinine và huyết áp dùng để phân tầng rủi ro lâm sàng.",
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFFE2E8F0),
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.3),
              ),
            ),
            child: const Text(
              '*Lưu ý: Ứng dụng chỉ hỗ trợ sàng lọc, không thay thế bác sĩ.',
              style: TextStyle(
                color: Color(0xFF7DD3FC),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBeforeAfterSection(List<dynamic> items, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('2. Before vs After Processing', Icons.compare),
        Column(
          children: items
              .map((item) => _buildBeforeAfterBlock(item, isDesktop))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBeforeAfterBlock(dynamic item, bool isDesktop) {
    final title = item['title'].toString();
    final beforeLines = List<String>.from(item['before']);
    final afterLines = List<String>.from(item['after']);
    final insight = item['insight'].toString();

    Widget beforeCard = _buildStateCard(
      'Trước xử lý',
      beforeLines,
      const Color(0xFFFFFBEB),
      const Color(0xFFB45309),
      Icons.warning_amber_rounded,
    );
    Widget afterCard = _buildStateCard(
      'Sau xử lý',
      afterLines,
      const Color(0xFFF0FDF4),
      const Color(0xFF047857),
      Icons.check_circle_outline,
    );
    Widget insightCard = _buildStateCard(
      'Insight khoa học',
      [insight],
      const Color(0xFFF0F9FF),
      const Color(0xFF0369A1),
      Icons.lightbulb_outline,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 20),
          isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: beforeCard),
                    const SizedBox(width: 16),
                    Expanded(child: afterCard),
                    const SizedBox(width: 16),
                    Expanded(child: insightCard),
                  ],
                )
              : Column(
                  children: [
                    beforeCard,
                    const SizedBox(height: 12),
                    afterCard,
                    const SizedBox(height: 12),
                    insightCard,
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildStateCard(
    String label,
    List<String> lines,
    Color bgColor,
    Color textColor,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 8),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: textColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 14,
                        color: textColor,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingOutcomeFlow(bool isDesktop) {
    final nodes = [
      'Raw Data',
      'Clean Data',
      'Imbalance Found',
      'Model Tested',
      'Negative Result',
      'Safer Architecture',
      'API',
      'Flutter App',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('3. Processing Outcome Flow', Icons.account_tree),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: isDesktop
              ? Wrap(
                  spacing: 8,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: List.generate(nodes.length, (index) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPipelineNode(nodes[index], index),
                        if (index < nodes.length - 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                          ),
                      ],
                    );
                  }),
                )
              : Column(
                  children: List.generate(nodes.length, (index) {
                    return Column(
                      children: [
                        _buildPipelineNode(nodes[index], index),
                        if (index < nodes.length - 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Icon(
                              Icons.arrow_downward_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                          ),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _buildPipelineNode(String text, int index) {
    final isTech = index >= 6;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isTech ? const Color(0xFF0F172A) : const Color(0xFF0891B2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTimeline(bool isDesktop) {
    final steps = [
      {
        "title": "Data Exploration",
        "file": "code/01_data_exploration.py",
        "did": "Đọc dữ liệu, kiểm tra dòng/cột, missing values, duplicate.",
        "res": "Dữ liệu sạch, không missing. Phát hiện nhãn lệch.",
        "meaning": "Bước nền tảng đảm bảo chất lượng data.",
      },
      {
        "title": "EDA Young Adults",
        "file": "code/02_eda_young_adults.py",
        "did": "Phân tích nhóm người trẻ, vẽ biểu đồ phân phối, tương quan.",
        "res": "Tín hiệu hành vi yếu, nhiều biến chồng lấn.",
        "meaning": "Xác nhận tính phức tạp của việc dùng hành vi đoán bệnh.",
      },
      {
        "title": "Imbalance Analysis",
        "file": "code/01_data_exploration.py",
        "did": "Đếm Diagnosis: 1524 bệnh vs 135 không bệnh.",
        "res": "Lệch nhãn cực mạnh (class imbalance).",
        "meaning": "Accuracy dễ gây hiểu nhầm, cần chú trọng F1, ROC-AUC.",
      },
      {
        "title": "Behavior to Medical Model",
        "file": "code/03_ml_behavior_to_medical.py",
        "did": "Dùng hành vi để ước tính eGFR, Creatinine.",
        "res": "Tín hiệu dự đoán không đủ chắc chắn.",
        "meaning": "Đây là một negative result quan trọng trong NCKH.",
      },
      {
        "title": "Synthetic/Balanced Data",
        "file": "code/06_fix_data_imbalance.py",
        "did": "Tạo tập dữ liệu cân bằng (2459 dòng).",
        "res": "Dataset cân bằng giúp model học tốt hơn.",
        "meaning": "Giúp thử nghiệm nhưng cần thận trọng khi diễn giải.",
      },
      {
        "title": "Medical Risk Model",
        "file": "code/04_ml_medical_to_risk.py",
        "did": "Dùng sinh hiệu/xét nghiệm đoán 5 mức Risk_Level.",
        "res": "Very High Risk nhận diện tốt, Minimal Risk còn yếu.",
        "meaning": "Tầng y khoa hoạt động tốt cho việc cảnh báo rủi ro cao.",
      },
      {
        "title": "Model Comparison & XAI",
        "file": "code/07_advanced_research_baseline.py",
        "did": "So sánh RandomForest, GradientBoosting; chạy SHAP.",
        "res": "Xác định mô hình tối ưu và đặc trưng quan trọng.",
        "meaning": "Giải thích hộp đen AI bằng XAI (eGFR chi phối mạnh).",
      },
      {
        "title": "Data Science Evaluation",
        "file": "code/09_data_science_evaluation.py",
        "did": "Sinh metrics CSV, confusion matrix, markdown report.",
        "res": "Có bộ metrics chuẩn xác, minh bạch.",
        "meaning": "Phục vụ trực tiếp việc viết báo cáo luận văn.",
      },
      {
        "title": "FastAPI Backend",
        "file": "api_server.py",
        "did": "Xây dựng các API endpoint dự đoán và research.",
        "res": "Model được deploy thành dịch vụ.",
        "meaning": "Đưa model từ môi trường script sang API thật.",
      },
      {
        "title": "Flutter Application",
        "file": "kidney_risk_web/",
        "did": "Xây dựng giao diện đa bước từ Sàng lọc -> Action Plan.",
        "res": "Sản phẩm demo hoàn thiện end-to-end.",
        "meaning": "Biến nghiên cứu DS thành giải pháp phục vụ người dùng.",
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('4. Project Journey Timeline', Icons.linear_scale),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: List.generate(steps.length, (index) {
              final step = steps[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0F172A),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (index < steps.length - 1)
                          Container(
                            width: 2,
                            height: isDesktop ? 120 : 160,
                            color: const Color(0xFFE2E8F0),
                          ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                step['title']!,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  step['file']!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildTimelineRow('Làm gì:', step['did']!),
                          _buildTimelineRow(
                            'Kết quả:',
                            step['res']!,
                            color: const Color(0xFF059669),
                          ),
                          _buildTimelineRow(
                            'Ý nghĩa:',
                            step['meaning']!,
                            color: const Color(0xFF0284C7),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineRow(
    String label,
    String text, {
    Color color = const Color(0xFF475569),
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatasetOverview(Map<String, dynamic> summary, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('5. Dataset Overview', Icons.dataset),
        isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildDatasetDetail(
                      'Behavior Raw',
                      1659,
                      54,
                      {'Bệnh': 1524, 'Không bệnh': 135},
                      Colors.orange,
                      'Mất cân bằng nhãn mạnh (imbalance)',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDatasetDetail(
                      'Behavior Balanced',
                      2459,
                      54,
                      null,
                      Colors.purple,
                      'Dữ liệu Synthetic (chống lệch)',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDatasetDetail(
                      'Medical Dataset',
                      25800,
                      67,
                      {
                        'Mod': 9526,
                        'High': 6128,
                        'Low': 5916,
                        'V.High': 3385,
                        'Min': 845,
                      },
                      Colors.teal,
                      '5 mức độ rủi ro (Risk_Level)',
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  _buildDatasetDetail(
                    'Behavior Raw',
                    1659,
                    54,
                    {'Bệnh': 1524, 'Không bệnh': 135},
                    Colors.orange,
                    'Mất cân bằng nhãn mạnh (imbalance)',
                  ),
                  const SizedBox(height: 16),
                  _buildDatasetDetail(
                    'Behavior Balanced',
                    2459,
                    54,
                    null,
                    Colors.purple,
                    'Dữ liệu Synthetic (chống lệch)',
                  ),
                  const SizedBox(height: 16),
                  _buildDatasetDetail(
                    'Medical Dataset',
                    25800,
                    67,
                    {
                      'Mod': 9526,
                      'High': 6128,
                      'Low': 5916,
                      'V.High': 3385,
                      'Min': 845,
                    },
                    Colors.teal,
                    '5 mức độ rủi ro (Risk_Level)',
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildDatasetDetail(
    String title,
    int rows,
    int cols,
    Map<String, int>? distribution,
    Color color,
    String insight,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatMetric('Rows', rows.toString()),
              _buildStatMetric('Columns', cols.toString()),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insight,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (distribution != null) ...[
            const SizedBox(height: 20),
            const Text(
              'Label Distribution',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            ...distribution.entries.map((e) {
              final maxVal = distribution.values.reduce(math.max);
              final pct = e.value / maxVal;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 70,
                      child: Text(
                        e.key,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: pct,
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      e.value.toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildStatMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomModule(
    Map<String, dynamic> symptomModule,
    bool isDesktop,
  ) {
    final method = symptomModule['method']?.toString() ?? '';
    final dataset = symptomModule['dataset']?.toString() ?? '';
    final learnedFeatures = List<String>.from(
      symptomModule['learned_features'] ?? [],
    );
    final heuristicFeatures = List<String>.from(
      symptomModule['heuristic_features'] ?? [],
    );
    final metrics = symptomModule['metrics'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('6. Symptom Screening Module', Icons.psychology),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightBox(
                "Module triệu chứng đã được nâng từ rule đếm số triệu chứng sang hybrid model. Những triệu chứng có trong dataset được học bằng ML; "
                "các triệu chứng không có dữ liệu trực tiếp được xử lý bằng luật trọng số minh bạch.",
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Method: $method',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      'Dataset: $dataset',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildFeatureList(
                            'Features learned from data (ML)',
                            learnedFeatures,
                            const Color(0xFF0891B2),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildFeatureList(
                            'Rule-based fallback symptoms',
                            heuristicFeatures,
                            const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _buildFeatureList(
                          'Features learned from data (ML)',
                          learnedFeatures,
                          const Color(0xFF0891B2),
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureList(
                          'Rule-based fallback symptoms',
                          heuristicFeatures,
                          const Color(0xFFF59E0B),
                        ),
                      ],
                    ),
              if (metrics.isNotEmpty) ...[
                const SizedBox(height: 24),
                _buildMetricBarChart(metrics, 'F1', Colors.indigo),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureList(String title, List<String> features, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: features
              .map(
                (f) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    f,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBehaviorMetrics(List<dynamic> metrics, bool isDesktop) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('7. Behavior Model Metrics', Icons.bar_chart),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightBox(
                "RandomForest và GradientBoosting có Accuracy cao (>0.9) nhưng ROC-AUC lại gần 0.5. "
                "Điều này cho thấy Accuracy bị ảo tưởng bởi class imbalance. Cảnh báo imbalance! Behavior model chỉ nên dùng để sàng lọc, không dùng chẩn đoán.",
              ),
              const SizedBox(height: 24),
              isDesktop
                  ? Row(
                      children: [
                        Expanded(
                          child: _buildMetricBarChart(
                            metrics,
                            'Accuracy',
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildMetricBarChart(
                            metrics,
                            'ROC_AUC',
                            Colors.red,
                            showWeakBadge: true,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _buildMetricBarChart(metrics, 'Accuracy', Colors.blue),
                        const SizedBox(height: 24),
                        _buildMetricBarChart(
                          metrics,
                          'ROC_AUC',
                          Colors.red,
                          showWeakBadge: true,
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMedicalMetrics(List<dynamic> metrics, bool isDesktop) {
    if (metrics.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('8. Medical Model Metrics', Icons.medical_services),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightBox(
                "Phân loại 5 lớp rủi ro khó hơn binary classification. Macro F1 phù hợp hơn cho multi-class imbalance. "
                "GradientBoosting đang nhỉnh hơn RandomForest một chút. Cần xem xét per-class metrics để đánh giá tính thực tiễn lâm sàng.",
              ),
              const SizedBox(height: 24),
              _buildMetricBarChart(metrics, 'Macro F1', Colors.teal),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerClassMetrics(List<dynamic> metrics, bool isDesktop) {
    if (metrics.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('9. Medical Per-Class Metrics', Icons.category),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightBox(
                "Per-class F1 cho biết lớp nào yếu/mạnh. Model ưu tiên và nhận diện cực tốt nhóm nguy cơ rất cao (Very High Risk), nhưng yếu ở nhóm nguy cơ tối thiểu (Minimal Risk). "
                "Đây là điểm cần cải thiện bằng việc thu thập thêm dữ liệu của người khỏe mạnh (Minimal Risk).",
              ),
              const SizedBox(height: 24),
              _buildHorizontalBarChart(
                metrics,
                'Class',
                'f1-score',
                Colors.purple,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeakageAblation(List<dynamic> metrics) {
    if (metrics.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '10. Leakage Ablation (Vai trò của eGFR)',
          Icons.compare_arrows,
        ),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightBox(
                "Việc loại bỏ eGFR làm hiệu năng mô hình giảm mạnh. Mặc dù có rủi ro data leakage nếu Risk_Level phụ thuộc trực tiếp vào eGFR, "
                "hệ thống vẫn minh bạch điều này và đóng vai trò như một hệ thống hỗ trợ phân tầng (Risk Stratification Support).",
              ),
              const SizedBox(height: 24),
              _buildHorizontalBarChart(
                metrics,
                'Model',
                'Macro F1',
                Colors.orange,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightBox(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.tips_and_updates, color: Color(0xFFEAB308)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBarChart(
    List<dynamic> metrics,
    String metricKey,
    Color color, {
    bool showWeakBadge = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              metricKey,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            if (showWeakBadge)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Weak Discrimination',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...metrics.map((m) {
          final modelName = m['Model'].toString().replaceAll('Classifier', '');
          final val = (m[metricKey] as num?)?.toDouble() ?? 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      modelName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      val.toStringAsFixed(3),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: math.min(1.0, val),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHorizontalBarChart(
    List<dynamic> data,
    String labelKey,
    String valueKey,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valueKey,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 16),
        ...data.map((m) {
          final label = m[labelKey].toString();
          final val = (m[valueKey] as num?)?.toDouble() ?? 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              children: [
                SizedBox(
                  width: 140,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: math.min(1.0, val),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 40,
                  child: Text(
                    val.toStringAsFixed(3),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildThesisTakeaways() {
    final takeaways = [
      "Dataset hành vi bị mất cân bằng mạnh, Accuracy không đủ tin cậy.",
      "ROC-AUC và per-class recall quan trọng hơn trong đánh giá rủi ro y tế.",
      "Behavior model phù hợp làm Behavioral Nudge (khuyến khích kiểm tra).",
      "Medical model phù hợp vai trò Risk Stratification Support (hỗ trợ phân tầng y khoa).",
      "Nhóm Very High Risk được nhận diện rất tốt, nhưng Minimal Risk là điểm yếu cần khắc phục.",
      "Cần quá trình external validation thực tế trước khi ứng dụng diện rộng.",
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '11. Có thể đưa vào báo cáo đồ án',
          Icons.fact_check,
        ),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF94A3B8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: takeaways
                .map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF10B981),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
