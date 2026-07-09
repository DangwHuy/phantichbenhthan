import sys
import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\api_server.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# 1. Update _behavior_workflow_context
new_behavior_context = """def _behavior_workflow_context(data, medical_estimates, risk_label):
    import uuid
    from datetime import datetime
    return {
        "session_id": str(uuid.uuid4()),
        "steps_completed": ["behavior"],
        "behavior_input": data.dict(),
        "symptom_input": {},
        "medical_input": {},
        "inferred_medical_estimates": medical_estimates,
        "model_outputs": [{"step": "behavior", "risk_label": risk_label}],
        "risk_factors": [],
        "protective_factors": [],
        "next_step": "symptoms",
        "created_at": datetime.now().isoformat()
    }"""
code = re.sub(
    r'def _behavior_workflow_context.*?return \{.*?\}',
    new_behavior_context,
    code,
    flags=re.DOTALL
)

# 2. Add SymptomInput
symptom_input_code = """
class SymptomInput(BaseModel):
    nocturia: int = 0
    foamy_urine: int = 0
    edema: int = 0
    fatigue: int = 0
    brain_fog: int = 0
    itchy_skin: int = 0
    known_hypertension: int = 0
    flank_pain: int = 0
    urine_output_change: int = 0
    history_uti: int = 0
    workflow_context: dict[str, Any] | None = None
"""
code = code.replace("class MedicalInput(BaseModel):", symptom_input_code + "\nclass MedicalInput(BaseModel):")

# 3. Add new endpoints
new_endpoints = """
@app.post("/predict/symptoms")
def predict_symptoms(data: SymptomInput, lang: str = "vi"):
    ctx = data.workflow_context or {}
    symptoms = data.dict(exclude={"workflow_context"})
    ctx["symptom_input"] = symptoms
    if "symptoms" not in ctx.get("steps_completed", []):
        ctx.setdefault("steps_completed", []).append("symptoms")
    
    score = sum(symptoms.values())
    
    # Do not conclude a disease, just add to risk context
    symp_risk = "Low Risk"
    if score >= 4:
        symp_risk = "High Risk"
    elif score >= 2:
        symp_risk = "Moderate Risk"
        
    ctx.setdefault("model_outputs", []).append({"step": "symptoms", "risk_label": symp_risk})
    ctx["next_step"] = "medical"
    
    return {
        "risk_score": score,
        "risk_label": symp_risk,
        "confidence": 0.75,
        "workflow_context": ctx,
        "next_step": "medical",
        "explanation": "Dựa trên triệu chứng, chúng tôi đã cập nhật hồ sơ nguy cơ của bạn. Đây chỉ là sàng lọc, không phải chẩn đoán y khoa." if lang == "vi" else "Based on symptoms, we updated your risk profile. This is screening, not a medical diagnosis.",
        "recommendations": []
    }

@app.post("/workflow/summary")
def workflow_summary(ctx: dict[str, Any]):
    return {"status": "success", "summary": ctx}

@app.post("/recommendations/action-plan")
def action_plan(ctx: dict[str, Any], lang: str = "vi"):
    outputs = ctx.get("model_outputs", [])
    risk = "Low Risk"
    for out in reversed(outputs):
        if "risk_label" in out:
            risk = out["risk_label"]
            break
            
    is_vi = (lang == "vi")
    
    plan = {
        "7_days": [],
        "30_days": [],
        "when_to_see_doctor": "",
        "recommended_tests": [],
        "lifestyle_advice": []
    }
    
    if risk in ["Very High Risk", "High Risk"]:
        plan["7_days"].append("Đặt lịch khám chuyên khoa thận ngay" if is_vi else "Schedule a nephrology appointment immediately")
        plan["30_days"].append("Theo dõi huyết áp hằng ngày" if is_vi else "Monitor blood pressure daily")
        plan["when_to_see_doctor"] = "Càng sớm càng tốt" if is_vi else "As soon as possible"
        plan["recommended_tests"] = ["eGFR", "Creatinine", "UACR", "Huyết áp"] if is_vi else ["eGFR", "Creatinine", "UACR", "Blood Pressure"]
    elif risk == "Moderate Risk":
        plan["7_days"].append("Thay đổi chế độ ăn giảm muối" if is_vi else "Change to a low-salt diet")
        plan["30_days"].append("Lên lịch xét nghiệm cơ bản" if is_vi else "Schedule basic lab tests")
        plan["when_to_see_doctor"] = "Trong vòng 1-2 tháng tới" if is_vi else "Within the next 1-2 months"
        plan["recommended_tests"] = ["Creatinine", "Tổng phân tích nước tiểu"] if is_vi else ["Creatinine", "Urinalysis"]
    else:
        plan["7_days"].append("Duy trì uống đủ nước" if is_vi else "Maintain adequate hydration")
        plan["30_days"].append("Tập thể dục đều đặn" if is_vi else "Exercise regularly")
        plan["when_to_see_doctor"] = "Khám sức khỏe định kỳ hàng năm" if is_vi else "Annual health checkup"
        plan["recommended_tests"] = ["Chỉ số cơ bản khi khám định kỳ"] if is_vi else ["Basic indices during annual checkup"]
        
    plan["lifestyle_advice"] = [
        "Uống đủ nước, không nhịn tiểu" if is_vi else "Drink enough water, do not hold urine",
        "Giảm lượng muối trong bữa ăn" if is_vi else "Reduce salt intake",
        "Hạn chế sử dụng thuốc giảm đau NSAIDs khi không cần thiết" if is_vi else "Limit NSAID painkillers if unnecessary"
    ]
    
    return {"action_plan": plan, "risk_level": risk}

"""
code = code.replace('if __name__ == "__main__":', new_endpoints + '\nif __name__ == "__main__":')

# 4. Update predict_medical to update workflow context
update_medical = """
    ctx = data.behavior_context or {}
    if ctx:
        ctx["medical_input"] = data.dict(exclude={"behavior_context"})
        if "medical" not in ctx.get("steps_completed", []):
            ctx.setdefault("steps_completed", []).append("medical")
        ctx.setdefault("model_outputs", []).append({"step": "medical", "risk_label": risk_label})
        ctx["next_step"] = "action_plan"
"""
code = code.replace(
    'shap_data = _scale_shap_data(_medical_shap_data(med_scaled, risk_encoded, risk_label, med_values, lang))',
    'shap_data = _scale_shap_data(_medical_shap_data(med_scaled, risk_encoded, risk_label, med_values, lang))\n' + update_medical
)

code = code.replace('"workflow_context": data.behavior_context,', '"workflow_context": ctx if ctx else data.behavior_context,')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

print("Backend patch successfully applied!")
