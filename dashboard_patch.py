import re
import sys

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\dashboard_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# Change the first card
code = code.replace(
    "title: isEn ? 'Lifestyle screening' : 'Tầm soát lối sống',",
    "title: isEn ? 'Full Screening Workflow' : 'Tầm soát đa bước (Mới)',"
)
code = code.replace(
    "subtitle: isEn\n                                  ? 'Quickly estimate risk from sleep, diet, activity, family history, and habits.'\n                                  : 'Ước tính nhanh rủi ro từ giấc ngủ, ăn uống, vận động, di truyền và thói quen.',",
    "subtitle: isEn\n                                  ? 'Comprehensive risk estimation from behavior, symptoms, and clinical inputs.'\n                                  : 'Ước tính rủi ro toàn diện từ hành vi, triệu chứng và dữ liệu lâm sàng.',"
)

# Update texts for the new system
code = code.replace(
    "isEn ? 'Two-tier CKD risk screening' : 'Tầm soát rủi ro CKD hai giai đoạn'",
    "isEn ? 'CKD EarlySense Screening System' : 'Hệ thống sàng lọc CKD EarlySense'"
)
code = code.replace(
    "isEn ? 'AI assistant for kidney risk screening' : 'Trợ lý AI tầm soát rủi ro thận'",
    "isEn ? 'Early Kidney Risk Sceening for Youth' : 'Tầm soát nguy cơ bệnh thận sớm cho người trẻ'"
)
code = code.replace(
    "isEn\n              ? 'Start with lifestyle signals, then move to clinical indicators when lab values are available. The app keeps the result explainable so users can understand why the model reacts.'\n              : 'Bắt đầu với các chỉ số lối sống, sau đó chuyển sang chỉ số lâm sàng khi có kết quả xét nghiệm. Ứng dụng giải thích chi tiết kết quả để người dùng hiểu rõ lý do.',",
    "isEn\n              ? 'A multi-step screening journey: Behavior -> Symptoms -> Clinical. This tool does not replace a doctor, but serves as an educational guide and early nudge.'\n              : 'Hành trình sàng lọc: Hành vi -> Triệu chứng -> Lâm sàng. Công cụ này không thay thế bác sĩ, chỉ mang tính giáo dục và cảnh báo sớm.',"
)
code = code.replace(
    "isEn ? 'Behavior -> Clinical -> Risk' : 'Hành vi -> Lâm sàng -> Rủi ro'",
    "isEn ? 'Behavior -> Symptoms -> Labs' : 'Hành vi -> Triệu chứng -> Xét nghiệm'"
)
code = code.replace(
    "isEn ? 'Multi-tier CKD risk screening' : 'Tầm soát rủi ro CKD đa giai đoạn'",
    "isEn ? 'CKD EarlySense System' : 'Hệ thống CKD EarlySense'"
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

print("Dashboard patched successfully!")
