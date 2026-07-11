import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';

class TopNavBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? flowLabel;
  final IconData flowIcon;
  final bool showBack;
  final bool showHome;
  final int? currentStep;
  final int totalSteps;

  const TopNavBar({
    super.key,
    this.title = 'CKD Risk AI',
    this.subtitle,
    this.flowLabel,
    this.flowIcon = Icons.route_rounded,
    this.showBack = false,
    this.showHome = false,
    this.currentStep,
    this.totalSteps = 5,
  });

  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _buildStatusPill(BuildContext context, String text, IconData icon) {
    return Container(
      constraints: BoxConstraints(
        minHeight: 44,
        maxWidth: MediaQuery.of(context).size.width - 60,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE6FFFB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFA5F3FC)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0891B2)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF164E63),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF0891B2).withValues(alpha: 0.22),
              ),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF164E63)),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(LocaleProvider localeProvider, bool isEn) {
    return Tooltip(
      message: isEn ? 'Switch to Vietnamese' : 'Chuyển sang tiếng Anh',
      child: Material(
        color: Colors.white.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: localeProvider.toggleLocale,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF0891B2).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language_rounded,
                  size: 18,
                  color: Color(0xFF0891B2),
                ),
                const SizedBox(width: 6),
                Text(
                  isEn ? 'EN' : 'VI',
                  style: const TextStyle(
                    color: Color(0xFF0891B2),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand(BuildContext context, bool isEn, bool isDesktop) {
    final effectiveSubtitle =
        subtitle ??
        (isEn ? 'Kidney screening assistant' : 'Trợ lý tầm soát thận');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBack) ...[
          _buildNavButton(
            tooltip: isEn ? 'Back' : 'Quay lại',
            icon: Icons.arrow_back_ios_new_rounded,
            onPressed: () => _goBack(context),
          ),
          const SizedBox(width: 10),
        ],
        Container(
          width: isDesktop ? 48 : 44,
          height: isDesktop ? 48 : 44,
          decoration: BoxDecoration(
            color: const Color(0xFF0891B2),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0891B2).withValues(alpha: 0.20),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isDesktop ? 24 : 20,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                effectiveSubtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJourneyProgress(bool isEn, bool compact) {
    final step = (currentStep ?? 1).clamp(1, totalSteps).toInt();
    final labels = isEn
        ? const ['Lifestyle', 'Symptoms', 'Clinical', 'Plan', 'Summary']
        : const ['Lối sống', 'Triệu chứng', 'Lâm sàng', 'Kế hoạch', 'Tổng hợp'];
    final activeLabel = step <= labels.length ? labels[step - 1] : '';

    return Semantics(
      container: true,
      label: isEn
          ? 'Journey step $step of $totalSteps: $activeLabel'
          : 'Hành trình bước $step trên $totalSteps: $activeLabel',
      child: Container(
        width: compact ? double.infinity : 280,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFA5F3FC)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0891B2).withValues(alpha: .07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0891B2),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    isEn ? 'STEP $step/$totalSteps' : 'BƯỚC $step/$totalSteps',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    activeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: List.generate(totalSteps * 2 - 1, (index) {
                if (index.isOdd) {
                  final completedConnector = index ~/ 2 + 1 < step;
                  return Expanded(
                    child: Container(
                      height: 2,
                      color: completedConnector
                          ? const Color(0xFF0891B2)
                          : const Color(0xFFCBD5E1),
                    ),
                  );
                }
                final dotStep = index ~/ 2 + 1;
                final done = dotStep < step;
                final active = dotStep == step;
                return Container(
                  width: active ? 22 : 18,
                  height: active ? 22 : 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done || active
                        ? const Color(0xFF0891B2)
                        : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done || active
                          ? const Color(0xFF0891B2)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 11, color: Colors.white)
                      : Text(
                          '$dotStep',
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 900;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isEn = localeProvider.isEnglish;
    final effectiveFlowLabel =
        flowLabel ??
        (isEn ? 'Behavior + clinical flow' : 'Quy trình lâm sàng + hành vi');

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildBrand(context, isEn, isDesktop)),
              const SizedBox(width: 10),
              if (showHome)
                _buildNavButton(
                  tooltip: isEn ? 'Back to home' : 'Về màn hình chính',
                  icon: Icons.home_rounded,
                  onPressed: () => _goHome(context),
                ),
              if (showHome) const SizedBox(width: 10),
              _buildLanguageButton(localeProvider, isEn),
            ],
          ),
          const SizedBox(height: 12),
          if (currentStep != null) ...[
            _buildJourneyProgress(isEn, true),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (currentStep == null)
                _buildStatusPill(context, effectiveFlowLabel, flowIcon),
            ],
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildBrand(context, isEn, isDesktop)),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [
              if (showHome)
                _buildNavButton(
                  tooltip: isEn ? 'Back to home' : 'Về màn hình chính',
                  icon: Icons.home_rounded,
                  onPressed: () => _goHome(context),
                ),
              if (currentStep == null)
                _buildStatusPill(context, effectiveFlowLabel, flowIcon),
              if (currentStep != null) _buildJourneyProgress(isEn, false),
              _buildStatusPill(
                context,
                isEn ? 'Explainable AI' : 'AI diễn giải',
                Icons.insights_rounded,
              ),
              _buildLanguageButton(localeProvider, isEn),
            ],
          ),
        ),
      ],
    );
  }
}
