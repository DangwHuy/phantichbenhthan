import sys

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\xai_explanation_screen.dart', 'r', encoding='utf-8') as f:
    code = f.read()

# 1. Imports
if 'providers/locale_provider.dart' not in code:
    code = code.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport 'package:provider/provider.dart';\nimport '../providers/locale_provider.dart';")

# Add isEn to build
code = code.replace(
    "Widget build(BuildContext context) {\n    final size = MediaQuery.of(context).size;\n    final isDesktop = size.width > 800;",
    "Widget build(BuildContext context) {\n    final size = MediaQuery.of(context).size;\n    final isDesktop = size.width > 800;\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;"
)

code = code.replace("'Feature impact'", "isEn ? 'Feature impact' : 'Tác động của yếu tố'")
code = code.replace("'Red factors increase the selected risk outcome. Green factors move the result toward a safer outcome.'", "isEn ? 'Red factors increase the selected risk outcome. Green factors move the result toward a safer outcome.' : 'Các yếu tố màu đỏ làm tăng rủi ro. Các yếu tố màu xanh lá cây giúp cải thiện kết quả an toàn hơn.'")

# Header
code = code.replace(
    "class _Header extends StatelessWidget {\n  final bool isDesktop;\n\n  const _Header({required this.isDesktop});",
    "class _Header extends StatelessWidget {\n  final bool isDesktop;\n\n  const _Header({required this.isDesktop});"
)
code = code.replace(
    "Widget build(BuildContext context) {\n    return Row(",
    "Widget build(BuildContext context) {\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;\n    return Row("
)
code = code.replace("'Explainable AI'", "isEn ? 'Explainable AI' : 'AI giải thích (XAI)'")

# RiskSummary
code = code.replace(
    "Widget build(BuildContext context) {\n    return Container(",
    "Widget build(BuildContext context) {\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;\n    return Container("
)
code = code.replace("'Predicted risk'", "isEn ? 'Predicted risk' : 'Mức rủi ro dự đoán'")

# EmptyState
code = code.replace(
    "Widget build(BuildContext context) {\n    return Container(",
    "Widget build(BuildContext context) {\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;\n    return Container("
)
code = code.replace("'SHAP data is not available yet. Run a lifestyle or clinical prediction first.'", "isEn ? 'SHAP data is not available yet. Run a lifestyle or clinical prediction first.' : 'Dữ liệu SHAP chưa sẵn sàng. Vui lòng chạy dự đoán trước.'")

# InfoNote
code = code.replace(
    "Widget build(BuildContext context) {\n    return Container(",
    "Widget build(BuildContext context) {\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;\n    return Container("
)
code = code.replace(
    "'This explanation is a transparency layer for the machine-learning model. It supports screening conversations but does not replace clinical diagnosis.'",
    "isEn ? 'This explanation is a transparency layer for the machine-learning model. It supports screening conversations but does not replace clinical diagnosis.' : 'Lời giải thích này giúp minh bạch hóa mô hình AI. Hỗ trợ tham khảo trong quá trình chẩn đoán, không thay thế quyết định y khoa.'"
)

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\xai_explanation_screen.dart', 'w', encoding='utf-8') as f:
    f.write(code)
print("Patch applied to xai_explanation_screen.dart!")
