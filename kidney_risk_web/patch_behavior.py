import sys

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart', 'r', encoding='utf-8') as f:
    code = f.read()

# 1. Imports
if 'providers/locale_provider.dart' not in code:
    code = code.replace("import 'dart:convert';", "import 'dart:convert';\nimport 'package:provider/provider.dart';\nimport '../providers/locale_provider.dart';")

# 2. API url
code = code.replace(
    "Future<void> _submitData() async {\n    setState(() => _isLoading = true);\n    try {\n      final response = await http.post(\n        Uri.parse('http://127.0.0.1:8000/predict/behavior'),",
    "Future<void> _submitData() async {\n    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;\n    final lang = isEn ? 'en' : 'vi';\n    setState(() => _isLoading = true);\n    try {\n      final response = await http.post(\n        Uri.parse('http://127.0.0.1:8000/predict/behavior?lang=$lang'),"
)

# 3. Add isEn to build
code = code.replace(
    "Widget build(BuildContext context) {\n    final size = MediaQuery.of(context).size;\n    final isDesktop = size.width > 850;",
    "Widget build(BuildContext context) {\n    final size = MediaQuery.of(context).size;\n    final isDesktop = size.width > 850;\n    final isEn = Provider.of<LocaleProvider>(context).isEnglish;"
)

code = code.replace(
    "void _showResultDialog(Map<String, dynamic> data) {\n    final analysisList = (data['analysis_list'] as List<dynamic>?) ?? [];",
    "void _showResultDialog(Map<String, dynamic> data) {\n    final isEn = Provider.of<LocaleProvider>(context, listen: false).isEnglish;\n    final analysisList = (data['analysis_list'] as List<dynamic>?) ?? [];"
)

# Dialog Translations
code = code.replace("'Lifestyle screening result'", "isEn ? 'Lifestyle screening result' : 'Kết quả tầm soát lối sống'")
code = code.replace("'Estimated CKD risk'", "isEn ? 'Estimated CKD risk' : 'Mức rủi ro CKD dự kiến'")
code = code.replace("'Key notes'", "isEn ? 'Key notes' : 'Lưu ý chính'")
code = code.replace("'This is a screening estimate from machine-learning models. It does not replace a clinical diagnosis.'", "isEn ? 'This is a screening estimate from machine-learning models. It does not replace a clinical diagnosis.' : 'Đây là ước tính từ mô hình học máy. Nó không thay thế chẩn đoán y khoa.'")
code = code.replace("'View XAI'", "isEn ? 'View XAI' : 'Xem XAI'")
code = code.replace("'Continue clinical'", "isEn ? 'Continue clinical' : 'Đánh giá lâm sàng'")
code = code.replace("'Lifestyle screening'", "isEn ? 'Lifestyle screening' : 'Tầm soát lối sống'")
code = code.replace("'Answer a short set of lifestyle questions. The result is a soft nudge that can guide users toward clinical testing.'", "isEn ? 'Answer a short set of lifestyle questions. The result is a soft nudge that can guide users toward clinical testing.' : 'Trả lời một số câu hỏi về lối sống. Kết quả giúp đưa ra hướng dẫn người dùng tới các bài kiểm tra lâm sàng.'")
code = code.replace("'Basic profile'", "isEn ? 'Basic profile' : 'Thông tin cơ bản'")
code = code.replace("'Used to calculate BMI and normalize model inputs.'", "isEn ? 'Used to calculate BMI and normalize model inputs.' : 'Dùng để tính BMI và chuẩn hóa đầu vào mô hình.'")
code = code.replace("'Lifestyle signals'", "isEn ? 'Lifestyle signals' : 'Dấu hiệu lối sống'")
code = code.replace("'Choose the option that best represents the user today.'", "isEn ? 'Choose the option that best represents the user today.' : 'Chọn câu trả lời phản ánh đúng nhất tình trạng của người dùng hiện tại.'")
code = code.replace("'Family history'", "isEn ? 'Family history' : 'Tiền sử gia đình'")
code = code.replace("'Select known family risk factors.'", "isEn ? 'Select known family risk factors.' : 'Chọn các yếu tố nguy cơ tiền sử gia đình.'")

code = code.replace("label: 'Age',", "label: isEn ? 'Age' : 'Tuổi',")
code = code.replace("unit: 'y',", "unit: isEn ? ' y' : ' tuổi',")
code = code.replace("label: 'Height',", "label: isEn ? 'Height' : 'Chiều cao',")
code = code.replace("unit: 'cm',", "unit: ' cm',")
code = code.replace("label: 'Weight',", "label: isEn ? 'Weight' : 'Cân nặng',")
code = code.replace("unit: 'kg',", "unit: ' kg',")

code = code.replace("'Biological sex'", "isEn ? 'Biological sex' : 'Giới tính sinh học'")
code = code.replace("'Male'", "isEn ? 'Male' : 'Nam'")
code = code.replace("'Female'", "isEn ? 'Female' : 'Nữ'")
code = code.replace("'Sleep quality'", "isEn ? 'Sleep quality' : 'Chất lượng giấc ngủ'")
code = code.replace("'< 6 hours'", "isEn ? '< 6 hours' : '< 6 giờ'")
code = code.replace("'6-8 hours'", "isEn ? '6-8 hours' : '6-8 giờ'")
code = code.replace("'> 8 hours'", "isEn ? '> 8 hours' : '> 8 giờ'")

code = code.replace("'Diet pattern'", "isEn ? 'Diet pattern' : 'Chế độ ăn'")
code = code.replace("'High salt or fast food'", "isEn ? 'High salt or fast food' : 'Nhiều muối hoặc đồ ăn nhanh'")
code = code.replace("'Mixed meals'", "isEn ? 'Mixed meals' : 'Khẩu phần hỗn hợp'")
code = code.replace("'Balanced and green'", "isEn ? 'Balanced and green' : 'Cân bằng và ăn chay'")

code = code.replace("'Physical activity'", "isEn ? 'Physical activity' : 'Hoạt động thể chất'")
code = code.replace("'Mostly sedentary'", "isEn ? 'Mostly sedentary' : 'Phần lớn là ít vận động'")
code = code.replace("'Light activity'", "isEn ? 'Light activity' : 'Vận động nhẹ'")
code = code.replace("'Regular exercise'", "isEn ? 'Regular exercise' : 'Tập luyện thường xuyên'")

code = code.replace("'Smoking'", "isEn ? 'Smoking' : 'Hút thuốc'")
code = code.replace("'No'", "isEn ? 'No' : 'Không'")
code = code.replace("'Occasional'", "isEn ? 'Occasional' : 'Thỉnh thoảng'")
code = code.replace("'Frequent'", "isEn ? 'Frequent' : 'Thường xuyên'")

code = code.replace("'Alcohol use'", "isEn ? 'Alcohol use' : 'Sử dụng rượu/bia'")
code = code.replace("'None'", "isEn ? 'None' : 'Không'")

code = code.replace("'NSAID painkiller use'", "isEn ? 'NSAID painkiller use' : 'Sử dụng thuốc giảm đau NSAID'")

code = code.replace("'Main drinking water source'", "isEn ? 'Main drinking water source' : 'Nguồn nước uống chính'")
code = code.replace("'Untreated'", "isEn ? 'Untreated' : 'Chưa xử lý'")
code = code.replace("'Filtered'", "isEn ? 'Filtered' : 'Đã lọc'")

code = code.replace("'Health checkups'", "isEn ? 'Health checkups' : 'Kiểm tra sức khỏe'")
code = code.replace("'Rarely'", "isEn ? 'Rarely' : 'Hiếm khi'")
code = code.replace("'1-2 per year'", "isEn ? '1-2 per year' : '1-2 lần mỗi năm'")
code = code.replace("'Regular'", "isEn ? 'Regular' : 'Thường xuyên'")

code = code.replace("'Kidney disease in family'", "isEn ? 'Kidney disease in family' : 'Tiền sử bệnh thận trong gia đình'")
code = code.replace("'Hypertension in family'", "isEn ? 'Hypertension in family' : 'Tiền sử tăng huyết áp trong gia đình'")
code = code.replace("'Diabetes in family'", "isEn ? 'Diabetes in family' : 'Tiền sử bệnh tiểu đường trong gia đình'")

code = code.replace("'Analyzing...'", "isEn ? 'Analyzing...' : 'Đang xử lý...'")
code = code.replace("'Run lifestyle screening'", "isEn ? 'Run lifestyle screening' : 'Tiến hành tầm soát lối sống'")

with open(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart', 'w', encoding='utf-8') as f:
    f.write(code)
print("Patch applied to behavioral_form_screen.dart!")
