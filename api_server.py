from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import joblib
import pandas as pd
import os
import shap

app = FastAPI(title="EaAgri Kidney AI API")

# Cấu hình CORS để cho phép Web Flutter (chạy trên port khác) gọi API này
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"

# --- TẢI MÔ HÌNH AI ĐÃ HUẤN LUYỆN TỪ GIAI ĐOẠN DATA SCIENCE ---
print("[+] Đang tải mô hình AI vào bộ nhớ API...")
b2m_model = joblib.load(os.path.join(base_dir, "models", "behavior_to_medical_model.pkl"))
b2m_scaler = joblib.load(os.path.join(base_dir, "models", "scaler.pkl"))

m2r_model = joblib.load(os.path.join(base_dir, "models", "medical_to_risk_model.pkl"))
m2r_scaler = joblib.load(os.path.join(base_dir, "models", "risk_scaler.pkl"))
le = joblib.load(os.path.join(base_dir, "models", "risk_label_encoder.pkl"))

# Khởi tạo SHAP (XAI)
b2m_explainer = shap.TreeExplainer(b2m_model)
m2r_explainer = shap.TreeExplainer(m2r_model)
print("[+] Sẵn sàng phục vụ!")

# Cấu trúc dữ liệu đầu vào từ Web truyền sang
class BehaviorInput(BaseModel):
    age: float
    bmi: float
    sleep: float
    diet: float
    physical: float
    # Gán mặc định các biến ẩn để API chạy được ngay
    gender: int = 0
    smoking: float = 0.0
    alcohol: float = 0.0
    family_kidney: float = 0.0
    family_hypertension: float = 0.0
    family_diabetes: float = 0.0
    nsaids: float = 0.0
    water: float = 0.0
    checkups: float = 0.0

@app.post("/predict/behavior")
def predict_behavior(data: BehaviorInput):
    # 1. Phân tích nguyên nhân chuyên sâu (Detailed Behavioral Nudge)
    analysis = []
    
    if data.family_kidney == 1.0 or data.family_hypertension == 1.0 or data.family_diabetes == 1.0:
        analysis.append({"icon": "🧬", "title": "Di truyền", "desc": "Tiền sử bệnh lý gia đình làm tăng rủi ro. Bạn nên siêu âm thận định kỳ."})
    if data.bmi > 25:
        analysis.append({"icon": "⚖️", "title": "Thừa cân", "desc": f"Chỉ số BMI {data.bmi:.1f} đang gây áp lực lớn lên chức năng lọc của cầu thận."})
    if data.sleep < 6:
        analysis.append({"icon": "😴", "title": "Thiếu ngủ", "desc": "Ngủ ít cản trở quá trình đào thải độc tố tự nhiên của cơ thể vào ban đêm."})
    if data.diet < 5:
        analysis.append({"icon": "🍔", "title": "Ăn uống", "desc": "Chế độ ăn mặn và nhiều dầu mỡ làm tăng huyết áp, phá hủy các mạch máu nhỏ trong thận."})
    if data.smoking > 0:
        analysis.append({"icon": "🚬", "title": "Thuốc lá", "desc": "Nicotine làm co thắt mạch máu, làm giảm lưu lượng máu nuôi dưỡng thận."})
    if data.alcohol >= 5:
        analysis.append({"icon": "🍷", "title": "Rượu bia", "desc": "Cồn làm mất nước và ép thận phải hoạt động quá tải để cân bằng điện giải."})
    if data.nsaids >= 5:
        analysis.append({"icon": "💊", "title": "Thuốc giảm đau", "desc": "Lạm dụng NSAIDs có nguy cơ rất cao gây suy thận cấp tính do ngộ độc thuốc."})
    if data.water == 0.0:
        analysis.append({"icon": "🚰", "title": "Nguồn nước", "desc": "Nước chưa qua xử lý có thể chứa kim loại nặng tích tụ dần trong thận."})

    # Tính toán điểm phạt (Penalty) dựa trên số lượng thói quen xấu
    # Mỗi thói quen xấu làm giảm 10 điểm eGFR để AI phản ứng nhạy hơn với lối sống
    penalty = len(analysis) * 10.0 

    # 2. Đưa dữ liệu qua Giai đoạn 1: Nội suy chỉ số máu
    input_df = pd.DataFrame([[
        data.age, data.gender, data.bmi, data.smoking, data.alcohol, 
        data.physical, data.diet, data.sleep,
        data.family_kidney, data.family_hypertension, data.family_diabetes,
        data.nsaids, data.water, data.checkups
    ]], columns=['Age', 'Gender', 'BMI', 'Smoking', 'AlcoholConsumption', 
                 'PhysicalActivity', 'DietQuality', 'SleepQuality',
                 'FamilyHistoryKidneyDisease', 'FamilyHistoryHypertension', 
                 'FamilyHistoryDiabetes', 'NSAIDsUse', 'WaterQuality', 'MedicalCheckupsFrequency'])
    
    input_scaled = b2m_scaler.transform(input_df)
    medical_preds = b2m_model.predict(input_scaled)[0]
    
    egfr_adjusted = max(15.0, medical_preds[0] - penalty)
    
    # 3. Đưa chỉ số nội suy qua Giai đoạn 2: Cảnh báo rủi ro CKD
    med_df = pd.DataFrame([[
        data.age, data.gender, data.bmi, 
        egfr_adjusted, medical_preds[1], medical_preds[2]
    ]], columns=['Age', 'Gender', 'BMI', 'eGFR', 'Serum_Creatinine', 'Systolic_BP'])
    
    med_scaled = m2r_scaler.transform(med_df)
    risk_encoded = m2r_model.predict(med_scaled)[0]
    risk_label = le.inverse_transform([risk_encoded])[0]
    
    # Việt hóa kết quả
    risk_dict = {
        'Minimal Risk': 'Rất Thấp (Khỏe mạnh)',
        'Low Risk': 'Nhẹ (Cần lưu ý)',
        'Moderate Risk': 'Trung Bình',
        'High Risk': 'Cao (Cần theo dõi)',
        'Very High Risk': 'Rất Cao (Khuyên khám lâm sàng)'
    }
    # Thêm kết luận tổng quan khớp tuyệt đối với Mức độ rủi ro lên đầu danh sách
    if risk_label == 'Minimal Risk':
        analysis.insert(0, {"icon": "✨", "title": "Rất Tốt", "desc": "Lối sống hiện tại của bạn đang bảo vệ thận rất tốt. Hãy tiếp tục duy trì!"})
    elif risk_label == 'Low Risk':
        analysis.insert(0, {"icon": "ℹ️", "title": "Khá Ổn", "desc": "Sức khỏe thận của bạn ở mức an toàn, nhưng vẫn có nguy cơ nhẹ. Cần chú ý cải thiện thói quen."})
    elif risk_label == 'Moderate Risk':
        analysis.insert(0, {"icon": "⚠️", "title": "Cảnh Báo", "desc": "AI phát hiện rủi ro suy giảm chức năng thận ở mức trung bình dựa trên thói quen của bạn."})
    else:
        analysis.insert(0, {"icon": "🚨", "title": "Nguy Hiểm", "desc": "Lối sống hiện tại đang tàn phá chức năng thận của bạn. Cần thay đổi ngay lập tức!"})
        
    if data.age >= 50:
        analysis.append({"icon": "⏳", "title": "Tuổi tác", "desc": f"Ở độ tuổi {int(data.age)}, chức năng lọc của thận suy giảm tự nhiên."})
        
    # --- TÍNH TOÁN SHAP XAI (EXPLAINABLE AI) ---
    shap_data = []
    
    # 1. SHAP cho Giai đoạn 2 (Y tế -> Rủi ro)
    m2r_sv = m2r_explainer.shap_values(med_scaled)[0, :, risk_encoded]
    med_features = ["Tuổi tác", "Giới tính", "BMI", "Độ lọc cầu thận (eGFR)", "Creatinine Huyết thanh", "Huyết áp Tâm thu"]
    med_values = [
        f"{data.age}", "Nam" if data.gender == 1 else "Nữ", f"{data.bmi:.1f}", 
        f"{egfr_adjusted:.1f} mL/min", f"{medical_preds[1]:.2f} mg/dL", f"{medical_preds[2]:.0f} mmHg"
    ]
    
    is_bad_risk = risk_label in ['Moderate Risk', 'High Risk', 'Very High Risk']
    
    for i in range(len(med_features)):
        if abs(m2r_sv[i]) < 0.001: continue
        is_positive_risk = bool((m2r_sv[i] > 0) if is_bad_risk else (m2r_sv[i] < 0))
        shap_data.append({
            "feature": med_features[i], "value": med_values[i],
            "impact": abs(float(m2r_sv[i])), "is_positive_risk": is_positive_risk
        })
        
    # 2. SHAP cho Giai đoạn 1 (Hành vi -> eGFR)
    b2m_sv = b2m_explainer.shap_values(input_scaled)[0, :, 0]
    b2m_features = ["Tuổi", "Giới", "BMI", "Thuốc lá", "Rượu bia", "Vận động", "Ăn uống", "Giấc ngủ", 
                    "Di truyền Thận", "Di truyền HA", "Di truyền Tiểu đường", "Lạm dụng NSAIDs", "Nguồn nước", "Khám định kỳ"]
    b2m_values = ["", "", "", 
        "Có" if data.smoking > 0 else "Không", "Có" if data.alcohol >= 5 else "Ít/Không",
        f"Kém" if data.physical < 5 else "Tốt", f"Kém" if data.diet < 5 else "Tốt", f"Kém" if data.sleep < 6 else "Tốt",
        "Có" if data.family_kidney > 0 else "Không", "Có" if data.family_hypertension > 0 else "Không",
        "Có" if data.family_diabetes > 0 else "Không", "Có" if data.nsaids >= 5 else "Không",
        "Kém" if data.water == 0 else "Sạch", "Thường xuyên" if data.checkups > 0 else "Ít/Không"
    ]
    
    for i in range(3, len(b2m_features)): # Bỏ qua Tuổi, Giới, BMI ở Giai đoạn 1 vì đã lấy ở GĐ 2
        if abs(b2m_sv[i]) < 0.001: continue
        shap_data.append({
            "feature": b2m_features[i], "value": b2m_values[i],
            "impact": abs(float(b2m_sv[i])), "is_positive_risk": bool(b2m_sv[i] < 0) # Làm giảm eGFR -> Đỏ
        })
        
    # Sắp xếp và lấy Top 7 yếu tố ảnh hưởng mạnh nhất
    shap_data.sort(key=lambda x: x['impact'], reverse=True)
    shap_data = shap_data[:7]
    
    # Chuẩn hóa Impact [0.15 - 0.9] để vẽ biểu đồ Flutter
    if shap_data:
        max_impact = shap_data[0]['impact']
        for item in shap_data:
            item['impact'] = (item['impact'] / max_impact) * 0.75 + 0.15
            
    return {
        "risk_level": risk_dict.get(risk_label, risk_label),
        "medical_estimates": {
            "eGFR": round(egfr_adjusted, 1),
            "Creatinine": round(medical_preds[1], 2),
            "Systolic_BP": round(medical_preds[2], 0)
        },
        "analysis_list": analysis,
        "shap_data": shap_data
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8000)
