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

  const TopNavBar({
    super.key,
    this.title = 'CKD Risk AI',
    this.subtitle,
    this.flowLabel,
    this.flowIcon = Icons.route_rounded,
    this.showBack = false,
    this.showHome = false,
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

  Widget _buildStatusPill(String text, IconData icon) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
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

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 900;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isEn = localeProvider.isEnglish;
    final effectiveFlowLabel =
        flowLabel ??
        (isEn ? 'Behavior + clinical flow' : 'Quy trình lâm sàng + hành vi');

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showHome) ...[
          _buildNavButton(
            tooltip: isEn ? 'Back to home' : 'Về màn hình chính',
            icon: Icons.home_rounded,
            onPressed: () => _goHome(context),
          ),
          const SizedBox(width: 10),
        ],
        if (isDesktop) ...[
          _buildStatusPill(effectiveFlowLabel, flowIcon),
          const SizedBox(width: 12),
          _buildStatusPill(
            isEn ? 'Explainable AI' : 'AI diễn giải',
            Icons.insights_rounded,
          ),
          const SizedBox(width: 16),
        ],
        _buildLanguageButton(localeProvider, isEn),
      ],
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _buildBrand(context, isEn, isDesktop)),
              const SizedBox(width: 10),
              actions,
            ],
          ),
          const SizedBox(height: 12),
          _buildStatusPill(effectiveFlowLabel, flowIcon),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildBrand(context, isEn, isDesktop)),
        const SizedBox(width: 16),
        actions,
      ],
    );
  }
}
