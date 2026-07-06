import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import os
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder, StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import confusion_matrix
import warnings
warnings.filterwarnings('ignore')

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
hanh_vi_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
balanced_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_balanced.csv")
enhanced_path = os.path.join(base_dir, "Phan_Tich", "CKD_Dataset_Enhanced.csv")
output_dir = os.path.join(base_dir, "output_research")

if not os.path.exists(output_dir):
    os.makedirs(output_dir)

# Thiết lập style học thuật
plt.style.use('seaborn-v0_8-whitegrid')
sns.set_context("talk", font_scale=0.8)

def main():
    print("="*70)
    print("XUẤT BỘ ẢNH TRỰC QUAN HÓA TOÀN DIỆN CHO TẤT CẢ CÁC BƯỚC")
    print("="*70)
    
    df_orig = pd.read_csv(hanh_vi_path)
    
    # --- ẢNH 1: PHÂN PHỐI ĐỘ TUỔI ---
    plt.figure(figsize=(10, 6))
    sns.histplot(df_orig['Age'], bins=20, kde=True, color='#3498DB')
    plt.axvline(x=35, color='#E74C3C', linestyle='--', linewidth=2.5, label='Ngưỡng Giới trẻ (<=35 tuổi)')
    plt.title('Biểu đồ 1: Phân phối Độ tuổi Bệnh nhân trong Tập dữ liệu', fontsize=16, fontweight='bold', pad=15)
    plt.xlabel('Độ tuổi', fontweight='bold')
    plt.ylabel('Số lượng Bệnh nhân', fontweight='bold')
    plt.legend()
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, "01_age_distribution.png"), dpi=300)
    plt.close()
    print("[+] Đã xuất Ảnh 1: Phân phối tuổi")

    # --- ẢNH 2: IMBALANCE ---
    plt.figure(figsize=(8, 6))
    ax = sns.countplot(x='Diagnosis', data=df_orig, palette=['#2ECC71', '#E74C3C'])
    plt.title('Biểu đồ 2: Vấn đề Mất cân bằng Lớp dữ liệu (Target Imbalance)', fontsize=16, fontweight='bold', pad=15)
    plt.xlabel('Chẩn đoán (0: Khỏe mạnh, 1: Mắc bệnh CKD)', fontweight='bold')
    plt.ylabel('Số lượng Hồ sơ', fontweight='bold')
    for p in ax.patches:
        ax.annotate(f'{int(p.get_height())}', (p.get_x() + p.get_width() / 2., p.get_height()),
                    ha='center', va='bottom', fontsize=12, fontweight='bold')
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, "02_target_imbalance.png"), dpi=300)
    plt.close()
    print("[+] Đã xuất Ảnh 2: Mất cân bằng dữ liệu gốc")

    # --- ẢNH 3: BOXPLOT HÀNH VI ---
    plt.figure(figsize=(12, 6))
    features_to_plot = ['SleepQuality', 'DietQuality', 'PhysicalActivity', 'AlcoholConsumption']
    df_melt = pd.melt(df_orig, id_vars=['Diagnosis'], value_vars=features_to_plot)
    df_melt['Diagnosis_Label'] = df_melt['Diagnosis'].map({0: 'Khỏe mạnh', 1: 'Có Bệnh'})
    sns.boxplot(x='variable', y='value', hue='Diagnosis_Label', data=df_melt, 
                hue_order=['Khỏe mạnh', 'Có Bệnh'], palette=['#2ECC71', '#E74C3C'])
    plt.title('Biểu đồ 3: Sự khác biệt về Hành vi giữa Nhóm Khỏe mạnh và Nhóm Bệnh', fontsize=16, fontweight='bold', pad=15)
    plt.xlabel('Hành vi', fontweight='bold')
    plt.ylabel('Điểm đánh giá', fontweight='bold')
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, "03_behavior_boxplot.png"), dpi=300)
    plt.close()
    print("[+] Đã xuất Ảnh 3: So sánh thói quen")

    # --- ẢNH 4: HEATMAP (BƯỚC 2 - EDA) ---
    behaviors = ['Smoking', 'AlcoholConsumption', 'PhysicalActivity', 'DietQuality', 'SleepQuality']
    medical = ['GFR', 'SerumCreatinine', 'SystolicBP', 'ProteinInUrine', 'HbA1c']
    corr = df_orig[behaviors + medical].corr().loc[behaviors, medical]
    plt.figure(figsize=(10, 6))
    sns.heatmap(corr, annot=True, cmap='coolwarm', fmt=".2f", center=0, 
                annot_kws={"size": 12, "weight": "bold"})
    plt.title('Biểu đồ 4: Ma trận Tương quan (Heatmap) Hành vi vs Chỉ số y tế', fontsize=16, fontweight='bold', pad=15)
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, "04_correlation_heatmap.png"), dpi=300)
    plt.close()
    print("[+] Đã xuất Ảnh 4: Ma trận tương quan Heatmap")

    # --- ẢNH 5: TÁC ĐỘNG CỦA SYNTHETIC DATA (BƯỚC 6) ---
    if os.path.exists(balanced_path):
        df_balanced = pd.read_csv(balanced_path)
        plt.figure(figsize=(14, 6))
        
        plt.subplot(1, 2, 1)
        sns.kdeplot(df_orig['SerumCreatinine'], color='#E74C3C', label='Trước (Thiếu người khỏe)', fill=True, alpha=0.3)
        sns.kdeplot(df_balanced['SerumCreatinine'], color='#2ECC71', label='Sau (+800 người khỏe)', fill=True, alpha=0.3)
        plt.title('Sự thay đổi Phân phối Creatinine', fontweight='bold')
        plt.xlabel('Nồng độ Creatinine')
        plt.legend()
        
        plt.subplot(1, 2, 2)
        sns.kdeplot(df_orig['GFR'], color='#E74C3C', label='Trước cân bằng', fill=True, alpha=0.3)
        sns.kdeplot(df_balanced['GFR'], color='#2ECC71', label='Sau cân bằng', fill=True, alpha=0.3)
        plt.title('Sự thay đổi Phân phối GFR', fontweight='bold')
        plt.xlabel('Mức lọc cầu thận (eGFR)')
        plt.legend()
        
        plt.suptitle('Biểu đồ 5: Hiệu quả của Kỹ thuật sinh Dữ liệu ảo (Synthetic Data)', fontsize=18, fontweight='bold', y=1.05)
        plt.tight_layout()
        plt.savefig(os.path.join(output_dir, "05_synthetic_data_impact.png"), dpi=300, bbox_inches='tight')
        plt.close()
        print("[+] Đã xuất Ảnh 5: Biểu đồ chứng minh hiệu quả Synthetic Data")

    # --- ẢNH 6: CONFUSION MATRIX MÔ HÌNH 2 (BƯỚC 4) ---
    if os.path.exists(enhanced_path):
        print("\n[!] Đang huấn luyện nhanh Mô hình 2 để vẽ Ma trận nhầm lẫn...")
        df_enh = pd.read_csv(enhanced_path)
        features = ['Age', 'Gender', 'BMI', 'eGFR', 'Serum_Creatinine', 'Systolic_BP']
        X = df_enh[features]
        y = df_enh['Risk_Level']
        
        # Sắp xếp lại thứ tự nhãn theo chuẩn y khoa (Ordinal)
        risk_mapping = {'Minimal Risk': 0, 'Low Risk': 1, 'Moderate Risk': 2, 'High Risk': 3, 'Very High Risk': 4}
        # Chỉ lấy các dòng có nhãn hợp lệ
        valid_idx = y.isin(risk_mapping.keys())
        X = X[valid_idx]
        y = y[valid_idx]
        y_enc = y.map(risk_mapping)
        
        # Test set hoàn toàn SẠCH (Không chứa SMOTE)
        X_tr, X_te, y_tr, y_te = train_test_split(X, y_enc, test_size=0.2, random_state=42)
        
        rf = RandomForestClassifier(n_estimators=50, random_state=42, n_jobs=-1)
        rf.fit(StandardScaler().fit_transform(X_tr), y_tr)
        y_pred = rf.predict(StandardScaler().fit_transform(X_te))
        
        cm = confusion_matrix(y_te, y_pred)
        
        classes_order = ['Minimal Risk', 'Low Risk', 'Moderate Risk', 'High Risk', 'Very High Risk']
        plt.figure(figsize=(10, 8))
        sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', 
                    xticklabels=classes_order, yticklabels=classes_order,
                    annot_kws={"size": 14, "weight": "bold"})
        plt.title('Biểu đồ 6: Ma trận Nhầm lẫn (Confusion Matrix)\nĐánh giá Rủi ro CKD (Mô hình 2)', fontsize=16, fontweight='bold', pad=20)
        plt.ylabel('Thực tế (True Label)', fontweight='bold', labelpad=15)
        plt.xlabel('Mô hình dự đoán (Predicted Label)', fontweight='bold', labelpad=15)
        plt.tight_layout()
        plt.savefig(os.path.join(output_dir, "06_risk_confusion_matrix.png"), dpi=300)
        plt.close()
        print("[+] Đã xuất Ảnh 6: Ma trận nhầm lẫn Confusion Matrix")

    print("\n[!] TẤT CẢ BIỂU ĐỒ TỪ BƯỚC 1 ĐẾN 6 ĐÃ NẰM TRONG THƯ MỤC 'output_research/'")

if __name__ == "__main__":
    main()
