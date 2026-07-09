import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\api_server.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# Replace the existing /research/summary endpoint with the upgraded one.
old_endpoint_regex = r'@app\.get\("/research/summary"\)\ndef research_summary\(\):.*?return \{.*?\n        \}\n    \}'

new_endpoint = """@app.get("/research/summary")
def research_summary():
    import json
    import os
    import pandas as pd
    
    metrics_dir = BASE_DIR / "reports" / "metrics"
    figures_dir = BASE_DIR / "reports" / "figures"
    
    summary = {}
    if (metrics_dir / "dataset_summary.json").exists():
        with open(metrics_dir / "dataset_summary.json", "r", encoding="utf-8") as f:
            summary = json.load(f)
            
    def read_csv_if_exists(filename):
        path = metrics_dir / filename
        if path.exists():
            return pd.read_csv(path).to_dict(orient="records")
        return []
        
    behavior_metrics = read_csv_if_exists("behavior_model_metrics.csv")
    medical_metrics = read_csv_if_exists("medical_model_metrics.csv")
    per_class_metrics = read_csv_if_exists("medical_per_class_metrics.csv")
    leakage_ablation = read_csv_if_exists("leakage_ablation_metrics.csv")
        
    if not summary and not behavior_metrics and not medical_metrics:
        return {"message": "Run code/09_data_science_evaluation.py to generate research metrics."}
        
    project_timeline = [
        "Data Exploration: Đọc, làm sạch dữ liệu.",
        "EDA: Phân tích nhóm người trẻ, vẽ biểu đồ phân phối.",
        "Imbalance Analysis: Phát hiện sự lệch nhãn ở tập hành vi.",
        "Behavior Model: Thử mô hình hành vi, chứng minh tín hiệu yếu.",
        "Synthetic Data: Tạo tập dữ liệu cân bằng.",
        "Medical Model: Dùng chỉ số y khoa để phân tầng rủi ro lâm sàng.",
        "Advanced Baseline: So sánh chéo nhiều mô hình ML.",
        "Backend API: Viết API FastAPI.",
        "Flutter App: Hoàn thiện frontend với giao diện hiện đại.",
        "Evaluation: Sinh báo cáo Data Science chi tiết."
    ]
    
    scientific_story = "Kết quả quan trọng nhất của dự án không phải là ép mô hình hành vi dự đoán bệnh thật cao, mà là phát hiện rằng hành vi sống trong bộ dữ liệu hiện tại chỉ có tín hiệu yếu. Vì vậy, dự án chọn kiến trúc an toàn hơn: hành vi dùng để sàng lọc sớm và tạo động lực kiểm tra, còn phân tầng rủi ro lâm sàng dựa trên chỉ số y khoa như eGFR, Creatinine và huyết áp."
    
    figures = {}
    for fig in ["behavior_confusion_matrix.png", "behavior_feature_importance.png", "medical_confusion_matrix.png", "medical_feature_importance.png"]:
        if (figures_dir / fig).exists():
            figures[fig.replace(".png", "")] = f"reports/figures/{fig}"
            
    return {
        "dataset_summary": summary,
        "behavior_metrics": behavior_metrics,
        "medical_metrics": medical_metrics,
        "per_class_metrics": per_class_metrics,
        "leakage_ablation": leakage_ablation,
        "project_timeline": project_timeline,
        "scientific_story": scientific_story,
        "key_findings": [
            "Mô hình hành vi phù hợp vai trò Behavioral Nudge, không phù hợp vai trò Clinical Diagnosis.",
            "Các chỉ số lâm sàng (eGFR, Creatinine) chi phối hoàn toàn việc phân tầng rủi ro.",
            "Tập dữ liệu hành vi bị mất cân bằng mạnh (imbalance).",
            "Mô hình y khoa có nguy cơ data leakage từ eGFR, do đó đóng vai trò là hệ thống hỗ trợ phân tầng (Risk Stratification Support)."
        ],
        "figures": figures
    }"""

code = re.sub(old_endpoint_regex, new_endpoint, code, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

print("Research summary endpoint upgraded.")
