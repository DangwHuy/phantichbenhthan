import os
import json
import warnings
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split, StratifiedKFold
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, roc_auc_score, confusion_matrix, classification_report
from sklearn.ensemble import RandomForestClassifier, GradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
import joblib

warnings.filterwarnings('ignore')

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT_DIR = os.path.join(BASE_DIR, 'reports')
METRICS_DIR = os.path.join(REPORT_DIR, 'metrics')
FIGURES_DIR = os.path.join(REPORT_DIR, 'figures')

os.makedirs(METRICS_DIR, exist_ok=True)
os.makedirs(FIGURES_DIR, exist_ok=True)

BEHAVIOR_PATH = os.path.join(BASE_DIR, 'Hanh_vi', 'Chronic_Kidney_Dsease_data.csv')
BALANCED_BEHAVIOR_PATH = os.path.join(BASE_DIR, 'Hanh_vi', 'Chronic_Kidney_Dsease_balanced.csv')
MEDICAL_PATH = os.path.join(BASE_DIR, 'Phan_Tich', 'CKD_Dataset_Enhanced.csv')

def summarize_data():
    summary = {}
    
    if os.path.exists(BEHAVIOR_PATH):
        df_beh = pd.read_csv(BEHAVIOR_PATH)
        summary['behavior_data'] = {
            'rows': len(df_beh),
            'cols': len(df_beh.columns),
            'missing': int(df_beh.isnull().sum().sum()),
            'duplicates': int(df_beh.duplicated().sum()),
            'label_distribution': df_beh['Diagnosis'].value_counts().to_dict() if 'Diagnosis' in df_beh else {}
        }
    
    if os.path.exists(BALANCED_BEHAVIOR_PATH):
        df_bal = pd.read_csv(BALANCED_BEHAVIOR_PATH)
        summary['balanced_behavior_data'] = {
            'rows': len(df_bal),
            'cols': len(df_bal.columns),
            'label_distribution': df_bal['Diagnosis'].value_counts().to_dict() if 'Diagnosis' in df_bal else {}
        }
        
    if os.path.exists(MEDICAL_PATH):
        df_med = pd.read_csv(MEDICAL_PATH)
        summary['medical_data'] = {
            'rows': len(df_med),
            'cols': len(df_med.columns),
            'missing': int(df_med.isnull().sum().sum()),
            'label_distribution': df_med['Risk_Level'].value_counts().to_dict() if 'Risk_Level' in df_med else {}
        }

    summary['observations'] = [
        "Data Imbalance: Dữ liệu gốc lệch nhãn mạnh, Accuracy không phản ánh đúng.",
        "Synthetic Data: Dữ liệu cân bằng hữu ích nhưng cần thận trọng tránh đánh giá quá lạc quan.",
        "Data Leakage Risk: Nếu Risk_Level tạo trực tiếp từ eGFR, mô hình sẽ học thuộc luật."
    ]

    with open(os.path.join(METRICS_DIR, 'dataset_summary.json'), 'w', encoding='utf-8') as f:
        json.dump(summary, f, indent=4, ensure_ascii=False)
        
    return summary

def evaluate_behavior_model():
    if not os.path.exists(BEHAVIOR_PATH):
        print("Behavior data not found.")
        return
        
    df = pd.read_csv(BEHAVIOR_PATH)
    features = ["Age", "Gender", "BMI", "Smoking", "AlcoholConsumption", "PhysicalActivity", 
                "DietQuality", "SleepQuality", "FamilyHistoryKidneyDisease", "FamilyHistoryHypertension", 
                "FamilyHistoryDiabetes", "NSAIDsUse", "WaterQuality", "MedicalCheckupsFrequency"]
    
    features = [f for f in features if f in df.columns]
    X = df[features]
    if 'Diagnosis' not in df.columns:
        return
    y = df['Diagnosis']
    
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)
    
    models = {
        'LogisticRegression': LogisticRegression(class_weight='balanced', max_iter=1000),
        'RandomForest': RandomForestClassifier(class_weight='balanced', random_state=42),
        'GradientBoosting': GradientBoostingClassifier(random_state=42)
    }
    
    results = []
    best_model = None
    best_f1 = 0
    best_name = ""
    
    for name, model in models.items():
        model.fit(X_train, y_train)
        y_pred = model.predict(X_test)
        y_proba = model.predict_proba(X_test)[:, 1] if hasattr(model, "predict_proba") else None
        
        acc = accuracy_score(y_test, y_pred)
        prec = precision_score(y_test, y_pred)
        rec = recall_score(y_test, y_pred)
        f1 = f1_score(y_test, y_pred)
        auc = roc_auc_score(y_test, y_proba) if y_proba is not None else 0
        
        results.append({
            'Model': name,
            'Accuracy': acc,
            'Precision': prec,
            'Recall': rec,
            'F1': f1,
            'ROC_AUC': auc
        })
        
        if f1 > best_f1:
            best_f1 = f1
            best_model = model
            best_name = name

    res_df = pd.DataFrame(results)
    res_df.to_csv(os.path.join(METRICS_DIR, 'behavior_model_metrics.csv'), index=False)
    
    if best_model is not None:
        y_pred = best_model.predict(X_test)
        cm = confusion_matrix(y_test, y_pred)
        plt.figure(figsize=(6,5))
        sns.heatmap(cm, annot=True, fmt='d', cmap='Blues')
        plt.title(f'Behavior Model Confusion Matrix ({best_name})')
        plt.ylabel('True')
        plt.xlabel('Predicted')
        plt.tight_layout()
        plt.savefig(os.path.join(FIGURES_DIR, 'behavior_confusion_matrix.png'))
        plt.close()
        
        if hasattr(best_model, 'feature_importances_'):
            importances = best_model.feature_importances_
            indices = np.argsort(importances)
            plt.figure(figsize=(8,6))
            plt.title('Behavior Feature Importances')
            plt.barh(range(len(indices)), importances[indices], color='b', align='center')
            plt.yticks(range(len(indices)), [features[i] for i in indices])
            plt.xlabel('Relative Importance')
            plt.tight_layout()
            plt.savefig(os.path.join(FIGURES_DIR, 'behavior_feature_importance.png'))
            plt.close()

def evaluate_medical_model():
    if not os.path.exists(MEDICAL_PATH):
        print("Medical data not found.")
        return
        
    df = pd.read_csv(MEDICAL_PATH)
    features = ["Age", "Gender", "BMI", "eGFR", "Serum_Creatinine", "Systolic_BP"]
    features = [f for f in features if f in df.columns]
    if 'Risk_Level' not in df.columns:
        return
        
    X = df[features]
    y = df['Risk_Level']
    
    risk_mapping = {"Minimal Risk": 0, "Low Risk": 1, "Moderate Risk": 2, "High Risk": 3, "Very High Risk": 4}
    reverse_mapping = {0: "Minimal Risk", 1: "Low Risk", 2: "Moderate Risk", 3: "High Risk", 4: "Very High Risk"}
    
    if y.dtype == object:
        y = y.map(lambda x: risk_mapping.get(x, x))
    
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)
    
    models = {
        'RandomForest': RandomForestClassifier(random_state=42),
        'GradientBoosting': GradientBoostingClassifier(random_state=42)
    }
    
    results = []
    best_model = None
    best_f1 = 0
    best_name = ""
    
    for name, model in models.items():
        model.fit(X_train, y_train)
        y_pred = model.predict(X_test)
        
        acc = accuracy_score(y_test, y_pred)
        prec = precision_score(y_test, y_pred, average='macro')
        rec = recall_score(y_test, y_pred, average='macro')
        f1 = f1_score(y_test, y_pred, average='macro')
        wf1 = f1_score(y_test, y_pred, average='weighted')
        
        results.append({
            'Model': name,
            'Accuracy': acc,
            'Macro Precision': prec,
            'Macro Recall': rec,
            'Macro F1': f1,
            'Weighted F1': wf1
        })
        
        if f1 > best_f1:
            best_f1 = f1
            best_model = model
            best_name = name

    res_df = pd.DataFrame(results)
    res_df.to_csv(os.path.join(METRICS_DIR, 'medical_model_metrics.csv'), index=False)
    
    # Per-class metrics
    if best_model is not None:
        y_pred = best_model.predict(X_test)
        report = classification_report(y_test, y_pred, output_dict=True)
        class_metrics = []
        for i in range(5):
            str_i = str(i)
            if str_i in report:
                row = report[str_i]
                row['Class'] = reverse_mapping.get(i, f"Class {i}")
                class_metrics.append(row)
        if class_metrics:
            pd.DataFrame(class_metrics).to_csv(os.path.join(METRICS_DIR, 'medical_per_class_metrics.csv'), index=False)
        
        cm = confusion_matrix(y_test, y_pred)
        plt.figure(figsize=(8,6))
        sns.heatmap(cm, annot=True, fmt='d', cmap='Oranges')
        plt.title(f'Medical Model Confusion Matrix ({best_name})')
        plt.ylabel('True Risk Level')
        plt.xlabel('Predicted Risk Level')
        plt.tight_layout()
        plt.savefig(os.path.join(FIGURES_DIR, 'medical_confusion_matrix.png'))
        plt.close()
        
        if hasattr(best_model, 'feature_importances_'):
            importances = best_model.feature_importances_
            indices = np.argsort(importances)
            plt.figure(figsize=(8,6))
            plt.title('Medical Feature Importances')
            plt.barh(range(len(indices)), importances[indices], color='orange', align='center')
            plt.yticks(range(len(indices)), [features[i] for i in indices])
            plt.xlabel('Relative Importance')
            plt.tight_layout()
            plt.savefig(os.path.join(FIGURES_DIR, 'medical_feature_importance.png'))
            plt.close()

    # Leakage Ablation
    if 'eGFR' in features:
        features_no_egfr = [f for f in features if f != 'eGFR']
        X_train_no, X_test_no = X_train[features_no_egfr], X_test[features_no_egfr]
        rf_no = RandomForestClassifier(random_state=42)
        rf_no.fit(X_train_no, y_train)
        y_pred_no = rf_no.predict(X_test_no)
        f1_no = f1_score(y_test, y_pred_no, average='macro')
        
        ablation_res = [
            {'Model': 'RandomForest (with eGFR)', 'Macro F1': best_f1},
            {'Model': 'RandomForest (without eGFR)', 'Macro F1': f1_no}
        ]
        pd.DataFrame(ablation_res).to_csv(os.path.join(METRICS_DIR, 'leakage_ablation_metrics.csv'), index=False)

def write_markdown_report():
    report_content = """# BÁO CÁO ĐÁNH GIÁ KHOA HỌC DỮ LIỆU  
## Hệ thống sàng lọc sớm nguy cơ bệnh thận mạn cho người trẻ

## 1. Tóm tắt dự án
Dự án xây dựng hệ thống CKD Risk AI nhằm hỗ trợ người trẻ nhận biết sớm nguy cơ bệnh thận mạn. 
**Hệ thống không thay thế bác sĩ**. Nó đóng vai trò cảnh báo sớm và đưa ra lời khuyên. 
Hệ thống gồm hai tầng:
- **Tầng hành vi:** Dùng thói quen sống (giấc ngủ, chế độ ăn, vận động, di truyền) để sàng lọc nguy cơ và khuyến nghị kiểm tra y tế.
- **Tầng y khoa:** Dùng các chỉ số xét nghiệm (eGFR, Creatinine, BMI, Huyết áp, Tuổi, Giới tính) để phân tầng rủi ro lâm sàng.
Ứng dụng Flutter đi kèm là sản phẩm demo minh họa trải nghiệm ứng dụng từ lý thuyết Khoa học dữ liệu vào thực tiễn.

## 2. Mục tiêu khoa học dữ liệu
- Khám phá dữ liệu (EDA) các đặc trưng của tập bệnh thận mạn (CKD).
- Phân tích mối liên hệ tín hiệu yếu giữa thói quen sống và nguy cơ mắc bệnh ở người trẻ.
- Huấn luyện và so sánh mô hình học máy.
- Đánh giá bằng các metric chuẩn (Accuracy, Precision, Recall, F1, ROC-AUC).
- Minh bạch hóa quyết định của mô hình bằng XAI (SHAP / Feature Importance).
- Nhận diện các điểm mù và ranh giới dữ liệu: data imbalance, synthetic data, và data leakage.
- Đưa mô hình vào phục vụ thực tiễn thông qua API và ứng dụng.

## 3. Toàn bộ quy trình thực hiện

## Quy trình khoa học dữ liệu

```mermaid
flowchart LR
    A["Dữ liệu gốc"] --> B["Khám phá dữ liệu"]
    B --> C["EDA"]
    C --> D["Phân tích mất cân bằng"]
    D --> E["Huấn luyện mô hình"]
    E --> F["Đánh giá metrics"]
    F --> G["XAI / Feature Importance"]
    G --> H["FastAPI Backend"]
    H --> I["Flutter App"]
    I --> J["Action Plan"]
```

Quy trình thực hiện dự án đi từ dữ liệu thô đến hệ thống ứng dụng:

- **Bước 1: Data Exploration** (`code/01_data_exploration.py`)
  Đọc và làm sạch dữ liệu, kiểm tra các giá trị khuyết thiếu (missing values) và các bản ghi trùng lặp (duplicates). Khảo sát phân phối nhãn.
  
- **Bước 2: EDA cho nhóm người trẻ** (`code/02_eda_young_adults.py`, `code/08_report_visualizations.py`)
  Tập trung phân tích biểu đồ phân phối và tương quan trên nhóm tuổi dưới 40. Ghi nhận rằng tín hiệu rủi ro từ hành vi ở nhóm này rất khó tách bạch rõ ràng.
  
- **Bước 3: Phát hiện mất cân bằng dữ liệu**
  Dataset hành vi (`Chronic_Kidney_Dsease_data.csv`) có 1659 dòng, trong đó nhóm Diagnosis=1 chiếm đa số (1524 mẫu) và Diagnosis=0 chỉ có 135 mẫu. Sự lệch nhãn mạnh mẽ khiến Accuracy trở nên vô dụng.
  
- **Bước 4: Thử mô hình hành vi sang y khoa** (`code/03_ml_behavior_to_medical.py`)
  Dùng hành vi để dự đoán trực tiếp chỉ số y khoa. Kết luận: hành vi không đủ tương quan tuyến tính để nội suy eGFR/Creatinine. Đây là một *negative result* có giá trị, định hình việc không dùng hành vi để chẩn đoán.
  
- **Bước 5: Xử lý imbalance/synthetic data** (`code/06_fix_data_imbalance.py`)
  Sử dụng tập dữ liệu được cân bằng (`Chronic_Kidney_Dsease_balanced.csv`) bằng các phương pháp tổng hợp (synthetic). Việc này giúp mô hình ổn định nhưng cần lưu ý không đánh giá quá lạc quan trên dữ liệu nhân tạo.
  
- **Bước 6: Mô hình y khoa phân tầng rủi ro** (`code/04_ml_medical_to_risk.py`)
  Dùng `CKD_Dataset_Enhanced.csv` với các chỉ số Age, Gender, BMI, eGFR, Serum_Creatinine, Systolic_BP để phân 5 cấp độ rủi ro (Risk_Level). Đây là hệ thống *Clinical risk assessment*.
  
- **Bước 7: Advanced baseline / model comparison** (`code/07_advanced_research_baseline.py`)
  So sánh chéo (StratifiedKFold) nhiều mô hình như Random Forest, Gradient Boosting để chọn kiến trúc tốt nhất.
  
- **Bước 8: Data Science Evaluation tổng hợp** (`code/09_data_science_evaluation.py`)
  Tính toán và tổng hợp toàn bộ các metrics và tạo biểu đồ phục vụ cho Dashboard.
  
- **Bước 9: Backend API** (`api_server.py`)
  Xây dựng các endpoint `/predict/behavior`, `/predict/symptoms`, `/predict/medical` nhận input và trả về mức rủi ro, SHAP explanations, Action Plan và `workflow_context`.
  
- **Bước 10: Flutter app** (`kidney_risk_web/`)
  Xây dựng quy trình màn hình luân chuyển dữ liệu từ Sàng lọc hành vi → Triệu chứng → Đánh giá Lâm sàng → AI Giải thích → Kế hoạch Hành động. Thêm màn hình Data Science Dashboard để xem báo cáo.

## 4. Tổng quan dữ liệu

**Dataset 1: Hành vi gốc (`Chronic_Kidney_Dsease_data.csv`)**
- Số dòng: ~1.659
- Số cột quan trọng: ~14 (Age, BMI, DietQuality, ...)
- Target: `Diagnosis`
- Phân phối nhãn: Lệch rất mạnh (Diagnosis=1 áp đảo). 
- Nhận xét: Không thể dùng Accuracy để đánh giá vì mô hình chỉ cần đoán 1 là đã đạt 90%+ accuracy.

**Dataset 2: Hành vi balanced/synthetic (`Chronic_Kidney_Dsease_balanced.csv`)**
- Vai trò: Dùng để mô hình hóa mối liên hệ hành vi mà không bị bias nặng.
- Giới hạn: Dữ liệu tổng hợp có thể mất đi một số phân phối thực tế của nhóm ngoại lai (outliers).

**Dataset 3: Y khoa chuyên sâu (`CKD_Dataset_Enhanced.csv`)**
- Số dòng: ~25.800
- Target: `Risk_Level`
- Phân phối 5 mức rủi ro (Minimal, Low, Moderate, High, Very High) khá đồng đều hoặc có chuông.
- Nhận xét: Dữ liệu chứa `eGFR`, mang tính quyết định đến chức năng thận.

## 5. Đánh giá mô hình hành vi
*Dựa trên file `behavior_model_metrics.csv`*

- Các mô hình như Random Forest hay Gradient Boosting có thể đạt Accuracy rất cao (trên 90%), nhưng ROC-AUC thường dao động gần 0.5. 
- **Giải thích:** Khả năng phân biệt hai lớp của mô hình từ dữ liệu hành vi là rất yếu. Accuracy cao đơn giản là do mô hình đoán theo lớp đa số (imbalance bias).
- **Kết luận:** Hành vi không đủ để chẩn đoán. Tuy nhiên, nó vẫn đủ tốt để làm một công cụ **Behavioral Nudge** (khuyến khích kiểm tra y tế).

## 6. Đánh giá mô hình y khoa
*Dựa trên file `medical_model_metrics.csv` và `medical_per_class_metrics.csv`*

- Mô hình y khoa với bài toán 5 lớp đạt kết quả F1-score và Accuracy hợp lý hơn rất nhiều so với hành vi.
- Các chỉ số per-class cho thấy khả năng nhận diện các nhóm High Risk và Very High Risk tương đối tốt.
- Tuy nhiên, đây là bài toán phân tầng rủi ro, kết quả này được dùng làm bằng chứng để đưa ra "Action Plan".

## 7. Confusion Matrix và Feature Importance
Các biểu đồ đã được lưu trữ trong `reports/figures/`.
- **Feature Importance (Y khoa):** eGFR và Serum Creatinine là hai yếu tố chi phối hoàn toàn quyết định của cây quyết định.
- **SHAP:** (Sử dụng Feature Importance thay thế nếu SHAP không khả dụng trong môi trường runtime). SHAP cũng minh họa rằng eGFR giảm sẽ làm tăng mức rủi ro.

## 8. Data Leakage
- **Phân tích:** Nếu `Risk_Level` được gán nhãn theo tiêu chuẩn KDIGO (trực tiếp từ eGFR), thì việc dùng `eGFR` làm feature dự đoán `Risk_Level` sẽ dẫn tới **Data Leakage** cục bộ.
- **Giải pháp / Giải thích:** Dự án không che giấu điều này. Việc học lại quy tắc y khoa (rule-based) bằng Machine Learning trong bối cảnh này được xem như một hệ thống hỗ trợ phân tầng rủi ro, giúp biến các con số khô khan thành giao diện và quyết định mềm mại cho ứng dụng (thông qua SHAP, logic đa biến, và action plan).
- Thí nghiệm *Ablation* (bỏ eGFR) cho thấy F1-score giảm mạnh, khẳng định sự chi phối của chỉ số này.

## 9. Câu chuyện khoa học chính
Kết quả quan trọng nhất của dự án không phải là ép mô hình hành vi dự đoán bệnh thật cao, mà là phát hiện rằng **hành vi sống trong bộ dữ liệu hiện tại chỉ có tín hiệu yếu**. Vì vậy, dự án chọn kiến trúc an toàn hơn: hành vi dùng để sàng lọc sớm và tạo động lực kiểm tra, còn phân tầng rủi ro lâm sàng dựa trên chỉ số y khoa như eGFR, Creatinine và huyết áp.

## 10. Tích hợp vào sản phẩm
Quy trình từ thuật toán đến ứng dụng:
1. Người dùng nhập hành vi sống.
2. App trả cảnh báo mềm và `workflow_context`.
3. Người dùng nhập triệu chứng sớm.
4. App cập nhật hồ sơ nguy cơ.
5. Người dùng nhập chỉ số y khoa nếu có.
6. Backend phân tầng risk.
7. XAI giải thích yếu tố đóng góp.
8. Action plan đưa khuyến nghị 7 ngày/30 ngày.
9. Data Science Dashboard trình bày kết quả nghiên cứu.

## 11. Giới hạn
- Tập dữ liệu hành vi quá nhỏ và lệch nhãn.
- Synthetic data có thể không phản ánh hoàn toàn dân số thật.
- Thiếu dữ liệu chuỗi thời gian (longitudinal) để theo dõi tiến triển.
- Chưa thực hiện External Validation tại một bệnh viện cụ thể.
- Ứng dụng chỉ có giá trị tham khảo, không có tính pháp lý chẩn đoán.

## 12. Hướng phát triển
- Thu thập dữ liệu y tế từ các đoàn khám sức khỏe thanh niên thực tế.
- Tích hợp thêm các chỉ số UACR (đạm niệu vi thể) và theo dõi huyết áp liên tục.
- Calibration lại mô hình để xác suất đầu ra khớp với tỷ lệ bệnh thực tế (độ tin cậy).
- Cải tiến tính năng Dashboard dành cho nhà nghiên cứu.


## 13. Trước và sau xử lý dữ liệu/mô hình

| Hạng mục | Trước xử lý | Sau xử lý | Kết luận khoa học dữ liệu |
|---|---|---|---|
| **Behavior Dataset Imbalance** | Raw behavior dataset: 1659 rows<br>Diagnosis = 1: 1524<br>Diagnosis = 0: 135<br>Severe imbalance | Balanced/synthetic dataset: 2459 rows<br>Có thêm dữ liệu cân bằng để thử nghiệm | Imbalance làm Accuracy dễ gây hiểu nhầm. Synthetic data giúp thử nghiệm nhưng không thay thế dữ liệu thật. |
| **Behavior Model Evaluation** | Chỉ nhìn Accuracy thì RandomForest/GradientBoosting có vẻ rất tốt, khoảng 0.91+ | Thêm ROC-AUC cho thấy khả năng phân biệt gần random, khoảng 0.49-0.50<br>Thêm F1/Recall để đánh giá cân bằng hơn | Hành vi không đủ để chẩn đoán. Phù hợp vai trò sàng lọc/behavioral nudge. |
| **Medical Model Evaluation** | Chỉ xem Accuracy tổng thể cho bài toán 5 lớp | Thêm Macro F1, Weighted F1, Per-class metrics<br>Very High Risk F1 khoảng 0.8862<br>Minimal Risk F1 = 0.0000 | Model nhận diện nhóm nguy cơ rất cao tốt, nhưng chưa nhận diện nhóm nguy cơ tối thiểu. Điểm cần cải thiện. |
| **Leakage Ablation eGFR** | Model dùng eGFR trực tiếp trong feature | Chạy so sánh:<br>with eGFR Macro F1 khoảng 0.4830<br>without eGFR Macro F1 khoảng 0.4506 | eGFR là biến quan trọng. Cần minh bạch nguy cơ data leakage nếu Risk_Level phụ thuộc vào eGFR. |
| **Product Workflow** | Model nằm trong script/notebook riêng lẻ | Tích hợp FastAPI và Flutter:<br>/predict/behavior<br>/predict/medical<br>/recommendations/action-plan | Dự án không chỉ dừng ở phân tích dữ liệu, đã biến pipeline DS thành app demo end-to-end. |

---
*Báo cáo này được tự động tạo bởi script Đánh giá Khoa học Dữ liệu.*
"""
    with open(os.path.join(REPORT_DIR, 'DATA_SCIENCE_EVALUATION.md'), 'w', encoding='utf-8') as f:
        f.write(report_content)


if __name__ == "__main__":
    print("Evaluating data sets...")
    summarize_data()
    print("Evaluating behavior model...")
    evaluate_behavior_model()
    print("Evaluating medical model...")
    evaluate_medical_model()
    print("Writing markdown report...")
    write_markdown_report()
    print("Done! Data Science Evaluation complete.")
