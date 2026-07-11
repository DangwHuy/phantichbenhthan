import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';
import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';

class FinalJourneySummaryScreen extends StatelessWidget {
  final Map<String, dynamic> workflowContext;
  final Map<String, dynamic>? actionPlan;
  final String riskLevel;
  final List<dynamic>? shapData;

  const FinalJourneySummaryScreen({
    super.key,
    required this.workflowContext,
    required this.riskLevel,
    this.actionPlan,
    this.shapData,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 850;
    final steps = (workflowContext['steps_completed'] as List?) ?? const [];
    final outputs = (workflowContext['model_outputs'] as List?) ?? const [];
    final behavior = (workflowContext['behavior_input'] as Map?) ?? const {};
    final symptoms = (workflowContext['symptom_input'] as Map?) ?? const {};
    final symptomScreening =
        (workflowContext['symptom_screening'] as Map?) ?? const {};
    final medical = (workflowContext['medical_input'] as Map?) ?? const {};
    final estimates =
        (workflowContext['inferred_medical_estimates'] as Map?) ?? const {};
    final xaiItems = shapData ?? const [];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          const MeshGradientBg(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Container(
                  margin: EdgeInsets.all(isDesktop ? 24 : 14),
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
                    padding: EdgeInsets.all(isDesktop ? 32 : 18),
                    children: [
                      TopNavBar(
                        title: isEn
                            ? 'Final Screening Journey'
                            : 'Tổng hợp hành trình sàng lọc',
                        subtitle: isEn
                            ? 'Everything collected from behavior, symptoms, clinical diagnosis, XAI and action plan'
                            : 'Tổng hợp dữ liệu từ hành vi, triệu chứng, chẩn đoán lâm sàng, XAI và kế hoạch',
                        flowLabel: isEn
                            ? 'Complete workflow summary'
                            : 'Tổng hợp toàn bộ quy trình',
                        flowIcon: Icons.route_outlined,
                        showBack: true,
                        showHome: true,
                        currentStep: 5,
                      ),
                      const SizedBox(height: 22),
                      _FinalRiskCard(riskLevel: riskLevel, isEn: isEn),
                      const SizedBox(height: 22),
                      _WorkflowTimeline(steps: steps, isEn: isEn),
                      const SizedBox(height: 22),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _DataSection(
                                title: isEn
                                    ? 'Lifestyle screening'
                                    : 'Tầm soát hành vi',
                                icon: Icons.monitor_heart_outlined,
                                rows: _behaviorRows(behavior, estimates, isEn),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _DataSection(
                                title: isEn
                                    ? 'Symptom screening'
                                    : 'Tầm soát triệu chứng',
                                icon: Icons.psychology_alt_outlined,
                                rows: _symptomRows(
                                  symptoms,
                                  symptomScreening,
                                  isEn,
                                ),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _DataSection(
                          title: isEn
                              ? 'Lifestyle screening'
                              : 'Tầm soát hành vi',
                          icon: Icons.monitor_heart_outlined,
                          rows: _behaviorRows(behavior, estimates, isEn),
                        ),
                        const SizedBox(height: 16),
                        _DataSection(
                          title: isEn
                              ? 'Symptom screening'
                              : 'Tầm soát triệu chứng',
                          icon: Icons.psychology_alt_outlined,
                          rows: _symptomRows(symptoms, symptomScreening, isEn),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _DataSection(
                        title: isEn
                            ? 'Clinical assessment'
                            : 'Đánh giá lâm sàng',
                        icon: Icons.science_outlined,
                        rows: _medicalRows(medical, outputs, isEn),
                      ),
                      const SizedBox(height: 16),
                      _XaiSummary(items: xaiItems, isEn: isEn),
                      const SizedBox(height: 16),
                      _ActionPlanSummary(plan: actionPlan, isEn: isEn),
                      const SizedBox(height: 16),
                      _Disclaimer(isEn: isEn),
                      const SizedBox(height: 28),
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

  List<_SummaryRow> _behaviorRows(Map behavior, Map estimates, bool isEn) {
    return [
      _SummaryRow('Age', '${behavior['age'] ?? '--'}'),
      _SummaryRow('BMI', '${behavior['bmi'] ?? '--'}'),
      _SummaryRow(isEn ? 'Sleep' : 'Giấc ngủ', '${behavior['sleep'] ?? '--'}'),
      _SummaryRow(isEn ? 'Diet' : 'Ăn uống', '${behavior['diet'] ?? '--'}'),
      _SummaryRow(
        isEn ? 'Estimated eGFR' : 'eGFR ước tính',
        '${estimates['eGFR'] ?? '--'}',
      ),
      _SummaryRow(
        isEn ? 'Estimated creatinine' : 'Creatinine ước tính',
        '${estimates['Creatinine'] ?? '--'}',
      ),
    ];
  }

  List<_SummaryRow> _symptomRows(Map symptoms, Map screening, bool isEn) {
    final active = symptoms.entries
        .where((entry) => entry.value == 1)
        .map((entry) => entry.key.toString())
        .take(6)
        .join(', ');
    return [
      _SummaryRow(
        isEn ? 'Method' : 'Phương pháp',
        '${screening['method'] ?? '--'}',
      ),
      _SummaryRow(
        isEn ? 'Symptom risk' : 'Rủi ro triệu chứng',
        '${screening['risk_label'] ?? '--'}',
      ),
      _SummaryRow(
        isEn ? 'Hybrid score' : 'Điểm hybrid',
        _fmt(screening['hybrid_score']),
      ),
      _SummaryRow(
        isEn ? 'ML probability' : 'Xác suất ML',
        _fmt(screening['ml_probability']),
      ),
      _SummaryRow(
        isEn ? 'Active symptoms' : 'Triệu chứng đã chọn',
        active.isEmpty ? '--' : active,
      ),
    ];
  }

  List<_SummaryRow> _medicalRows(Map medical, List outputs, bool isEn) {
    final lastMedical = outputs.reversed.cast<dynamic>().firstWhere(
      (item) => item is Map && item['step'] == 'medical',
      orElse: () => null,
    );
    final risk = lastMedical is Map ? lastMedical['risk_label'] : '--';
    return [
      _SummaryRow('eGFR', '${medical['egfr'] ?? '--'}'),
      _SummaryRow('Creatinine', '${medical['creatinine'] ?? '--'}'),
      _SummaryRow('Systolic BP', '${medical['systolic_bp'] ?? '--'}'),
      _SummaryRow('BMI', _fmt(medical['bmi'])),
      _SummaryRow(isEn ? 'Clinical risk' : 'Rủi ro lâm sàng', '$risk'),
    ];
  }

  static String _fmt(dynamic value) {
    if (value is num) return value.toStringAsFixed(2);
    return value?.toString() ?? '--';
  }
}

class _FinalRiskCard extends StatelessWidget {
  final String riskLevel;
  final bool isEn;

  const _FinalRiskCard({required this.riskLevel, required this.isEn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA5F3FC)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF0891B2).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.verified_outlined,
              color: Color(0xFF0891B2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn ? 'Final assessed risk' : 'Mức rủi ro tổng hợp',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  riskLevel.isEmpty ? '--' : riskLevel,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkflowTimeline extends StatelessWidget {
  final List steps;
  final bool isEn;

  const _WorkflowTimeline({required this.steps, required this.isEn});

  @override
  Widget build(BuildContext context) {
    final flow = [
      (
        'behavior',
        isEn ? 'Lifestyle' : 'Hành vi',
        Icons.monitor_heart_outlined,
      ),
      (
        'symptoms',
        isEn ? 'Symptoms' : 'Triệu chứng',
        Icons.psychology_outlined,
      ),
      ('medical', isEn ? 'Clinical' : 'Lâm sàng', Icons.science_outlined),
      ('action_plan', isEn ? 'Plan' : 'Kế hoạch', Icons.favorite_outline),
      ('summary', isEn ? 'Summary' : 'Tổng hợp', Icons.flag_outlined),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: flow.map((item) {
          final done =
              item.$1 == 'summary' ||
              steps.contains(item.$1) ||
              (item.$1 == 'action_plan' && steps.contains('medical'));
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: done ? const Color(0xFFE6FFFB) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: done ? const Color(0xFF67E8F9) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  done ? Icons.check_circle : item.$3,
                  size: 18,
                  color: done
                      ? const Color(0xFF0891B2)
                      : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 8),
                Text(
                  item.$2,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: done
                        ? const Color(0xFF164E63)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DataSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_SummaryRow> rows;

  const _DataSection({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF0891B2)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...rows.map((row) => _InfoRow(row: row)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final _SummaryRow row;

  const _InfoRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              row.label,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.value,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _XaiSummary extends StatelessWidget {
  final List<dynamic> items;
  final bool isEn;

  const _XaiSummary({required this.items, required this.isEn});

  @override
  Widget build(BuildContext context) {
    final top = items.take(5).toList();
    return _DataSection(
      title: isEn ? 'XAI explanation' : 'Giải thích XAI',
      icon: Icons.analytics_outlined,
      rows: top.isEmpty
          ? [
              _SummaryRow(
                isEn ? 'Status' : 'Trạng thái',
                isEn
                    ? 'No XAI factors were provided.'
                    : 'Chưa có yếu tố XAI được truyền sang.',
              ),
            ]
          : top.map((item) {
              final map = item as Map;
              final feature = map['feature']?.toString() ?? '--';
              final value = map['value']?.toString() ?? '--';
              final impact = FinalJourneySummaryScreen._fmt(map['impact']);
              return _SummaryRow(feature, '$value | impact $impact');
            }).toList(),
    );
  }
}

class _ActionPlanSummary extends StatelessWidget {
  final Map<String, dynamic>? plan;
  final bool isEn;

  const _ActionPlanSummary({required this.plan, required this.isEn});

  @override
  Widget build(BuildContext context) {
    final data = plan ?? const {};
    final rows = <_SummaryRow>[
      _SummaryRow(isEn ? 'Next 7 days' : 'Trong 7 ngày', _join(data['7_days'])),
      _SummaryRow(
        isEn ? 'Next 30 days' : 'Trong 30 ngày',
        _join(data['30_days']),
      ),
      _SummaryRow(
        isEn ? 'Recommended tests' : 'Xét nghiệm đề xuất',
        _join(data['recommended_tests']),
      ),
      _SummaryRow(
        isEn ? 'When to see a doctor' : 'Khi cần gặp bác sĩ',
        data['when_to_see_doctor']?.toString() ?? '--',
      ),
    ];
    return _DataSection(
      title: isEn ? 'Personalized action plan' : 'Kế hoạch hành động',
      icon: Icons.favorite_outline,
      rows: rows,
    );
  }

  String _join(dynamic value) {
    if (value is List && value.isNotEmpty) {
      return value.map((item) => item.toString()).join('; ');
    }
    return '--';
  }
}

class _Disclaimer extends StatelessWidget {
  final bool isEn;

  const _Disclaimer({required this.isEn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Text(
        isEn
            ? 'This summary is for screening and education only. It does not replace a clinician or laboratory diagnosis.'
            : 'Bản tổng hợp này chỉ phục vụ sàng lọc và giáo dục sức khỏe, không thay thế chẩn đoán của bác sĩ hoặc kết quả xét nghiệm.',
        style: const TextStyle(
          height: 1.45,
          color: Color(0xFF92400E),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SummaryRow {
  final String label;
  final String value;

  const _SummaryRow(this.label, this.value);
}
