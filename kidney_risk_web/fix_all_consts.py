import re

def strip_consts(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        code = f.read()
    
    # Remove const before Text(isEn
    code = re.sub(r'const\s+Text\(\s*isEn', r'Text(isEn', code)
    
    # Remove const before arrays that contain isEn
    # Actually just remove const [ entirely in behavioral_form_screen since it's causing issues.
    code = re.sub(r'const\s+\[', r'[', code)
    
    # In XAI screen, remove const from _InfoNote Row
    code = code.replace("const Row(\n        crossAxisAlignment", "Row(\n        crossAxisAlignment")
    
    # Check for any other const widgets that wrap isEn text in behavioral form Dialog
    code = code.replace("const Expanded(\n                    child: Text(\n                      isEn", "Expanded(\n                    child: Text(\n                      isEn")
    code = code.replace("const Expanded(\n                      child: Column(", "Expanded(\n                      child: Column(")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(code)

strip_consts(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\behavioral_form_screen.dart')
strip_consts(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\xai_explanation_screen.dart')
strip_consts(r'd:\Đồ án chuyên ngành khoa học dữ liệu\kidney_risk_web\lib\screens\medical_diagnosis_screen.dart')
