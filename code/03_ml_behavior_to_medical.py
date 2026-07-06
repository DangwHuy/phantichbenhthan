import pandas as pd
import os
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, r2_score
import joblib

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
hanh_vi_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
model_dir = os.path.join(base_dir, "models")

# Tạo thư mục lưu mô hình nếu chưa có
if not os.path.exists(model_dir):
    os.makedirs(model_dir)

def main():
    print("="*60)
    print("BƯỚC 3: HUẤN LUYỆN MÔ HÌNH HỌC MÁY (HÀNH VI -> CHỈ SỐ Y TẾ)")
    print("="*60)
    
    # 1. Tải dữ liệu
    df = pd.read_csv(hanh_vi_path)
    
    # Lần này ta dùng toàn bộ dữ liệu để mô hình học được nhiều quy luật hơn
    print(f"[+] Sử dụng tập dữ liệu gốc với {len(df)} bệnh nhân để huấn luyện.")
    
    # 2. Xác định Đặc trưng (X) và Mục tiêu (y)
    # X: Nhân khẩu học (Tuổi, Giới tính, BMI) + Thói quen hành vi + Tiền sử + Dùng thuốc
    features = ['Age', 'Gender', 'BMI', 'Smoking', 'AlcoholConsumption', 
                'PhysicalActivity', 'DietQuality', 'SleepQuality',
                'FamilyHistoryKidneyDisease', 'FamilyHistoryHypertension', 
                'FamilyHistoryDiabetes', 'NSAIDsUse', 'WaterQuality', 'MedicalCheckupsFrequency']
    
    # y: Các chỉ số y khoa quan trọng cần AI nội suy ra
    targets = ['GFR', 'SerumCreatinine', 'SystolicBP']
    
    X = df[features]
    y = df[targets]
    
    # 3. Chia tập Train / Test (80% để học, 20% để thi/kiểm tra)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    print(f"[+] Đã chia dữ liệu: {len(X_train)} dòng để học, {len(X_test)} dòng để kiểm tra.")
    
    # 4. Chuẩn hóa dữ liệu (Scale dữ liệu về cùng hệ quy chiếu)
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # 5. Huấn luyện thuật toán Random Forest
    print("\n[+] Đang huấn luyện thuật toán AI (Random Forest Regressor)...")
    # Sử dụng Multi-output regression (dự đoán cùng lúc nhiều chỉ số y tế)
    model = RandomForestRegressor(n_estimators=100, random_state=42)
    model.fit(X_train_scaled, y_train)
    
    # 6. Đánh giá mô hình (Chấm điểm AI)
    y_pred = model.predict(X_test_scaled)
    
    print("\n[+] KẾT QUẢ KIỂM TRA (Đánh giá sai số thực tế):")
    for i, target in enumerate(targets):
        mae = mean_absolute_error(y_test.iloc[:, i], y_pred[:, i])
        print(f"  -> {target}: Sai số trung bình (MAE) = ± {mae:.2f}")
        
    # 7. Lưu mô hình (Để có thể tích hợp vào App/Web sau này)
    model_file = os.path.join(model_dir, 'behavior_to_medical_model.pkl')
    scaler_file = os.path.join(model_dir, 'scaler.pkl')
    
    joblib.dump(model, model_file)
    joblib.dump(scaler, scaler_file)
    print(f"\n[+] Đã lưu 'não bộ' AI thành công tại thư mục: {model_dir}")

if __name__ == "__main__":
    main()
