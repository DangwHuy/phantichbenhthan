import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';
import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';
import 'final_journey_summary_screen.dart';

class ActionPlanScreen extends StatefulWidget {
  final Map<String, dynamic> workflowContext;
  final List<dynamic>? shapData;

  const ActionPlanScreen({
    super.key,
    required this.workflowContext,
    this.shapData,
  });

  @override
  State<ActionPlanScreen> createState() => _ActionPlanScreenState();
}

class _ActionPlanScreenState extends State<ActionPlanScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _actionPlan;
  String _riskLevel = '';

  @override
  void initState() {
    super.initState();
    _fetchActionPlan();
  }

  Future<void> _fetchActionPlan() async {
    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;
    final lang = isEn ? 'en' : 'vi';
    try {
      final response = await http.post(
        Uri.parse(
          'http://127.0.0.1:8000/recommendations/action-plan?lang=$lang',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(widget.workflowContext),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _actionPlan = data['action_plan'];
          _riskLevel = data['risk_level'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Scaffold(
      body: Stack(
        children: [
          const MeshGradientBg(),
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildContent(context, isEn),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isEn) {
    return Center(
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
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TopNavBar(
                title: isEn
                    ? 'Personalized Action Plan'
                    : 'Kế hoạch hành động cá nhân',
                subtitle: isEn
                    ? 'Step 4: turn screening and clinical outputs into next actions'
                    : 'Bước 4: chuyển kết quả sàng lọc và lâm sàng thành hành động tiếp theo',
                flowLabel: isEn ? 'Plan + follow-up' : 'Kế hoạch + theo dõi',
                flowIcon: Icons.favorite_outline_rounded,
                showBack: true,
                showHome: true,
                currentStep: 4,
              ),
              const SizedBox(height: 24),
              _buildRiskCard(isEn),
              const SizedBox(height: 24),
              if (_actionPlan != null) ...[
                _buildSection(
                  isEn ? 'Next 7 Days' : 'Trong 7 ngày tới',
                  _actionPlan!['7_days'] as List<dynamic>,
                  Icons.calendar_today,
                  Colors.orange,
                ),
                _buildSection(
                  isEn ? 'Next 30 Days' : 'Trong 30 ngày tới',
                  _actionPlan!['30_days'] as List<dynamic>,
                  Icons.date_range,
                  Colors.blue,
                ),
                _buildTextSection(
                  isEn ? 'When to see a doctor' : 'Khi nào cần gặp bác sĩ',
                  _actionPlan!['when_to_see_doctor']?.toString() ?? '',
                  Icons.local_hospital,
                  Colors.red,
                ),
                _buildSection(
                  isEn ? 'Recommended Tests' : 'Các xét nghiệm đề xuất',
                  _actionPlan!['recommended_tests'] as List<dynamic>,
                  Icons.science,
                  Colors.teal,
                ),
                _buildSection(
                  isEn ? 'Lifestyle Advice' : 'Lời khuyên lối sống',
                  _actionPlan!['lifestyle_advice'] as List<dynamic>,
                  Icons.favorite,
                  Colors.pink,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF0891B2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FinalJourneySummaryScreen(
                            workflowContext: widget.workflowContext,
                            actionPlan: _actionPlan,
                            riskLevel: _riskLevel,
                            shapData: widget.shapData,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.route_outlined),
                    label: Text(
                      isEn
                          ? 'View Full Journey Summary'
                          : 'Xem tổng hợp hành trình',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiskCard(bool isEn) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD7F3F8)),
      ),
      child: Column(
        children: [
          Text(
            isEn ? 'Final Assessed Risk' : 'Mức rủi ro cuối cùng',
            style: const TextStyle(fontSize: 16, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 8),
          Text(
            _riskLevel,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isEn
                ? 'This is a screening result, not a medical diagnosis.'
                : 'Đây là kết quả sàng lọc, không phải chẩn đoán y khoa.',
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<dynamic> items,
    IconData icon,
    Color color,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color.withAlpha(200),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0, left: 36),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Text(
                      item.toString(),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF334155),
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

  Widget _buildTextSection(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color.withAlpha(200),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF334155),
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
