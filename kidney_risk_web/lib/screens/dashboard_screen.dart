import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

import '../widgets/glass_card.dart';
import '../widgets/mesh_gradient_bg.dart';
import '../widgets/top_nav_bar.dart';
import 'behavioral_form_screen.dart';
import 'medical_diagnosis_screen.dart';
import 'xai_explanation_screen.dart';
import 'data_science_dashboard_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;
    final isTablet = size.width > 700 && size.width <= 1024;
    final crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    final theme = Theme.of(context);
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
                      vertical: isDesktop ? 32 : 20,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TopNavBar(),
                      SizedBox(height: isDesktop ? 48 : 32),
                      _HeroSection(isDesktop: isDesktop, theme: theme),
                      const SizedBox(height: 28),
                      _InsightStrip(isDesktop: isDesktop),
                      const SizedBox(height: 28),
                      Builder(
                        builder: (context) {
                          final cards = [
                            GlassCard(
                              title: isEn
                                  ? 'Full Screening Workflow'
                                  : 'Tầm soát đa bước (Mới)',
                              subtitle: isEn
                                  ? 'Comprehensive risk estimation from behavior, symptoms, and clinical inputs.'
                                  : 'Ước tính rủi ro toàn diện từ hành vi, triệu chứng và dữ liệu lâm sàng.',
                              icon: Icons.monitor_heart_rounded,
                              iconBgColor: const Color(0xFFEFFDF7),
                              iconColor: const Color(0xFF059669),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const BehavioralFormScreen(),
                                  ),
                                );
                              },
                            ),
                            GlassCard(
                              title: isEn
                                  ? 'Clinical assessment'
                                  : 'Đánh giá lâm sàng',
                              subtitle: isEn
                                  ? 'Use actual eGFR, creatinine, blood pressure, age, sex, and BMI for a stronger result.'
                                  : 'Sử dụng eGFR, creatinine, huyết áp, tuổi, giới tính và BMI thực tế để có kết quả chính xác hơn.',
                              icon: Icons.science_rounded,
                              iconBgColor: const Color(0xFFE6FFFB),
                              iconColor: const Color(0xFF0891B2),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const MedicalDiagnosisScreen(),
                                  ),
                                );
                              },
                            ),
                            GlassCard(
                              title: isEn ? 'AI explanation' : 'AI giải thích',
                              subtitle: isEn
                                  ? 'Inspect which inputs push the model toward higher or lower CKD risk.'
                                  : 'Xem chi tiết các chỉ số tác động đến mô hình làm tăng hoặc giảm rủi ro CKD.',
                              icon: Icons.insights_rounded,
                              iconBgColor: const Color(0xFFEFF6FF),
                              iconColor: const Color(0xFF2563EB),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const XaiExplanationScreen(),
                                  ),
                                );
                              },
                            ),
                            GlassCard(
                              title: isEn
                                  ? 'Data Science Report'
                                  : 'Báo cáo Data Science',
                              subtitle: isEn
                                  ? 'View model metrics, data summary, and research findings.'
                                  : 'Xem chỉ số mô hình, dữ liệu và kết quả nghiên cứu.',
                              icon: Icons.science_outlined,
                              iconBgColor: const Color(0xFFF3E8FF),
                              iconColor: const Color(0xFF9333EA),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const DataScienceDashboardScreen(),
                                  ),
                                );
                              },
                            ),
                          ];

                          if (crossAxisCount == 1) {
                            return Column(
                              children: cards
                                  .map(
                                    (card) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 16,
                                      ),
                                      child: card,
                                    ),
                                  )
                                  .toList(),
                            );
                          }

                          return GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: isDesktop ? 1.18 : 1.04,
                            crossAxisSpacing: 18,
                            mainAxisSpacing: 18,
                            children: cards,
                          );
                        },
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
}

class _HeroSection extends StatelessWidget {
  final bool isDesktop;
  final ThemeData theme;

  const _HeroSection({required this.isDesktop, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 34 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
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
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _HeroCopy(theme: theme)),
                const SizedBox(width: 36),
                const _ClinicalSummaryPanel(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroCopy(theme: theme),
                const SizedBox(height: 24),
                const _ClinicalSummaryPanel(),
              ],
            ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  final ThemeData theme;

  const _HeroCopy({required this.theme});

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE6FFFB),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFA5F3FC)),
          ),
          child: Text(
            isEn
                ? 'CKD EarlySense Screening System'
                : 'Hệ thống sàng lọc CKD EarlySense',
            style: const TextStyle(
              color: Color(0xFF164E63),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isEn
              ? 'Early Kidney Risk Sceening for Youth'
              : 'Tầm soát nguy cơ bệnh thận sớm cho người trẻ',
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 16),
        Text(
          isEn
              ? 'A multi-step screening journey: Behavior -> Symptoms -> Clinical. This tool does not replace a doctor, but serves as an educational guide and early nudge.'
              : 'Hành trình sàng lọc: Hành vi -> Triệu chứng -> Lâm sàng. Công cụ này không thay thế bác sĩ, chỉ mang tính giáo dục và cảnh báo sớm.',
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _ClinicalSummaryPanel extends StatelessWidget {
  const _ClinicalSummaryPanel();

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    return Container(
      width: 340,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF164E63),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFF67E8F9),
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                isEn ? 'Demo readiness' : 'Sẵn sàng Demo',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SummaryMetric(
            label: isEn ? 'Model flow' : 'Luồng mô hình',
            value: isEn
                ? 'Behavior -> Symptoms -> Labs'
                : 'Hành vi -> Triệu chứng -> Xét nghiệm',
          ),
          _SummaryMetric(
            label: isEn ? 'Risk output' : 'Đầu ra rủi ro',
            value: isEn ? '5 CKD levels' : '5 mức độ CKD',
          ),
          _SummaryMetric(
            label: isEn ? 'Explainability' : 'Khả năng diễn giải',
            value: isEn ? 'SHAP impact chart' : 'Biểu đồ tác động SHAP',
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFBAE6FD),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightStrip extends StatelessWidget {
  final bool isDesktop;

  const _InsightStrip({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final isEn = Provider.of<LocaleProvider>(context).isEnglish;
    final items = [
      _InsightItem(
        icon: Icons.shield_outlined,
        label: isEn ? 'Screening only' : 'Chỉ tầm soát',
        value: isEn ? 'Not a medical diagnosis' : 'Không phải chẩn đoán',
      ),
      _InsightItem(
        icon: Icons.bloodtype_outlined,
        label: isEn ? 'Clinical inputs' : 'Dữ liệu lâm sàng',
        value: isEn ? 'eGFR, creatinine, BP' : 'eGFR, creatinine, HA',
      ),
      _InsightItem(
        icon: Icons.visibility_outlined,
        label: isEn ? 'Transparent AI' : 'AI minh bạch',
        value: isEn ? 'Top feature impacts' : 'Tác động chính',
      ),
    ];

    if (!isDesktop) {
      return Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: item,
              ),
            )
            .toList(),
      );
    }

    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: item,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _InsightItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InsightItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD7F3F8)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0891B2)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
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
