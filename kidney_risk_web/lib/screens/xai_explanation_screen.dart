import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';

class XaiExplanationScreen extends StatelessWidget {
  final String riskLevel;
  final List<dynamic>? shapData;
  final int? journeyStep;

  const XaiExplanationScreen({
    super.key,
    this.riskLevel = 'Waiting for a prediction',
    this.shapData,
    this.journeyStep,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 800;
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    final items = shapData ?? [];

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
                      constraints: const BoxConstraints(maxWidth: 960),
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
                            title: isEn ? 'XAI Explanation' : 'Giải thích XAI',
                            subtitle: isEn
                                ? 'Optional explanation: inspect which factors moved the model output'
                                : 'Giải thích tùy chọn: xem yếu tố nào tác động đến kết quả mô hình',
                            flowLabel: isEn ? 'Explainable AI' : 'AI diễn giải',
                            flowIcon: Icons.analytics_outlined,
                            showBack: true,
                            showHome: true,
                            currentStep: journeyStep,
                          ),
                          const SizedBox(height: 28),
                          _RiskSummary(riskLevel: riskLevel),
                          const SizedBox(height: 28),
                          Text(
                            isEn ? 'Feature impact' : 'Tác động của yếu tố',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Red factors increase the selected risk outcome. Green factors move the result toward a safer outcome.'
                                : 'Các yếu tố màu đỏ làm tăng rủi ro. Các yếu tố màu xanh lá cây giúp cải thiện kết quả an toàn hơn.',
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (items.isNotEmpty)
                            ...items.map((item) {
                              final map = item as Map<String, dynamic>;
                              return _buildShapBar(
                                map['feature']?.toString() ?? '',
                                map['value']?.toString() ?? '',
                                (map['impact'] as num?)?.toDouble() ?? 0,
                                map['is_positive_risk'] == true,
                              );
                            })
                          else
                            const _EmptyXaiState(),
                          const SizedBox(height: 20),
                          const _InfoNote(),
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

  Widget _buildShapBar(
    String feature,
    String value,
    double impact,
    bool isPositiveRisk,
  ) {
    final barColor = isPositiveRisk
        ? const Color(0xFFDC2626)
        : const Color(0xFF059669);
    final bgColor = isPositiveRisk
        ? const Color(0xFFFFF1F2)
        : const Color(0xFFEFFDF7);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: barColor.withValues(alpha: 0.18)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = (constraints.maxWidth * 0.46 * impact).clamp(
            24.0,
            constraints.maxWidth * 0.46,
          );
          return Row(
            children: [
              SizedBox(
                width: 210,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feature,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Row(
                  children: [
                    if (!isPositiveRisk) ...[
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            height: 14,
                            width: barWidth,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      const _CenterAxis(),
                      const Expanded(child: SizedBox()),
                    ] else ...[
                      const Expanded(child: SizedBox()),
                      const _CenterAxis(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 14,
                            width: barWidth,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RiskSummary extends StatelessWidget {
  final String riskLevel;

  const _RiskSummary({required this.riskLevel});

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFE6FFFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA5F3FC)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF0891B2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.insights_rounded, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn ? 'Predicted risk' : 'Mức rủi ro dự đoán',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF164E63),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  riskLevel,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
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

class _CenterAxis extends StatelessWidget {
  const _CenterAxis();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFFCBD5E1),
    );
  }
}

class _EmptyXaiState extends StatelessWidget {
  const _EmptyXaiState();

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        isEn
            ? 'SHAP data is not available yet. Run a lifestyle or clinical prediction first.'
            : 'Dữ liệu SHAP chưa sẵn sàng. Vui lòng chạy dự đoán trước.',
        style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote();

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFF0891B2)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              isEn
                  ? 'This explanation is a transparency layer for the machine-learning model. It supports screening conversations but does not replace clinical diagnosis.'
                  : 'Lời giải thích này giúp minh bạch hóa mô hình AI. Hỗ trợ tham khảo trong quá trình chẩn đoán, không thay thế quyết định y khoa.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
