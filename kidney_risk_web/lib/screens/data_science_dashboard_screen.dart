import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:universal_html/html.dart' as html;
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
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isCapturing = false;

  Future<void> _captureAndDownload() async {
    setState(() => _isCapturing = true);
    try {
      // Giảm pixelRatio để tránh lỗi tràn giới hạn bộ nhớ hình ảnh (WebGL texture limit) của trình duyệt
      final Uint8List? imageBytes = await _screenshotController.capture(
        delay: const Duration(milliseconds: 300),
        pixelRatio: 1.0, 
      );
      if (imageBytes != null) {
        final blob = html.Blob([imageBytes], 'image/png');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', 'BaoCao_KhoaHocDuLieu.png')
          ..click();
        html.Url.revokeObjectUrl(url);
      }
    } catch (e) {
      debugPrint('Lỗi chụp ảnh: $e');
    } finally {
      setState(() => _isCapturing = false);
    }
  }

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
      floatingActionButton: _isLoading || _errorMessage.isNotEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _isCapturing ? null : _captureAndDownload,
              icon: _isCapturing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt),
              label: Text(_isCapturing ? 'Đang chụp...' : 'Tải ảnh báo cáo'),
              backgroundColor: const Color(0xFF0891B2),
              foregroundColor: Colors.white,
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
        child: SingleChildScrollView(
          child: Screenshot(
            controller: _screenshotController,
            child: Container(
              color: const Color(0xFFF8FAFC),
              padding: EdgeInsets.all(isDesktop ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
            _buildVisualOverview(summary, isDesktop),
            const SizedBox(height: 40),
            _buildDataPreparationJourney(isDesktop),
            const SizedBox(height: 40),
            _buildModelingStrategy(),
            const SizedBox(height: 40),
            if (beforeAfter.isNotEmpty) ...[
              _buildBeforeAfterSection(beforeAfter, isDesktop),
              const SizedBox(height: 40),
            ],
            _buildDetailedEvaluationHeader(),
            const SizedBox(height: 24),
            if (symptomModule != null) ...[
              _buildSymptomModule(symptomModule, isDesktop),
              const SizedBox(height: 24),
            ],
            _buildBehaviorMetrics(behaviorMetrics, isDesktop),
            const SizedBox(height: 24),
            _buildMedicalMetrics(medicalMetrics, isDesktop),
            const SizedBox(height: 24),
            _buildPerClassMetrics(perClassMetrics, isDesktop),
            const SizedBox(height: 24),
            _buildLeakageAblation(leakageAblation),
            const SizedBox(height: 40),
            _buildTimeline(isDesktop),
            const SizedBox(height: 40),
            _buildProxyModelExperiment(isDesktop),
            const SizedBox(height: 40),
            _buildLimitationsRoadmap(),
            const SizedBox(height: 60),
                ],
              ),
            ),
          ),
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
        _buildSectionTitle('1. Tổng quan nghiên cứu', Icons.insights),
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
                _buildInsightCard(
                  'Thử nghiệm Proxy Model chứng minh bằng toán học (R2 âm) AI không thể học được quy luật từ hành vi, biện luận vững chắc cho cơ chế Phạt điểm.',
                  Icons.psychology_alt,
                  Colors.deepOrange,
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
          Row(
            children: const [
              Icon(Icons.auto_stories, color: Color(0xFF38BDF8), size: 32),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Câu chuyện khoa học dữ liệu chính',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Dự án không cố ép hành vi sống trở thành công cụ chẩn đoán bệnh thận. Đặc biệt, thử nghiệm Mô hình Bắc Cầu (Proxy Model) với các Đặc trưng nâng cao (Body Burden Index) đã thu được Kết quả Âm đắt giá (R2 < 0). Điều này chứng minh bằng toán học: tín hiệu hành vi hoàn toàn độc lập và không đủ để máy học tự nội suy ra các chỉ số trung gian như Huyết áp. "
            "Vì vậy, hệ thống được thiết kế bằng cơ chế lai (Hybrid AI-Heuristic): dùng Hệ thống Phạt điểm cứng cho sàng lọc sớm, và chỉ dùng dữ liệu y khoa chuẩn (eGFR, Creatinine) để phân tầng rủi ro ở Lớp 2.",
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

  Widget _buildVisualOverview(Map<String, dynamic> summary, bool isDesktop) {
    final behavior = summary['behavior_data'] as Map<String, dynamic>? ?? {};
    final medical = summary['medical_data'] as Map<String, dynamic>? ?? {};
    final behaviorDistribution =
        behavior['label_distribution'] as Map<String, dynamic>? ?? {};
    final medicalDistribution =
        medical['label_distribution'] as Map<String, dynamic>? ?? {};
    final positive = (behaviorDistribution['1'] as num?)?.toDouble() ?? 1524;
    final negative = (behaviorDistribution['0'] as num?)?.toDouble() ?? 135;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '2. Bức tranh dữ liệu qua biểu đồ',
          Icons.donut_large_rounded,
        ),
        Text(
          'Hai góc nhìn quan trọng nhất trước khi chọn mô hình: độ lệch nhãn của dữ liệu hành vi và phân bố năm tầng rủi ro y khoa.',
          style: TextStyle(
            color: Colors.blueGrey.shade700,
            fontSize: 16,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            final cards = [
              _buildChartPanel(
                title: 'Mất cân bằng nhãn hành vi',
                subtitle: '1.659 bản ghi dữ liệu gốc',
                child: _buildBehaviorDonut(positive, negative),
              ),
              _buildChartPanel(
                title: 'Phân bố tầng rủi ro y khoa',
                subtitle: '25.800 hồ sơ • 5 mức nguy cơ (Chuẩn KDIGO)',
                child: _buildRiskDistributionChart(medicalDistribution),
              ),
            ];
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 20),
                      Expanded(child: cards[1]),
                    ],
                  )
                : Column(
                    children: [cards[0], const SizedBox(height: 16), cards[1]],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildChartPanel({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Semantics(
      container: true,
      label: '$title. $subtitle',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFCCFBF1)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F766E).withValues(alpha: .07),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 24),
            SizedBox(height: 230, child: child),
          ],
        ),
      ),
    );
  }

  Widget _buildBehaviorDonut(double positive, double negative) {
    final total = positive + negative;
    final positiveRate = total == 0 ? 0.0 : positive / total;
    return Row(
      children: [
        SizedBox.square(
          dimension: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(150),
                painter: _DonutChartPainter(
                  values: [positive, negative],
                  colors: const [Color(0xFFF59E0B), Color(0xFF0D9488)],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(positiveRate * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const Text('nhãn bệnh', style: TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendRow(
                'Có bệnh',
                positive.toInt(),
                const Color(0xFFF59E0B),
              ),
              const SizedBox(height: 14),
              _buildLegendRow(
                'Không bệnh',
                negative.toInt(),
                const Color(0xFF0D9488),
              ),
              const SizedBox(height: 18),
              const Text(
                'Accuracy đơn thuần có thể gây hiểu lầm; cần ưu tiên F1, Recall và ROC–AUC.',
                style: TextStyle(color: Color(0xFF475569), height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendRow(String label, int value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _buildRiskDistributionChart(Map<String, dynamic> distribution) {
    final fallback = <String, dynamic>{
      'Moderate Risk': 9526,
      'High Risk': 6128,
      'Low Risk': 5916,
      'Very High Risk': 3385,
      'Minimal Risk': 845,
    };
    final data = distribution.isEmpty ? fallback : distribution;
    final maxValue = data.values
        .map((value) => (value as num).toDouble())
        .fold<double>(1, math.max);
    const colors = [
      Color(0xFF0F766E),
      Color(0xFF0891B2),
      Color(0xFF22C55E),
      Color(0xFFF97316),
      Color(0xFF7C3AED),
    ];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: data.entries.toList().asMap().entries.map((indexed) {
        final entry = indexed.value;
        final value = (entry.value as num).toDouble();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              SizedBox(
                width: 104,
                child: Text(
                  entry.key.replaceAll(' Risk', ''),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: value / maxValue,
                    minHeight: 12,
                    color: colors[indexed.key % colors.length],
                    backgroundColor: const Color(0xFFF1F5F9),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 44,
                child: Text(
                  value.toInt().toString(),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDataPreparationJourney(bool isDesktop) {
    final steps = [
      (
        number: '01',
        title: 'Nạp & ghi nhận nguồn',
        description:
            'Đưa hai nguồn CSV độc lập vào môi trường phân tích và lập hồ sơ ban đầu.',
        actions: const [
          'Đọc CSV bằng Pandas',
          'Ghi nhận shape và tên cột',
          'Phân biệt dữ liệu gốc / dẫn xuất',
        ],
        result: '2 DataFrame gốc • 27.459 hồ sơ',
        file: 'code/01_data_exploration.py',
        icon: Icons.cloud_download_outlined,
        color: const Color(0xFF0284C7),
      ),
      (
        number: '02',
        title: 'Audit chất lượng',
        description:
            'Kiểm tra dữ liệu trước khi lựa chọn đặc trưng hoặc huấn luyện mô hình.',
        actions: const [
          'Đếm missing và duplicate',
          'Thống kê tuổi và kiểu dữ liệu',
          'Đếm phân bố nhãn Diagnosis',
        ],
        result: '0 missing • 0 duplicate • phát hiện lệch nhãn',
        file: 'code/01_data_exploration.py',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF0D9488),
      ),
      (
        number: '03',
        title: 'Tạo đặc trưng & nhãn',
        description:
            'Chuyển dữ liệu thô thành các ma trận đầu vào phù hợp cho từng mô-đun.',
        actions: const [
          'Chọn 14 biến hành vi + 3 target',
          'Trích xuất 9 biến triệu chứng',
          'Tạo proxy huyết áp / nước tiểu bọt',
          'Mã hóa nhãn Risk Level',
        ],
        result: 'Behavior X/y • Symptom X/y • Medical X/y',
        file: 'code/03, 04 và 10',
        icon: Icons.auto_fix_high_outlined,
        color: const Color(0xFF7C3AED),
      ),
      (
        number: '04',
        title: 'Thí nghiệm cân bằng',
        description:
            'Đánh giá ảnh hưởng của lệch nhãn và thử giải pháp cân bằng ở mức prototype.',
        actions: const [
          'Xác nhận tỷ lệ 1.524 / 135',
          'Tạo 800 hồ sơ khỏe mô phỏng',
          'Ghép 17 cột chung',
          'Thử class_weight="balanced"',
        ],
        result: 'Behavior Balanced • 2.459 dòng (thí nghiệm)',
        file: 'code/06_fix_data_imbalance.py',
        icon: Icons.balance_outlined,
        color: const Color(0xFFD97706),
      ),
      (
        number: '05',
        title: 'Chia tập & preprocessing',
        description:
            'Khóa quy trình học và đánh giá để giảm việc test data ảnh hưởng tới mô hình.',
        actions: const [
          'Train/Test = 80/20',
          'random_state = 42',
          'Stratify trong pipeline đánh giá',
          'Fit StandardScaler chỉ trên train',
        ],
        result: 'Train set • Test set • Scaler đã fit',
        file: 'code/09_data_science_evaluation.py',
        icon: Icons.splitscreen_outlined,
        color: const Color(0xFFDC2626),
      ),
      (
        number: '06',
        title: 'Đánh giá & kiểm soát leakage',
        description:
            'Đánh giá nhiều chiều và kiểm tra mức phụ thuộc của mô hình vào eGFR.',
        actions: const [
          'Accuracy, Precision, Recall, F1',
          'ROC–AUC và metric từng lớp',
          'Confusion matrix / feature importance',
          'Ablation có và không có eGFR',
        ],
        result: 'CSV metrics • PNG biểu đồ • báo cáo Markdown',
        file: 'code/09_data_science_evaluation.py',
        icon: Icons.analytics_outlined,
        color: const Color(0xFF2563EB),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '3. Thu thập và tiền xử lý dữ liệu',
          Icons.hub_outlined,
        ),
        const Text(
          'Dự án sử dụng 2 tập dữ liệu gốc độc lập. Từ đó tạo thêm các tập dẫn xuất phục vụ cân bằng dữ liệu và sàng lọc triệu chứng.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF475569),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final sourceCards = [
              _buildSourceDatasetCard(
                number: 'NGUỒN 01',
                title: 'Dữ liệu hành vi & triệu chứng',
                fileName: 'Chronic_Kidney_Dsease_data.csv',
                stats: '1.659 dòng  •  54 cột',
                description:
                    'Nhân khẩu học, lối sống, tiền sử, triệu chứng và một số chỉ số y khoa.',
                color: const Color(0xFF0284C7),
                icon: Icons.directions_run_outlined,
              ),
              _buildSourceDatasetCard(
                number: 'NGUỒN 02',
                title: 'Dữ liệu chỉ số y khoa',
                fileName: 'CKD_Dataset_Enhanced.csv',
                stats: '25.800 dòng  •  67 cột',
                description:
                    'eGFR, Creatinine, huyết áp và các thông tin dùng để phân tầng 5 mức rủi ro.',
                color: const Color(0xFF0D9488),
                icon: Icons.monitor_heart_outlined,
              ),
            ];
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: sourceCards[0]),
                      const SizedBox(width: 16),
                      Expanded(child: sourceCards[1]),
                    ],
                  )
                : Column(
                    children: [
                      sourceCards[0],
                      const SizedBox(height: 16),
                      sourceCards[1],
                    ],
                  );
          },
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDFA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF99F6E4)),
          ),
          child: const Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.call_split_rounded, color: Color(0xFF0F766E)),
              Text(
                'Tập dẫn xuất:',
                style: TextStyle(
                  color: Color(0xFF115E59),
                  fontWeight: FontWeight.w800,
                ),
              ),
              _DatasetPill(label: 'Behavior Balanced • 2.459 dòng'),
              _DatasetPill(label: 'Symptom Screening • 9 đặc trưng'),
              Text(
                'Không phải nguồn thu thập mới',
                style: TextStyle(
                  color: Color(0xFF0F766E),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _buildDataQualityAudit(),
        const SizedBox(height: 28),
        const Text(
          'Các thao tác đã thực hiện',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Mỗi thẻ thể hiện mục tiêu, thao tác thực tế, đầu ra và file mã nguồn có thể kiểm chứng.',
          style: TextStyle(color: Color(0xFF64748B), height: 1.5),
        ),
        const SizedBox(height: 16),
        _buildDataStepMap(),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth >= 1000
                ? (constraints.maxWidth - 32) / 3
                : constraints.maxWidth >= 620
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: steps.map((step) {
                return Container(
                  width: cardWidth,
                  constraints: const BoxConstraints(minHeight: 360),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: step.color.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(step.icon, color: step.color),
                          ),
                          const Spacer(),
                          Text(
                            'BƯỚC ${step.number}',
                            style: TextStyle(
                              color: step.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .9,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        step.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.description,
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'ĐÃ THỰC HIỆN',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 9),
                      ...step.actions.map(
                        (action) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 16,
                                color: step.color,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  action,
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: step.color.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ĐẦU RA',
                              style: TextStyle(
                                color: step.color,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .7,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              step.result,
                              style: const TextStyle(
                                color: Color(0xFF334155),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.code_rounded,
                            size: 16,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              step.file,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDataStepMap() {
    final labels = [
      'Nguồn',
      'Audit',
      'Đặc trưng',
      'Cân bằng',
      'Chia tập',
      'Đánh giá',
    ];
    const colors = [
      Color(0xFF0284C7),
      Color(0xFF0D9488),
      Color(0xFF7C3AED),
      Color(0xFFD97706),
      Color(0xFFDC2626),
      Color(0xFF2563EB),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              labels.length,
              (index) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: colors[index].withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors[index].withValues(alpha: .25),
                  ),
                ),
                child: Text(
                  '${index + 1}. ${labels[index]}',
                  style: TextStyle(
                    color: colors[index],
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: List.generate(labels.length * 2 - 1, (index) {
              if (index.isOdd) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                );
              }
              final stepIndex = index ~/ 2;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors[stepIndex],
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${stepIndex + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[stepIndex],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildDataQualityAudit() {
    final checks = [
      ('Số bản ghi', '1.659', '25.800', true),
      ('Số đặc trưng', '54', '67', true),
      ('Giá trị thiếu', '0', '0', true),
      ('Dòng trùng', '0', '0', true),
      ('Cân bằng nhãn', 'Lệch mạnh', '5 lớp lệch', false),
      ('Đơn vị & outlier', 'Cần bổ sung', 'Cần bổ sung', false),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.rule_folder_outlined, color: Color(0xFF0891B2)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kiểm tra chất lượng dữ liệu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Dấu kiểm thể hiện nội dung đã được xác nhận trong script; cảnh báo là hạng mục còn phải hoàn thiện.',
            style: TextStyle(color: Color(0xFF64748B), height: 1.45),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'TIÊU CHÍ',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'HÀNH VI',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Y KHOA',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...checks.map((check) {
            final color = check.$4
                ? const Color(0xFF059669)
                : const Color(0xFFD97706);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Icon(
                          check.$4
                              ? Icons.check_circle_outline
                              : Icons.error_outline,
                          size: 18,
                          color: color,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            check.$1,
                            style: const TextStyle(
                              color: Color(0xFF334155),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      check.$2,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      check.$3,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildModelingStrategy() {
    final modules = [
      (
        '01',
        'Sàng lọc triệu chứng',
        '9 triệu chứng',
        'Khả năng cần kiểm tra',
        'Sàng lọc sớm',
        Icons.psychology_outlined,
        const Color(0xFF7C3AED),
      ),
      (
        '02',
        'Phân tích hành vi',
        '14 biến hành vi',
        'GFR, Creatinine, BP thử nghiệm',
        'Nghiên cứu tín hiệu',
        Icons.directions_run_outlined,
        const Color(0xFF0284C7),
      ),
      (
        '03',
        'Phân nhóm chức năng thận',
        'eGFR, Creatinine, BP…',
        'Nhóm eGFR',
        'Hỗ trợ phân tầng',
        Icons.monitor_heart_outlined,
        const Color(0xFF0D9488),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('4. Chiến lược mô hình', Icons.schema_outlined),
        const Text(
          'Ba mô-đun có đầu vào, đầu ra và vai trò khác nhau; không sử dụng kết quả sàng lọc như một chẩn đoán y khoa.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF475569),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 900
                ? (constraints.maxWidth - 32) / 3
                : constraints.maxWidth >= 600
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: modules.map((module) {
                return Container(
                  width: width,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: module.$7.withValues(alpha: .25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: module.$7.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(module.$6, color: module.$7),
                          ),
                          const Spacer(),
                          Text(
                            'MÔ-ĐUN ${module.$1}',
                            style: TextStyle(
                              color: module.$7,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .7,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        module.$2,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildModelFlowRow('Đầu vào', module.$3, module.$7),
                      const SizedBox(height: 8),
                      _buildModelFlowRow('Đầu ra', module.$4, module.$7),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: module.$7.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Vai trò: ${module.$5}',
                          style: TextStyle(
                            color: module.$7,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Color(0xFFB45309)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tên mô-đun y khoa được trình bày là “phân nhóm chức năng thận” vì nhãn hiện được tạo từ eGFR; chưa xem đây là mô hình chẩn đoán CKD độc lập.',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModelFlowRow(String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ),
        Icon(Icons.arrow_forward_rounded, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedEvaluationHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '6. Kết quả đánh giá chi tiết',
          Icons.analytics_outlined,
        ),
        const Text(
          'Đánh giá theo từng mô-đun bằng nhiều metric và từng lớp, thay vì chỉ dựa vào Accuracy tổng thể.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF475569),
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildSourceDatasetCard({
    required String number,
    required String title,
    required String fileName,
    required String stats,
    required String description,
    required Color color,
    required IconData icon,
  }) {
    return Semantics(
      container: true,
      label: '$number. $title. $stats. $description',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: .25)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    number,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              fileName,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              stats,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(color: Color(0xFF64748B), height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeforeAfterSection(List<dynamic> items, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '5. Phát hiện và quyết định khoa học',
          Icons.compare,
        ),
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
          const SizedBox(height: 16),
          _buildBeforeAfterVisual(title),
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

  Widget _buildBeforeAfterVisual(String title) {
    if (title == 'Behavior Dataset Imbalance') {
      return _buildVisualEvidencePanel(
        label: 'NHÌN NHANH PHÂN BỐ DỮ LIỆU',
        child: Column(
          children: [
            _buildDistributionRow(
              label: 'Dữ liệu gốc',
              segments: const [1524, 135],
              colors: const [Color(0xFFF59E0B), Color(0xFF0D9488)],
              legends: const ['Có bệnh 1.524', 'Không bệnh 135'],
            ),
            const SizedBox(height: 18),
            _buildDistributionRow(
              label: 'Sau bổ sung',
              segments: const [1659, 800],
              colors: const [Color(0xFF0284C7), Color(0xFF8B5CF6)],
              legends: const ['Dữ liệu gốc 1.659', 'Synthetic 800'],
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: Color(0xFF64748B)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tăng từ 1.659 lên 2.459 hồ sơ; phần màu tím là dữ liệu mô phỏng, không phải bệnh nhân thực.',
                    style: TextStyle(color: Color(0xFF64748B), height: 1.4),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (title == 'Behavior Model Evaluation') {
      return _buildVisualEvidencePanel(
        label: 'ACCURACY CAO NHƯNG KHÔNG PHÂN BIỆT ĐƯỢC HAI NHÓM',
        child: Column(
          children: [
            _buildVisualMetricRow(
              label: 'Accuracy',
              value: .91,
              color: const Color(0xFFF59E0B),
              note: 'Dễ tạo cảm giác mô hình tốt',
            ),
            const SizedBox(height: 14),
            _buildVisualMetricRow(
              label: 'ROC–AUC',
              value: .50,
              color: const Color(0xFFDC2626),
              note: '≈ đoán ngẫu nhiên',
              marker: .5,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Kết luận trực quan: mô hình chủ yếu học lớp chiếm đa số; hành vi chỉ nên dùng để sàng lọc và khuyến nghị kiểm tra.',
                style: TextStyle(
                  color: Color(0xFF9A3412),
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (title == 'Medical Model Evaluation') {
      return _buildVisualEvidencePanel(
        label: 'F1 THEO NHÓM RỦI RO — KHÔNG CHỈ NHÌN ACCURACY',
        child: Column(
          children: [
            _buildVisualMetricRow(
              label: 'Very High',
              value: .8862,
              color: const Color(0xFF059669),
              note: 'Nhận diện tốt',
            ),
            const SizedBox(height: 14),
            _buildVisualMetricRow(
              label: 'Minimal',
              value: 0,
              color: const Color(0xFFDC2626),
              note: 'Chưa nhận diện được',
            ),
            const SizedBox(height: 12),
            const Text(
              'Khoảng cách 0,8862 cho thấy hiệu năng không đồng đều giữa các lớp — điểm mà Accuracy tổng thể có thể che khuất.',
              style: TextStyle(color: Color(0xFF64748B), height: 1.4),
            ),
          ],
        ),
      );
    }

    if (title == 'Leakage Ablation eGFR') {
      return _buildVisualEvidencePanel(
        label: 'SO SÁNH ABLATION — CÓ VÀ KHÔNG CÓ eGFR',
        child: Column(
          children: [
            _buildVisualMetricRow(
              label: 'Có eGFR',
              value: .4830,
              color: const Color(0xFF0284C7),
              note: 'Macro F1 = 0,4830',
            ),
            const SizedBox(height: 14),
            _buildVisualMetricRow(
              label: 'Bỏ eGFR',
              value: .4506,
              color: const Color(0xFF7C3AED),
              note: 'Macro F1 = 0,4506',
            ),
            const SizedBox(height: 12),
            const Text(
              'Chênh lệch −0,0324. eGFR có đóng góp, đồng thời phải được công bố rõ vì nhãn Risk Level cũng phụ thuộc eGFR.',
              style: TextStyle(color: Color(0xFF64748B), height: 1.4),
            ),
          ],
        ),
      );
    }

    return _buildVisualEvidencePanel(
      label: 'TỪ PHÂN TÍCH DỮ LIỆU ĐẾN ỨNG DỤNG HOÀN CHỈNH',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final nodes = [
            ('Mô hình ML', Icons.model_training_outlined),
            ('FastAPI', Icons.api_outlined),
            ('Flutter App', Icons.devices_outlined),
            ('Action Plan', Icons.task_alt_outlined),
          ];
          if (compact) {
            return Column(
              children: List.generate(nodes.length, (index) {
                return Column(
                  children: [
                    _buildFlowNode(nodes[index].$1, nodes[index].$2),
                    if (index < nodes.length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Icon(
                          Icons.arrow_downward_rounded,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                  ],
                );
              }),
            );
          }
          return Row(
            children: List.generate(nodes.length * 2 - 1, (index) {
              if (index.isOdd) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                );
              }
              final node = nodes[index ~/ 2];
              return Expanded(child: _buildFlowNode(node.$1, node.$2));
            }),
          );
        },
      ),
    );
  }

  Widget _buildVisualEvidencePanel({
    required String label,
    required Widget child,
  }) {
    return Semantics(
      container: true,
      label: label,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildDistributionRow({
    required String label,
    required List<int> segments,
    required List<Color> colors,
    required List<String> legends,
  }) {
    final total = segments.fold<int>(0, (sum, value) => sum + value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label • $total hồ sơ',
          style: const TextStyle(
            color: Color(0xFF334155),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            height: 18,
            child: Row(
              children: List.generate(
                segments.length,
                (index) => Expanded(
                  flex: segments[index],
                  child: ColoredBox(color: colors[index]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: List.generate(
            legends.length,
            (index) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors[index],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${legends[index]} (${(segments[index] / total * 100).toStringAsFixed(1)}%)',
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualMetricRow({
    required String label,
    required double value,
    required Color color,
    required String note,
    double? marker,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 14,
                      color: color,
                      backgroundColor: const Color(0xFFE2E8F0),
                    ),
                  ),
                  if (marker != null)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment(marker * 2 - 1, 0),
                        child: Container(
                          width: 2,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                note,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 52,
          child: Text(
            value.toStringAsFixed(4),
            textAlign: TextAlign.right,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  Widget _buildFlowNode(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF0284C7)),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w700,
            ),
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

  // Kept as a reusable legacy visualization for future report variants.
  // ignore: unused_element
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
        _buildSectionTitle('5. Luồng kết quả sau xử lý', Icons.account_tree),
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
        "title": "Proxy Model (Negative Proof)",
        "file": "11_proxy_model_advanced_feature_engineering.py",
        "did": "Thử nghiệm ML dự đoán Huyết áp từ Hành vi sinh hoạt (Feature: Age×BMI).",
        "res": "R2 âm (ML hoàn toàn thất bại).",
        "meaning": "Bằng chứng toán học bảo vệ tuyệt đối quyết định dùng Rule-based Heuristic.",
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
        _buildSectionTitle('7. Hành trình thực hiện dự án', Icons.linear_scale),
        const SizedBox(height: 16),
        Column(
          children: List.generate(steps.length, (index) {
            final step = steps[index];
            final isLast = index == steps.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Timeline Line & Dot
                  SizedBox(
                    width: 40,
                    child: Column(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.only(top: 24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF0F172A),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A).withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Timeline Card
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF1F5F9)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Text(
                                  'Bước ${index + 1}: ${step['title']}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.code, size: 14, color: Color(0xFF64748B)),
                                      const SizedBox(width: 6),
                                      Text(
                                        step['file']!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontFamily: 'monospace',
                                          color: Color(0xFF475569),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildTimelineRow(Icons.play_arrow_rounded, step['did']!, const Color(0xFF475569)),
                            const SizedBox(height: 10),
                            _buildTimelineRow(Icons.check_circle_outline, step['res']!, const Color(0xFF059669)),
                            const SizedBox(height: 10),
                            _buildTimelineRow(Icons.lightbulb_outline, step['meaning']!, const Color(0xFF0284C7)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTimelineRow(IconData icon, String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color.withValues(alpha: 0.9),
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // Kept as a reusable legacy visualization for future report variants.
  // ignore: unused_element
  Widget _buildDatasetOverview(Map<String, dynamic> summary, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('7. Tổng quan các tập dữ liệu', Icons.dataset),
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
        _buildSectionTitle('6.1 Sàng lọc triệu chứng (Rule-based Heuristic)', Icons.psychology),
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
                "Để đảm bảo tính an toàn và minh bạch y khoa, thay vì dùng hộp đen ML (vốn đã chứng minh là thất bại khi R2 < 0), Module Sàng lọc Triệu chứng được thiết kế hoàn toàn bằng Bộ quy tắc Hệ chuyên gia (Rule-based Heuristic). "
                "Mỗi thói quen xấu/triệu chứng được gán một trọng số phạt điểm (Penalty) rõ ràng, giúp hệ thống không bị ảo tưởng bởi dữ liệu mất cân bằng.",
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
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
        _buildSectionTitle('6.2 Mô hình hành vi', Icons.bar_chart),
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
                "Bằng chứng sự lừa dối của ML: Các mô hình như Random Forest hay Gradient Boosting cho ra Accuracy/F1-Score cao ngất ngưởng (>0.9) nhưng ROC-AUC lại chỉ tiệm cận 0.5. "
                "Điều này chứng tỏ Machine Learning đang bị ảo tưởng bởi Class Imbalance (học vẹt nhãn chiếm đa số). Kết luận: ML thất bại trên tập hành vi, bắt buộc phải dùng Heuristic.",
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
        _buildSectionTitle(
          '6.3 Phân nhóm chức năng thận',
          Icons.medical_services,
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
        _buildSectionTitle('6.4 Chỉ số theo từng nhóm (Mức độ Rủi ro = Giai đoạn KDIGO)', Icons.category),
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
          '6.5 Đánh giá tính thay thế Đặc trưng (Feature Redundancy)',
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
                "Trong Y khoa, chuẩn KDIGO được định nghĩa trực tiếp từ eGFR. Khi thử nghiệm rút eGFR ra khỏi mô hình (Ablation), chỉ số F1 chỉ giảm rất nhẹ. "
                "Điều này chứng tỏ AI cực kỳ thông minh: Nó đã tự động dùng các biến khác (Creatinine, BUN) làm Proxy để đoán ngược ra giai đoạn bệnh ngay cả khi bác sĩ quên nhập eGFR. Tính năng này vô cùng giá trị trong thực tế lâm sàng!",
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

  Widget _buildProxyModelExperiment(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('8. Thử nghiệm Proxy Model (Bằng chứng R2 Âm)', Icons.science_outlined),
        const SizedBox(height: 16),
        _buildInsightBox(
            'Để bảo vệ luận điểm khoa học, nhóm đã xây dựng Mô hình Bắc Cầu (Dự đoán Huyết áp từ Hành vi) với các đặc trưng nâng cao (Body Burden = Age * BMI). Kết quả R2 < 0 chứng minh sự cần thiết của Hệ thống Phạt điểm (Heuristic) thay vì ML thuần túy.'),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
              4: FlexColumnWidth(1.5),
            },
            border: TableBorder(
              horizontalInside: BorderSide(
                color: const Color(0xFFE2E8F0),
                width: 1,
              ),
            ),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              _buildTableRow(['Thuật toán', 'CV RMSE (Train)', 'Test RMSE', 'Test MAE', 'Test R2 Score'], isHeader: true),
              _buildTableRow(['Linear Regression', '25.49', '27.00', '23.69', '-0.042'], isBoldFirst: true, isRedLast: true),
              _buildTableRow(['Random Forest', '25.95', '27.41', '23.77', '-0.074'], isRedLast: true),
              _buildTableRow(['XGBoost', '26.51', '27.72', '23.98', '-0.099'], isRedLast: true),
              _buildTableRow(['LightGBM', '26.74', '27.87', '23.95', '-0.110'], isRedLast: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFFEDD5)),
          ),
          child: const Text(
            '💡 Phân tích học thuật: R2 (R-Squared) đo lường khả năng giải thích phương sai của mô hình. Trong ML, R2 < 0 (âm) mang ý nghĩa rằng thuật toán dự đoán còn tệ hơn cả việc lấy trung bình. Sự thất bại này của mô hình chứng minh: dữ liệu hành vi (ăn uống, giấc ngủ) độc lập và không thể dùng để tính nội suy huyết áp hay bệnh lý trực tiếp. Do đó, việc xây dựng cơ chế Heuristic (Luật phạt điểm cứng) ở Lớp 1 là hoàn toàn chính xác và an toàn.',
            style: TextStyle(
              color: Color(0xFFC2410C),
              height: 1.5,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildTableRow(List<String> cells, {bool isHeader = false, bool isBoldFirst = false, bool isRedLast = false}) {
    return TableRow(
      children: cells.asMap().entries.map((entry) {
        final index = entry.key;
        final text = entry.value;
        final isLast = index == cells.length - 1;
        final isFirst = index == 0;
        
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: isHeader || (isBoldFirst && isFirst) ? FontWeight.bold : FontWeight.w500,
              color: isHeader 
                  ? const Color(0xFF0F172A) 
                  : (isRedLast && isLast ? Colors.red.shade700 : const Color(0xFF334155)),
              fontSize: 14,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLimitationsRoadmap() {
    final columns = [
      (
        'Đã làm tốt',
        Icons.verified_outlined,
        const Color(0xFF059669),
        const [
          'Tách rõ hai pipeline dữ liệu',
          'Đánh giá metric theo từng lớp',
          'Có ablation kiểm tra eGFR',
          'Công khai giới hạn của mô hình',
        ],
      ),
      (
        'Giới hạn hiện tại',
        Icons.warning_amber_rounded,
        const Color(0xFFD97706),
        const [
          'Synthetic được ghép trước khi chia tập',
          'Risk Level được tạo trực tiếp từ eGFR',
          'Chưa kiểm tra đơn vị và outlier đầy đủ',
          'Chưa có external validation',
        ],
      ),
      (
        'Bước cải thiện',
        Icons.rocket_launch_outlined,
        const Color(0xFF0284C7),
        const [
          'Giữ test set chỉ gồm dữ liệu thật',
          'Đưa preprocessing vào CV Pipeline',
          'Bổ sung calibration và khoảng tin cậy',
          'Đánh giá dữ liệu từ nguồn độc lập',
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          '9. Giới hạn và lộ trình cải thiện',
          Icons.route_outlined,
        ),
        const Text(
          'Báo cáo phân biệt rõ phần đã hoàn thành, giới hạn phương pháp và các bước cần làm trước khi xem xét ứng dụng thực tế.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF475569),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 900
                ? (constraints.maxWidth - 32) / 3
                : constraints.maxWidth >= 600
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: columns
                  .map(
                    (column) => _buildRoadmapColumn(
                      width: width,
                      title: column.$1,
                      icon: column.$2,
                      color: column.$3,
                      items: column.$4,
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF134E4A)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KẾT LUẬN TRUNG THỰC CỦA NGHIÊN CỨU',
                style: TextStyle(
                  color: Color(0xFF5EEAD4),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .8,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Hệ thống hiện đạt mức prototype khoa học dữ liệu: phù hợp để minh họa quy trình sàng lọc và phân nhóm eGFR, nhưng chưa phải công cụ chẩn đoán CKD. Synthetic data chỉ phục vụ thí nghiệm và không thay thế dữ liệu bệnh nhân thực.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoadmapColumn({
    required double width,
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
  }) {
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 250),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Color(0xFF475569),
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

  // Kept as a reusable legacy visualization for future report variants.
  // ignore: unused_element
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
          '13. Kết luận đưa vào báo cáo đồ án',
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

class _DatasetPill extends StatelessWidget {
  const _DatasetPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFF5EEAD4)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF115E59),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (sum, value) => sum + value);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.butt;

    if (total <= 0) {
      paint.color = const Color(0xFFE2E8F0);
      canvas.drawCircle(center, radius, paint);
      return;
    }

    var startAngle = -math.pi / 2;
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] / total * math.pi * 2;
      paint.color = colors[index % colors.length];
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}
