import re
import os

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\api_server.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# I need to add model loading for the symptom model at the top of the file
model_loading = """
import joblib
import json
import numpy as np

# Load Symptom Screening Model
SYMPTOM_MODEL_PATH = BASE_DIR / "models" / "symptom_to_diagnosis_model.pkl"
SYMPTOM_FEATURES_PATH = BASE_DIR / "models" / "symptom_feature_names.pkl"
SYMPTOM_METADATA_PATH = BASE_DIR / "models" / "symptom_model_metadata.json"

symptom_model = None
symptom_features = []
symptom_metadata = {}

if SYMPTOM_MODEL_PATH.exists() and SYMPTOM_FEATURES_PATH.exists():
    try:
        symptom_model = joblib.load(SYMPTOM_MODEL_PATH)
        symptom_features = joblib.load(SYMPTOM_FEATURES_PATH)
        if SYMPTOM_METADATA_PATH.exists():
            with open(SYMPTOM_METADATA_PATH, "r", encoding="utf-8") as fm:
                symptom_metadata = json.load(fm)
    except Exception as e:
        print(f"Error loading symptom model: {e}")
"""

if "SYMPTOM_MODEL_PATH =" not in code:
    code = code.replace("import joblib", model_loading)

# Now, I need to replace the /predict/symptoms endpoint logic
old_symptoms_regex = r'@app\.post\("/predict/symptoms"\)\ndef predict_symptoms\((.*?)\):.*?return \{.*?\n    \}'

new_symptoms = """@app.post("/predict/symptoms")
def predict_symptoms(\\1):
    symptoms = req.symptoms
    
    # 1. Map to Model Features
    edema = symptoms.get("edema", 0)
    fatigue = symptoms.get("fatigue", 0)
    itchy_skin = symptoms.get("itchy_skin", 0)
    history_uti = symptoms.get("history_uti", 0)
    known_hypertension = symptoms.get("known_hypertension", 0)
    foamy_urine_proxy = symptoms.get("foamy_urine", 0)
    nausea_vomiting = symptoms.get("nausea_vomiting", 0)
    muscle_cramps = symptoms.get("muscle_cramps", 0)
    previous_aki = symptoms.get("previous_aki", 0)
    
    # 2. Weighted Heuristics for non-dataset symptoms
    nocturia = symptoms.get("nocturia", 0) * 1.0
    brain_fog = symptoms.get("brain_fog", 0) * 0.5
    flank_pain = symptoms.get("flank_pain", 0) * 0.75
    urine_output_change = symptoms.get("urine_output_change", 0) * 1.25
    
    # Slight heuristic bonus for dataset symptoms just in case ML is weak
    heuristic_bonus = (foamy_urine_proxy * 1.5) + (edema * 1.5) + (known_hypertension * 1.5)
    
    total_heuristic_weight = nocturia + brain_fog + flank_pain + urine_output_change + heuristic_bonus
    max_possible_weight = 1.0 + 0.5 + 0.75 + 1.25 + 1.5 + 1.5 + 1.5
    heuristic_score = min(total_heuristic_weight / max_possible_weight, 1.0)
    
    symptom_factors = []
    
    model_available = False
    ml_probability = 0.0
    hybrid_score = 0.0
    method = "weighted_heuristic_fallback"
    
    if symptom_model is not None and len(symptom_features) > 0:
        model_available = True
        method = "hybrid_ml_plus_weighted_heuristic"
        
        feature_dict = {
            'edema': edema,
            'fatigue': fatigue,
            'itchy_skin': itchy_skin,
            'history_uti': history_uti,
            'known_hypertension': known_hypertension,
            'foamy_urine_proxy': foamy_urine_proxy,
            'nausea_vomiting': nausea_vomiting,
            'muscle_cramps': muscle_cramps,
            'previous_aki': previous_aki
        }
        
        input_array = np.array([[feature_dict.get(f, 0) for f in symptom_features]])
        
        try:
            if hasattr(symptom_model, "predict_proba"):
                ml_probability = symptom_model.predict_proba(input_array)[0][1]
            else:
                ml_probability = float(symptom_model.predict(input_array)[0])
                
            hybrid_score = 0.7 * ml_probability + 0.3 * heuristic_score
        except Exception as e:
            model_available = False
            hybrid_score = heuristic_score
            method = "weighted_heuristic_fallback"
    else:
        hybrid_score = heuristic_score
        
    if hybrid_score >= 0.70:
        risk_label = "High Risk"
    elif hybrid_score >= 0.40:
        risk_label = "Moderate Risk"
    else:
        risk_label = "Low Risk"
        
    for sym, val in symptoms.items():
        if val > 0:
            if sym in ['edema', 'fatigue', 'itchy_skin', 'history_uti', 'known_hypertension', 'foamy_urine']:
                symptom_factors.append({
                    "name": sym,
                    "value": val,
                    "source": "dataset_model",
                    "weight": 1.5,
                    "interpretation": f"Triệu chứng {sym} được học bởi ML và cảnh báo nguy cơ."
                })
            else:
                symptom_factors.append({
                    "name": sym,
                    "value": val,
                    "source": "weighted_heuristic",
                    "weight": 1.0,
                    "interpretation": f"Triệu chứng {sym} được tính điểm bằng luật trọng số."
                })
                
    explanation = "Dựa trên các triệu chứng bạn cung cấp, hệ thống đã cập nhật hồ sơ nguy cơ bằng mô hình sàng lọc triệu chứng kết hợp luật trọng số. Đây không phải chẩn đoán y khoa; bạn nên tiếp tục nhập chỉ số xét nghiệm nếu có."
    
    ctx = req.workflow_context
    if not ctx:
        ctx = _behavior_workflow_context(req.user_id, risk_label, hybrid_score)
        
    ctx["symptom_input"] = symptoms
    ctx["symptom_screening"] = {
        "method": method,
        "model_available": model_available,
        "ml_probability": float(ml_probability),
        "heuristic_score": float(heuristic_score),
        "hybrid_score": float(hybrid_score),
        "risk_label": risk_label,
        "factors": symptom_factors
    }
    
    if "symptoms" not in ctx.get("steps_completed", []):
        ctx["steps_completed"].append("symptoms")
        
    if "model_outputs" not in ctx:
        ctx["model_outputs"] = []
        
    ctx["model_outputs"].append({
        "step": "symptoms",
        "risk_label": risk_label,
        "risk_score": float(hybrid_score),
        "method": method
    })
    
    ctx["next_step"] = "medical"
    
    return {
        "risk_score": float(hybrid_score),
        "risk_label": risk_label,
        "confidence": float(hybrid_score),
        "method": method,
        "model_available": model_available,
        "ml_probability": float(ml_probability),
        "heuristic_score": float(heuristic_score),
        "symptom_factors": symptom_factors,
        "workflow_context": ctx,
        "next_step": "medical",
        "explanation": explanation,
        "recommendations": []
    }"""

code = re.sub(old_symptoms_regex, new_symptoms, code, flags=re.DOTALL)

# Add symptom_module to /research/summary
# First, read the /research/summary block
research_regex = r'@app\.get\("/research/summary"\)\ndef research_summary\(\):(.*?)return \{(.*?)\n    \}'
match = re.search(research_regex, code, flags=re.DOTALL)
if match:
    func_body = match.group(1)
    ret_body = match.group(2)
    
    # add symptom reading to func_body
    symptom_reading = """
    symptom_metrics = read_csv_if_exists("symptom_model_metrics.csv")
    symptom_per_class = read_csv_if_exists("symptom_per_class_metrics.csv")
    
    for fig in ["symptom_confusion_matrix.png", "symptom_feature_importance.png"]:
        if (figures_dir / fig).exists():
            figures[fig.replace(".png", "")] = f"reports/figures/{fig}"
            
    symptom_module = {
        "method": "Hybrid ML + Weighted Heuristic",
        "dataset": "Hanh_vi/Chronic_Kidney_Dsease_data.csv",
        "model_available": len(symptom_metrics) > 0,
        "learned_features": ["edema", "fatigue", "itchy_skin", "history_uti", "known_hypertension", "foamy_urine_proxy", "nausea_vomiting", "muscle_cramps", "previous_aki"],
        "heuristic_features": ["nocturia", "brain_fog", "flank_pain", "urine_output_change"],
        "metrics": symptom_metrics,
        "notes": [
            "Symptoms available in the dataset are handled by ML.",
            "Symptoms not directly available are handled by transparent weighted rules.",
            "This module supports screening only, not diagnosis."
        ]
    }
    """
    
    if "symptom_module = {" not in code:
        # We need to insert this before return
        new_func_body = func_body.replace("return {", symptom_reading + "\n    return {")
        new_ret_body = ret_body + ',\n        "symptom_module": symptom_module'
        
        # reconstruct
        new_research = f'@app.get("/research/summary")\ndef research_summary():{new_func_body}return {{{new_ret_body}\n    }}'
        code = code.replace(match.group(0), new_research)


with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

print("API Server patched successfully.")
