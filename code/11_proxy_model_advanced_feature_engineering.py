import pandas as pd
import numpy as np
import os
import matplotlib.pyplot as plt
import seaborn as sns

from sklearn.model_selection import train_test_split, cross_val_score, KFold
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, mean_absolute_error, r2_score

# Models
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import RandomForestRegressor
import xgboost as xgb
import lightgbm as lgb

import shap

def main():
    print("="*60)
    print("MÔ HÌNH BẮC CẦU: DỰ ĐOÁN HUYẾT ÁP TỪ HÀNH VI VÀ FEATURE ENGINEERING")
    print("="*60)

    # 1. Tải dữ liệu
    base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
    data_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
    
    if not os.path.exists(data_path):
        print(f"Không tìm thấy file: {data_path}")
        return

    df = pd.read_csv(data_path)
    
    # 2. Định nghĩa Input và Target
    # Chúng ta dự đoán SystolicBP (Huyết áp tâm thu) dựa trên các thói quen và thể trạng cơ bản
    behavioral_cols = ['Age', 'Gender', 'BMI', 'Smoking', 'AlcoholConsumption', 
                       'PhysicalActivity', 'DietQuality', 'SleepQuality']
    target_col = 'SystolicBP'
    
    df_model = df[behavioral_cols + [target_col]].copy()
    
    # Xử lý missing nếu có
    df_model = df_model.dropna()

    # 3. ADVANCED FEATURE ENGINEERING (Khai phá đặc trưng mới)
    print("\n[+] Đang tạo các đặc trưng (Feature Engineering) mới...")
    
    # F1: Gánh nặng cơ thể (Body_Burden_Index) = Age * BMI
    # Lý luận Y khoa: Béo phì ở tuổi già gây áp lực lên mạch máu cao hơn béo phì ở tuổi trẻ
    df_model['Body_Burden_Index'] = df_model['Age'] * df_model['BMI']
    
    # F2: Mức độ độc hại (Toxic_Habit) = Hút thuốc * Rượu bia
    # Lý luận: Combo hút thuốc + rượu bia gây xơ vữa động mạch mạnh hơn cộng dồn đơn thuần
    df_model['Toxic_Habit'] = df_model['Smoking'] * df_model['AlcoholConsumption']
    
    # F3: Điểm rủi ro lối sống (Metabolic_Risk_Score)
    # Thói quen xấu: Giảm Vận động, Giảm Ăn uống, Giảm Giấc ngủ
    # Chuẩn hóa các biến về thang đo chung trước khi gộp để tạo 1 score duy nhất
    scaler_temp = StandardScaler()
    scaled_habits = scaler_temp.fit_transform(df_model[['PhysicalActivity', 'DietQuality', 'SleepQuality']])
    # Vì điểm cao là tốt, nên ta lấy âm (-) để biến thành "Rủi ro" (càng cao càng rủi ro)
    df_model['Lifestyle_Risk_Score'] = - (scaled_habits[:, 0] + scaled_habits[:, 1] + scaled_habits[:, 2])

    X = df_model.drop(columns=[target_col])
    y = df_model[target_col]

    print(f"  -> Các đặc trưng đầu vào ({X.shape[1]} features): {list(X.columns)}")

    # 4. Chia tập dữ liệu (80/20)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    # Scale dữ liệu
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    # 5. CHẠY ĐUA CÁC MÔ HÌNH (Model Comparison)
    print("\n[+] Đang huấn luyện và so sánh các mô hình...")
    
    models = {
        'Linear Regression (Baseline)': LinearRegression(),
        'Random Forest': RandomForestRegressor(n_estimators=100, random_state=42, n_jobs=-1),
        'XGBoost': xgb.XGBRegressor(n_estimators=100, learning_rate=0.05, random_state=42, n_jobs=-1),
        'LightGBM': lgb.LGBMRegressor(n_estimators=100, learning_rate=0.05, random_state=42, verbose=-1)
    }

    results = []
    best_model_name = ""
    best_model = None
    best_rmse = float('inf')

    for name, model in models.items():
        # Cross Validation (5-fold) để đo độ ổn định
        kf = KFold(n_splits=5, shuffle=True, random_state=42)
        cv_scores = cross_val_score(model, X_train_scaled, y_train, cv=kf, scoring='neg_root_mean_squared_error')
        cv_rmse = -cv_scores.mean()

        # Fit và Test trên tập Hold-out
        model.fit(X_train_scaled, y_train)
        y_pred = model.predict(X_test_scaled)
        
        test_rmse = np.sqrt(mean_squared_error(y_test, y_pred))
        test_mae = mean_absolute_error(y_test, y_pred)
        test_r2 = r2_score(y_test, y_pred)

        results.append({
            'Model': name,
            'CV_RMSE (Train)': cv_rmse,
            'Test_RMSE': test_rmse,
            'Test_MAE': test_mae,
            'Test_R2': test_r2
        })

        if test_rmse < best_rmse:
            best_rmse = test_rmse
            best_model_name = name
            best_model = model

    results_df = pd.DataFrame(results).sort_values(by='Test_RMSE')
    print("\n" + "="*50)
    print("KẾT QUẢ SO SÁNH MÔ HÌNH (Sắp xếp theo Test RMSE - càng thấp càng tốt)")
    print("="*50)
    print(results_df.to_string(index=False))

    print(f"\n[!] Mô hình xuất sắc nhất: {best_model_name}")

    # 6. GIẢI THÍCH MÔ HÌNH VÀ PHÂN TÍCH ĐẶC TRƯNG VỚI SHAP
    print("\n[+] Phân tích chiều sâu với SHAP (XAI) trên mô hình tốt nhất...")
    # Tính SHAP values
    if best_model_name in ['Random Forest', 'XGBoost', 'LightGBM']:
        explainer = shap.TreeExplainer(best_model)
        shap_values = explainer.shap_values(X_test_scaled)
        
        # Vẽ biểu đồ Feature Importance
        output_dir = os.path.join(base_dir, "output_research")
        os.makedirs(output_dir, exist_ok=True)
        
        plt.figure(figsize=(10, 6))
        shap.summary_plot(shap_values, X_test, plot_type="bar", show=False)
        plt.title(f"Tầm quan trọng của các Đặc trưng (SHAP) - {best_model_name}")
        plt.tight_layout()
        save_path = os.path.join(output_dir, "proxy_model_shap_importance.png")
        plt.savefig(save_path, dpi=300)
        plt.close()
        
        print(f"  -> Đã lưu biểu đồ SHAP Importance tại: {save_path}")
        
        # Thống kê top features
        feature_importance = np.abs(shap_values).mean(axis=0)
        top_features = pd.DataFrame({
            'Feature': X.columns,
            'Importance': feature_importance
        }).sort_values(by='Importance', ascending=False)
        
        print("\nTOP CÁC ĐẶC TRƯNG QUYẾT ĐỊNH HUYẾT ÁP TÂM THU:")
        print(top_features.head(5).to_string(index=False))
        print("\nLưu ý học thuật: Nếu 'Body_Burden_Index' (Tuổi x BMI) đứng top, điều này CHỨNG MINH \n"
              "rằng Feature Engineering chúng ta tự tạo ra có sức mạnh y khoa thực sự, đánh bại \n"
              "các biến thô ban đầu!")
    else:
        print("Mô hình tốt nhất là Linear Regression, có thể xem trực tiếp hệ số (coef_).")

    print("\n[ HOÀN THÀNH KỊCH BẢN KHOA HỌC DỮ LIỆU ]")

if __name__ == "__main__":
    main()
