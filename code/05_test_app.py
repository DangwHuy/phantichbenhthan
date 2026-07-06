import pandas as pd
import numpy as np
import os
import joblib

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
model_dir = os.path.join(base_dir, "models")

# Tải bộ não AI số 1 và số 2
print("[*] Hệ thống đang tải các mô hình AI...")
model_phase1 = joblib.load(os.path.join(model_dir, 'behavior_to_medical_model.pkl'))
scaler_phase1 = joblib.load(os.path.join(model_dir, 'scaler.pkl'))

model_phase2 = joblib.load(os.path.join(model_dir, 'medical_to_risk_model.pkl'))
scaler_phase2 = joblib.load(os.path.join(model_dir, 'risk_scaler.pkl'))
le_phase2 = joblib.load(os.path.join(model_dir, 'risk_label_encoder.pkl'))

def predict_ckd_risk(age, gender, bmi, smoking, alcohol, physical, diet, sleep):
    """
    Hàm này nhận vào hành vi của bệnh nhân, chuyển qua AI 1 để nội suy chỉ số máu,
    sau đó chuyển qua AI 2 để cảnh báo rủi ro.
    """
    # =========================================================
    # GIAI ĐOẠN 1: HÀNH VI -> CHỈ SỐ Y TẾ (Do AI 1 đảm nhiệm)
    # Cột: ['Age', 'Gender', 'BMI', 'Smoking', 'AlcoholConsumption', 'PhysicalActivity', 'DietQuality', 'SleepQuality']
    # =========================================================
    input_phase1 = np.array([[age, gender, bmi, smoking, alcohol, physical, diet, sleep]])
    input_phase1_scaled = scaler_phase1.transform(input_phase1)
    
    # Dự đoán ra 3 chỉ số: ['GFR', 'SerumCreatinine', 'SystolicBP']
    medical_preds = model_phase1.predict(input_phase1_scaled)[0]
    egfr, creatinine, systolic_bp = medical_preds
    
    # =========================================================
    # GIAI ĐOẠN 2: CHỈ SỐ Y TẾ -> MỨC ĐỘ RỦI RO (Do AI 2 đảm nhiệm)
    # Cột: ['Age', 'Gender', 'BMI', 'eGFR', 'Serum_Creatinine', 'Systolic_BP']
    # =========================================================
    input_phase2 = np.array([[age, gender, bmi, egfr, creatinine, systolic_bp]])
    input_phase2_scaled = scaler_phase2.transform(input_phase2)
    
    risk_encoded = model_phase2.predict(input_phase2_scaled)[0]
    risk_label = le_phase2.inverse_transform([risk_encoded])[0]
    
    return egfr, creatinine, systolic_bp, risk_label

def main():
    print("\n" + "="*70)
    print("🏥 HỆ THỐNG AI KIỂM TRA RỦI RO BỆNH THẬN QUA THÓI QUEN SINH HOẠT")
    print("="*70)
    
    # Kịch bản 1: Thanh niên sống lành mạnh (Tập gym, ngủ đủ)
    print("\n[👤] HỒ SƠ 1: THANH NIÊN SỐNG LÀNH MẠNH")
    print("  - Thông tin: 24 tuổi, Nam, BMI 22 (Bình thường)")
    print("  - Thói quen: Không hút thuốc, không rượu, ngủ 8h/ngày, ăn uống Healthy (8/10), tập Gym (8/10).")
    
    egfr, crea, bp, risk = predict_ckd_risk(
        age=24, gender=1, bmi=22.0, 
        smoking=0, alcohol=0, physical=8.0, diet=8.0, sleep=8.0
    )
    print(f"  👉 AI 1 (Chẩn đoán máu)  : eGFR={egfr:.1f}, Creatinine={crea:.2f}, Huyết áp={bp:.1f}")
    print(f"  👉 AI 2 (Kết luận rủi ro): >>> {risk.upper()} <<<")


    # Kịch bản 2: Thanh niên lập trình viên hay thức khuya, nhậu nhẹt
    print("\n[👤] HỒ SƠ 2: NGƯỜI TRẺ THỨC KHUYA, NHẬU NHIỀU")
    print("  - Thông tin: 28 tuổi, Nam, BMI 28 (Thừa cân)")
    print("  - Thói quen: Có hút thuốc, hay nhậu (15/10), lười vận động (1/10), ăn Fastfood (3/10), ngủ 4h/ngày.")
    
    egfr, crea, bp, risk = predict_ckd_risk(
        age=28, gender=1, bmi=28.5, 
        smoking=1, alcohol=15.0, physical=1.0, diet=3.0, sleep=4.0
    )
    print(f"  👉 AI 1 (Chẩn đoán máu)  : eGFR={egfr:.1f}, Creatinine={crea:.2f}, Huyết áp={bp:.1f}")
    print(f"  👉 AI 2 (Kết luận rủi ro): >>> {risk.upper()} <<<")
    
    
    # Kịch bản 3: Người lớn tuổi
    print("\n[👤] HỒ SƠ 3: NGƯỜI LỚN TUỔI CÓ NGUY CƠ")
    print("  - Thông tin: 65 tuổi, Nữ, BMI 30 (Béo phì)")
    print("  - Thói quen: Tuổi tác cao, ít vận động (2/10), chất lượng giấc ngủ kém (4/10).")
    
    egfr, crea, bp, risk = predict_ckd_risk(
        age=65, gender=0, bmi=30.0, 
        smoking=0, alcohol=2.0, physical=2.0, diet=4.0, sleep=4.0
    )
    print(f"  👉 AI 1 (Chẩn đoán máu)  : eGFR={egfr:.1f}, Creatinine={crea:.2f}, Huyết áp={bp:.1f}")
    print(f"  👉 AI 2 (Kết luận rủi ro): >>> {risk.upper()} <<<")

    print("\n" + "="*70)

if __name__ == "__main__":
    main()
