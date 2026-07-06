import pandas as pd
import numpy as np
import os
import matplotlib.pyplot as plt
import seaborn as sns
import shap
from sklearn.model_selection import StratifiedKFold, cross_val_predict
from imblearn.pipeline import Pipeline as ImbPipeline
from imblearn.over_sampling import SMOTE
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier
import xgboost as xgb
import lightgbm as lgb
from sklearn.metrics import roc_curve, auc
import warnings
warnings.filterwarnings('ignore')

# Thiết lập Style học thuật, chuyên nghiệp cho biểu đồ
plt.style.use('seaborn-v0_8-whitegrid')
sns.set_context("talk", font_scale=0.9)

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
hanh_vi_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
output_dir = os.path.join(base_dir, "output_research")

if not os.path.exists(output_dir):
    os.makedirs(output_dir)

def main():
    print("="*70)
    print("NGHIÊN CỨU: MÔ HÌNH 1-TẦNG KẾT HỢP XAI & SMOTE (BẢN ĐẸP)")
    print("="*70)
    
    # 1. Đọc dữ liệu
    df = pd.read_csv(hanh_vi_path)
    
    features = ['Age', 'Gender', 'BMI', 'Smoking', 'AlcoholConsumption', 
                'PhysicalActivity', 'DietQuality', 'SleepQuality']
    
    X = df[features]
    y = df['Diagnosis']
    
    # 3. Định nghĩa các mô hình để so sánh
    models = {
        'Random Forest': RandomForestClassifier(random_state=42, class_weight='balanced'),
        'XGBoost': xgb.XGBClassifier(random_state=42, eval_metric='logloss'),
        'LightGBM': lgb.LGBMClassifier(random_state=42, class_weight='balanced', verbose=-1)
    }
    
    cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
    
    # Chuẩn bị khung Canvas vẽ biểu đồ ROC
    plt.figure(figsize=(10, 8))
    
    best_model_name = None
    best_auc = 0
    best_pipeline = None
    
    print("\n[+] Đang chạy Cross-Validation và vẽ Biểu đồ ROC-AUC...")
    
    # Phối màu tinh tế cho 3 mô hình
    colors = ['#2874A6', '#E67E22', '#239B56'] 
    
    for (name, model), color in zip(models.items(), colors):
        pipeline = ImbPipeline([
            ('scaler', StandardScaler()),
            ('smote', SMOTE(random_state=42)),
            ('classifier', model)
        ])
        
        # Lấy xác suất dự đoán (probabilities) để vẽ ROC
        y_probas = cross_val_predict(pipeline, X, y, cv=cv, method='predict_proba', n_jobs=-1)[:, 1]
        
        fpr, tpr, _ = roc_curve(y, y_probas)
        roc_auc = auc(fpr, tpr)
        
        # Vẽ đường ROC
        plt.plot(fpr, tpr, color=color, lw=2.5, label=f'{name} (AUC = {roc_auc:.4f})')
        print(f"  -> {name} ROC-AUC: {roc_auc:.4f}")
        
        if roc_auc > best_auc:
            best_auc = roc_auc
            best_model_name = name
            best_pipeline = pipeline

    # Hoàn thiện biểu đồ ROC
    plt.plot([0, 1], [0, 1], color='#7F8C8D', lw=2, linestyle='--', label='Random Guess (Đoán bừa - AUC=0.5)')
    plt.xlim([-0.02, 1.0])
    plt.ylim([0.0, 1.05])
    plt.xlabel('False Positive Rate (Tỷ lệ Dương tính Giả)', fontweight='bold', labelpad=15)
    plt.ylabel('True Positive Rate (Tỷ lệ Dương tính Thật)', fontweight='bold', labelpad=15)
    plt.title('BIỂU ĐỒ ROC-AUC SO SÁNH CÁC MÔ HÌNH HỌC MÁY\n(Mô hình 1-Tầng: Hành vi Sinh hoạt → Chẩn đoán)', 
              fontsize=16, fontweight='bold', pad=20, color='#17202A')
    
    plt.legend(loc="lower right", frameon=True, shadow=True, fancybox=True, borderpad=1)
    plt.grid(True, linestyle='--', alpha=0.7)
    
    roc_img_path = os.path.join(output_dir, "roc_auc_comparison.png")
    plt.savefig(roc_img_path, dpi=300, bbox_inches='tight')
    print(f"\n[+] Đã xuất biểu đồ ROC-AUC siêu đẹp tại: {roc_img_path}")
    
    # 5. Huấn luyện lại để lấy SHAP
    print(f"\n[+] Mô hình chiến thắng: {best_model_name}")
    print("[+] Đang chuẩn bị vẽ biểu đồ SHAP...")
    best_pipeline.fit(X, y)
    
    scaler = best_pipeline.named_steps['scaler']
    classifier = best_pipeline.named_steps['classifier']
    
    X_scaled = scaler.transform(X)
    X_scaled_df = pd.DataFrame(X_scaled, columns=features)
    
    explainer = shap.TreeExplainer(classifier)
    shap_values = explainer.shap_values(X_scaled_df)
    
    if isinstance(shap_values, list): 
        shap_values_to_plot = shap_values[1]
    else: 
        shap_values_to_plot = shap_values
        
    # Tạo Canvas vẽ SHAP
    plt.figure(figsize=(12, 8))
    
    # Custom SHAP plot với Colormap đẹp hơn (coolwarm)
    shap.summary_plot(shap_values_to_plot, X_scaled_df, plot_type="dot", show=False, cmap=plt.get_cmap("coolwarm"))
    
    plt.title(f"SHAP FEATURE IMPORTANCE ({best_model_name})\nTác động của Thói quen sinh hoạt lên Rủi ro Suy thận", 
              fontsize=16, fontweight='bold', pad=20, color='#17202A')
    plt.xlabel("SHAP value (Điểm dương = Tăng rủi ro mắc bệnh, Điểm âm = An toàn hơn)", fontsize=13, fontweight='bold')
    
    # Thêm đường grid dọc cho dễ nhìn
    plt.grid(True, linestyle=':', alpha=0.6, axis='x', color='gray')
    
    shap_img_path = os.path.join(output_dir, "shap_summary_plot_beautiful.png")
    plt.savefig(shap_img_path, dpi=300, bbox_inches='tight')
    print(f"[+] Đã xuất biểu đồ SHAP phiên bản cao cấp tại: {shap_img_path}")
    
    print("\n[+] Đang mở các cửa sổ biểu đồ lên màn hình của bạn...")
    plt.show() # Hiển thị popup

if __name__ == "__main__":
    main()
