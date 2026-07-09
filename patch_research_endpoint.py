import re
import os

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\api_server.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

new_endpoint = """
@app.get("/research/summary")
def research_summary():
    import json
    import os
    
    metrics_dir = BASE_DIR / "reports" / "metrics"
    
    summary = {}
    if (metrics_dir / "dataset_summary.json").exists():
        with open(metrics_dir / "dataset_summary.json", "r") as f:
            summary = json.load(f)
            
    behavior_metrics = []
    if (metrics_dir / "behavior_model_metrics.csv").exists():
        import pandas as pd
        df = pd.read_csv(metrics_dir / "behavior_model_metrics.csv")
        behavior_metrics = df.to_dict(orient="records")
        
    medical_metrics = []
    if (metrics_dir / "medical_model_metrics.csv").exists():
        import pandas as pd
        df = pd.read_csv(metrics_dir / "medical_model_metrics.csv")
        medical_metrics = df.to_dict(orient="records")
        
    if not summary and not behavior_metrics and not medical_metrics:
        return {"message": "Run code/09_data_science_evaluation.py to generate research metrics."}
        
    return {
        "dataset_summary": summary,
        "behavior_metrics": behavior_metrics,
        "medical_metrics": medical_metrics,
        "key_findings": [
            "Behavior-only signals are useful for screening but insufficient for diagnosis.",
            "Clinical features such as eGFR and creatinine dominate risk stratification.",
            "Class imbalance is a major limitation in the behavior dataset.",
            "The system should be interpreted as early screening support, not a medical diagnosis."
        ],
        "figures": {
            "behavior_confusion_matrix": "reports/figures/behavior_confusion_matrix.png",
            "medical_confusion_matrix": "reports/figures/medical_confusion_matrix.png",
            "medical_shap_summary": "reports/figures/medical_shap_summary.png"
        }
    }
"""

if "/research/summary" not in code:
    code = code.replace('if __name__ == "__main__":', new_endpoint + '\nif __name__ == "__main__":')
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(code)
    print("Endpoint patched!")
else:
    print("Endpoint already exists!")
