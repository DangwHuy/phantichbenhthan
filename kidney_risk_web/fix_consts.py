import sys

# FIX BEHAVIORAL FORM
with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart', 'r', encoding='utf-8') as f:
    code = f.read()

code = code.replace("const [\n                          {'icon'", "[\n                          {'icon'")

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart', 'w', encoding='utf-8') as f:
    f.write(code)

# FIX XAI SCREEN
with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\xai_explanation_screen.dart', 'r', encoding='utf-8') as f:
    code2 = f.read()

code2 = code2.replace("const Text(\n                        isEn ? 'Feature impact' : 'Tác động của yếu tố',", "Text(\n                        isEn ? 'Feature impact' : 'Tác động của yếu tố',")
code2 = code2.replace("const Text(\n                        isEn ? 'Red factors increase the selected risk outcome. Green factors move the result toward a safer outcome.' : 'Các yếu tố màu đỏ làm tăng rủi ro. Các yếu tố màu xanh lá cây giúp cải thiện kết quả an toàn hơn.',", "Text(\n                        isEn ? 'Red factors increase the selected risk outcome. Green factors move the result toward a safer outcome.' : 'Các yếu tố màu đỏ làm tăng rủi ro. Các yếu tố màu xanh lá cây giúp cải thiện kết quả an toàn hơn.',")
code2 = code2.replace("const Text(\n                  isEn ? 'Predicted risk' : 'Mức rủi ro dự đoán',", "Text(\n                  isEn ? 'Predicted risk' : 'Mức rủi ro dự đoán',")
code2 = code2.replace("const Text(\n        isEn ? 'SHAP data is not available yet. Run a lifestyle or clinical prediction first.' : 'Dữ liệu SHAP chưa sẵn sàng. Vui lòng chạy dự đoán trước.',", "Text(\n        isEn ? 'SHAP data is not available yet. Run a lifestyle or clinical prediction first.' : 'Dữ liệu SHAP chưa sẵn sàng. Vui lòng chạy dự đoán trước.',")
code2 = code2.replace("const Text(\n              isEn ? 'This explanation is a transparency layer for the machine-learning model. It supports screening conversations but does not replace clinical diagnosis.' : 'Lời giải thích này giúp minh bạch hóa mô hình AI. Hỗ trợ tham khảo trong quá trình chẩn đoán, không thay thế quyết định y khoa.',", "Text(\n              isEn ? 'This explanation is a transparency layer for the machine-learning model. It supports screening conversations but does not replace clinical diagnosis.' : 'Lời giải thích này giúp minh bạch hóa mô hình AI. Hỗ trợ tham khảo trong quá trình chẩn đoán, không thay thế quyết định y khoa.',")

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\xai_explanation_screen.dart', 'w', encoding='utf-8') as f:
    f.write(code2)
