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
    
    before_after = [
        {
            "title": "Behavior Dataset Imbalance",
            "before": ["Raw behavior dataset: 1659 rows", "Diagnosis = 1: 1524", "Diagnosis = 0: 135", "Severe imbalance"],
            "after": ["Balanced/synthetic dataset: 2459 rows", "Có thêm dữ liệu cân bằng để thử nghiệm"],
            "insight": "Imbalance làm Accuracy dễ gây hiểu nhầm. Synthetic data giúp thử nghiệm nhưng không thay thế dữ liệu thật."
        },
        {
            "title": "Behavior Model Evaluation",
            "before": ["Chỉ nhìn Accuracy thì RandomForest/GradientBoosting có vẻ rất tốt, khoảng 0.91+"],
            "after": ["Thêm ROC-AUC cho thấy khả năng phân biệt gần random, khoảng 0.49-0.50", "Thêm F1/Recall để đánh giá cân bằng hơn"],
            "insight": "Hành vi không đủ để chẩn đoán. Phù hợp vai trò sàng lọc/behavioral nudge."
        },
        {
            "title": "Medical Model Evaluation",
            "before": ["Chỉ xem Accuracy tổng thể cho bài toán 5 lớp"],
            "after": ["Thêm Macro F1, Weighted F1, Per-class metrics", "Very High Risk F1 khoảng 0.8862", "Minimal Risk F1 = 0.0000"],
            "insight": "Model nhận diện nhóm nguy cơ rất cao tốt, nhưng chưa nhận diện nhóm nguy cơ tối thiểu. Điểm cần cải thiện."
        },
        {
            "title": "Leakage Ablation eGFR",
            "before": ["Model dùng eGFR trực tiếp trong feature"],
            "after": ["Chạy so sánh:", "with eGFR Macro F1 khoảng 0.4830", "without eGFR Macro F1 khoảng 0.4506"],
            "insight": "eGFR là biến quan trọng. Cần minh bạch nguy cơ data leakage nếu Risk_Level phụ thuộc vào eGFR."
        },
        {
            "title": "Product Workflow",
            "before": ["Model nằm trong script/notebook riêng lẻ"],
            "after": ["Tích hợp FastAPI và Flutter:", "/predict/behavior", "/predict/medical", "/recommendations/action-plan"],
            "insight": "Dự án không chỉ dừng ở phân tích dữ liệu, đã biến pipeline DS thành app demo end-to-end."
        }
    ]
    
    processing_flow = [
        "Raw Data",
        "Clean Data",
        "Imbalance Found",
        "Model Tested",
        "Negative Result",
        "Safer Two-tier Architecture",
        "API",
        "Flutter App"
    ]
    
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
        "before_after": before_after,
        "processing_flow": processing_flow,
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
