import pandas as pd
import os
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, accuracy_score
import joblib

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
enhanced_path = os.path.join(base_dir, "Phan_Tich", "CKD_Dataset_Enhanced.csv")
model_dir = os.path.join(base_dir, "models")

def main():
    print("="*60)
    print("BƯỚC 4: HUẤN LUYỆN AI ĐÁNH GIÁ RỦI RO (CHỈ SỐ Y TẾ -> RỦI RO CKD)")
    print("="*60)
    
    # 1. Tải dữ liệu chuyên sâu
    df = pd.read_csv(enhanced_path)
    
    # 2. Chọn Đặc trưng (X) và Mục tiêu (y)
    # Tự động chuẩn hóa nhãn (Risk_Level) theo chuẩn Y khoa KDIGO dựa trên eGFR
    def kdigo_risk(row):
        gfr = row['eGFR']
        if gfr >= 90: return 'Minimal Risk'
        elif gfr >= 60: return 'Low Risk'
        elif gfr >= 45: return 'Moderate Risk'
        elif gfr >= 15: return 'High Risk'
        else: return 'Very High Risk'
        
    df['Risk_Level'] = df.apply(kdigo_risk, axis=1)
    
    features = ['Age', 'Gender', 'BMI', 'eGFR', 'Serum_Creatinine', 'Systolic_BP']
    target = 'Risk_Level' # Đã được chuẩn hóa theo KDIGO
    
    X = df[features]
    y = df[target]
    
    # Encode Target (chuyển nhãn chữ thành số để AI phân loại)
    le = LabelEncoder()
    y_encoded = le.fit_transform(y)
    
    # 3. Chia tập Train/Test
    X_train, X_test, y_train, y_test = train_test_split(X, y_encoded, test_size=0.2, random_state=42)
    
    # 4. Chuẩn hóa dữ liệu
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # 5. Huấn luyện thuật toán Phân loại (Random Forest Classifier)
    print(f"\n[+] Đang huấn luyện AI trên {len(X_train)} bệnh nhân...")
    model = RandomForestClassifier(n_estimators=100, random_state=42, n_jobs=-1)
    model.fit(X_train_scaled, y_train)
    
    # 6. Đánh giá độ chính xác
    y_pred = model.predict(X_test_scaled)
    acc = accuracy_score(y_test, y_pred)
    
    print(f"\n[+] Độ chính xác tổng thể (Accuracy): {acc*100:.2f}%")
    print("\n[+] Báo cáo chi tiết từng mức độ rủi ro:")
    print(classification_report(y_test, y_pred, target_names=le.classes_))
    
    # 7. Lưu mô hình Giai đoạn 2
    joblib.dump(model, os.path.join(model_dir, 'medical_to_risk_model.pkl'))
    joblib.dump(scaler, os.path.join(model_dir, 'risk_scaler.pkl'))
    joblib.dump(le, os.path.join(model_dir, 'risk_label_encoder.pkl'))
    
    print(f"\n[+] Đã lưu thành công AI Giai đoạn 2 tại thư mục: {model_dir}")

if __name__ == "__main__":
    main()
