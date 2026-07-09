import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\dashboard_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# Add import
if "import 'data_science_dashboard_screen.dart';" not in code:
    code = code.replace(
        "import 'xai_explanation_screen.dart';",
        "import 'xai_explanation_screen.dart';\nimport 'data_science_dashboard_screen.dart';"
    )

new_card = """                            GlassCard(
                              title: isEn ? 'Data Science Report' : 'Báo cáo Data Science',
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
                            ),"""

# Append the new card after the XAI card
xai_card = """                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const XaiExplanationScreen(),
                                  ),
                                );
                              },
                            ),"""

if "DataScienceDashboardScreen" not in code:
    code = code.replace(xai_card, xai_card + "\n" + new_card)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

print("Dashboard screen patched to include Data Science Dashboard button!")
