from pathlib import Path
from typing import Any


import joblib
import json
import numpy as np

import pandas as pd
import shap
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel


app = FastAPI(title="CKD Risk AI API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

BASE_DIR = Path(__file__).resolve().parent
MODEL_DIR = BASE_DIR / "models"

print("[+] Loading AI models...")
b2m_model = joblib.load(MODEL_DIR / "behavior_to_medical_model.pkl")
b2m_scaler = joblib.load(MODEL_DIR / "scaler.pkl")

m2r_model = joblib.load(MODEL_DIR / "medical_to_risk_model.pkl")
m2r_scaler = joblib.load(MODEL_DIR / "risk_scaler.pkl")
le = joblib.load(MODEL_DIR / "risk_label_encoder.pkl")

b2m_explainer = shap.TreeExplainer(b2m_model)
m2r_explainer = shap.TreeExplainer(m2r_model)

# Load Symptom Screening Model
SYMPTOM_MODEL_PATH = MODEL_DIR / "symptom_to_diagnosis_model.pkl"
SYMPTOM_FEATURES_PATH = MODEL_DIR / "symptom_feature_names.pkl"
SYMPTOM_METADATA_PATH = MODEL_DIR / "symptom_model_metadata.json"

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

print("[+] API is ready.")


BEHAVIOR_COLUMNS = [
    "Age",
    "Gender",
    "BMI",
    "Smoking",
    "AlcoholConsumption",
    "PhysicalActivity",
    "DietQuality",
    "SleepQuality",
    "FamilyHistoryKidneyDisease",
    "FamilyHistoryHypertension",
    "FamilyHistoryDiabetes",
    "NSAIDsUse",
    "WaterQuality",
    "MedicalCheckupsFrequency",
]

MEDICAL_COLUMNS = [
    "Age",
    "Gender",
    "BMI",
    "eGFR",
    "Serum_Creatinine",
    "Systolic_BP",
]

RISK_DISPLAY = {
    "vi": {
        "Minimal Risk": "Rất thấp (Khỏe mạnh)",
        "Low Risk": "Nhẹ (Cần lưu ý)",
        "Moderate Risk": "Trung bình",
        "High Risk": "Cao (Cần theo dõi)",
        "Very High Risk": "Rất cao (Khuyến khám lâm sàng)",
    },
    "en": {
        "Minimal Risk": "Minimal Risk (Healthy)",
        "Low Risk": "Low Risk (Caution)",
        "Moderate Risk": "Moderate Risk",
        "High Risk": "High Risk (Needs Monitoring)",
        "Very High Risk": "Very High Risk (Clinical Checkup)",
    }
}


class BehaviorInput(BaseModel):
    age: float
    bmi: float
    sleep: float
    diet: float
    physical: float
    gender: int = 0
    smoking: float = 0.0
    alcohol: float = 0.0
    family_kidney: float = 0.0
    family_hypertension: float = 0.0
    family_diabetes: float = 0.0
    nsaids: float = 0.0
    water: float = 0.0
    checkups: float = 0.0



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

class MedicalInput(BaseModel):
    age: float
    gender: int = 0
    bmi: float
    egfr: float
    creatinine: float
    systolic_bp: float
    behavior_context: dict[str, Any] | None = None


def _normalize_shap_values(raw_values, row_index=0, class_index=None, output_index=None):
    if isinstance(raw_values, list):
        index = class_index if class_index is not None else output_index or 0
        return raw_values[index][row_index]

    if getattr(raw_values, "ndim", 0) == 3:
        if class_index is not None:
            return raw_values[row_index, :, class_index]
        output_index = output_index or 0
        return raw_values[row_index, :, output_index]

    return raw_values[row_index]


def _scale_shap_data(shap_data):
    shap_data.sort(key=lambda item: item["impact"], reverse=True)
    shap_data = shap_data[:7]
    if shap_data:
        max_impact = shap_data[0]["impact"]
        if max_impact > 0:
            for item in shap_data:
                item["impact"] = (item["impact"] / max_impact) * 0.75 + 0.15
    return shap_data


def _predict_medical_risk(med_df):
    med_scaled = m2r_scaler.transform(med_df)
    risk_encoded = int(m2r_model.predict(med_scaled)[0])
    risk_label = le.inverse_transform([risk_encoded])[0]
    return med_scaled, risk_encoded, risk_label


def _behavior_workflow_context(data, medical_estimates, risk_label):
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
    }


def _medical_shap_data(med_scaled, risk_encoded, risk_label, med_values, lang="vi"):
    raw_values = m2r_explainer.shap_values(med_scaled)
    values = _normalize_shap_values(raw_values, class_index=risk_encoded)

    if lang == "en":
        features = [
            "Age",
            "Gender",
            "BMI",
            "eGFR",
            "Creatinine",
            "Systolic BP",
        ]
    else:
        features = [
            "Tuoi tac",
            "Gioi tinh",
            "BMI",
            "eGFR",
            "Creatinine",
            "Huyet ap tam thu",
        ]
    is_bad_risk = risk_label in ["Moderate Risk", "High Risk", "Very High Risk"]
    shap_data = []

    for index, feature in enumerate(features):
        impact = float(values[index])
        if abs(impact) < 0.001:
            continue

        shap_data.append(
            {
                "feature": feature,
                "value": med_values[index],
                "impact": abs(impact),
                "is_positive_risk": bool((impact > 0) if is_bad_risk else (impact < 0)),
            }
        )

    return shap_data


def _medical_recommendations(data, lang="vi"):
    if lang == "en":
        recommendations = [
            {
                "title": "eGFR Index",
                "desc": (
                    f"Current eGFR is {data.egfr:.1f} mL/min. "
                    + (
                        "This indicates declining kidney filtration function, consult a doctor."
                        if data.egfr < 60
                        else "This level is relatively stable, maintain a healthy lifestyle."
                    )
                ),
            },
            {
                "title": "Serum Creatinine",
                "desc": (
                    f"Current Creatinine is {data.creatinine:.2f} mg/dL. "
                    + (
                        "High index may relate to reduced kidney function."
                        if data.creatinine > 1.2
                        else "The index is within a safe threshold."
                    )
                ),
            },
            {
                "title": "Systolic Blood Pressure",
                "desc": (
                    f"Current Systolic BP is {data.systolic_bp:.0f} mmHg. "
                    + (
                        "High blood pressure increases pressure on small blood vessels in the kidneys."
                        if data.systolic_bp >= 130
                        else "Good blood pressure helps protect kidney function."
                    )
                ),
            },
        ]
        if data.age >= 50:
            recommendations.append(
                {
                    "title": "Age",
                    "desc": f"At age {int(data.age)}, kidney filtration function tends to decline naturally.",
                }
            )
    else:
        recommendations = [
            {
                "title": "Chi so eGFR",
                "desc": (
                    f"eGFR hien tai la {data.egfr:.1f} mL/min. "
                    + (
                        "Muc nay cho thay chuc nang loc cua than dang suy giam, nen theo doi voi bac si."
                        if data.egfr < 60
                        else "Muc nay tuong doi on dinh, tiep tuc duy tri loi song lanh manh."
                    )
                ),
            },
            {
                "title": "Creatinine huyet thanh",
                "desc": (
                    f"Creatinine hien tai la {data.creatinine:.2f} mg/dL. "
                    + (
                        "Chi so cao co the lien quan den giam chuc nang than."
                        if data.creatinine > 1.2
                        else "Chi so dang nam trong nguong kha an toan."
                    )
                ),
            },
            {
                "title": "Huyet ap tam thu",
                "desc": (
                    f"Huyet ap tam thu hien tai la {data.systolic_bp:.0f} mmHg. "
                    + (
                        "Huyet ap cao lam tang ap luc len mach mau nho trong than."
                        if data.systolic_bp >= 130
                        else "Huyet ap tot giup bao ve chuc nang than."
                    )
                ),
            },
        ]

        if data.age >= 50:
            recommendations.append(
                {
                    "title": "Tuoi tac",
                    "desc": f"O do tuoi {int(data.age)}, chuc nang loc cua than co xu huong giam tu nhien.",
                }
            )

    return recommendations


def _behavior_analysis(data, lang="vi"):
    analysis = []

    if data.family_kidney == 1.0 or data.family_hypertension == 1.0 or data.family_diabetes == 1.0:
        analysis.append(
            {
                "icon": "DNA",
                "title": "Di truyen" if lang == "vi" else "Genetics",
                "desc": "Tien su benh ly gia dinh lam tang rui ro. Ban nen kham dinh ky." if lang == "vi" else "Family medical history increases risk. Regular checkups advised.",
            }
        )
    if data.bmi > 25:
        analysis.append(
            {
                "icon": "BMI",
                "title": "Thua can" if lang == "vi" else "Overweight",
                "desc": f"BMI {data.bmi:.1f} co the lam tang ap luc len chuc nang loc cua than." if lang == "vi" else f"BMI {data.bmi:.1f} may increase pressure on kidney filtration.",
            }
        )
    if data.sleep < 6:
        analysis.append(
            {
                "icon": "ZZZ",
                "title": "Thieu ngu" if lang == "vi" else "Lack of Sleep",
                "desc": "Ngu qua it co the anh huong den qua trinh hoi phuc va dao thai cua co the." if lang == "vi" else "Too little sleep can affect the body's recovery and elimination process.",
            }
        )
    if data.diet < 5:
        analysis.append(
            {
                "icon": "Food",
                "title": "An uong" if lang == "vi" else "Diet",
                "desc": "Che do an kem lanh manh co the lam tang huyet ap va anh huong mach mau nho trong than." if lang == "vi" else "Unhealthy diet can increase blood pressure and affect small kidney vessels.",
            }
        )
    if data.smoking > 0:
        analysis.append(
            {
                "icon": "Smoke",
                "title": "Thuoc la" if lang == "vi" else "Smoking",
                "desc": "Nicotine lam co mach mau va co the giam luu luong mau den than." if lang == "vi" else "Nicotine constricts blood vessels and may reduce blood flow to the kidneys.",
            }
        )
    if data.alcohol >= 5:
        analysis.append(
            {
                "icon": "Alcohol",
                "title": "Ruou bia" if lang == "vi" else "Alcohol",
                "desc": "Uong nhieu ruou bia co the lam than phai hoat dong qua tai." if lang == "vi" else "Excessive alcohol consumption overworks the kidneys.",
            }
        )
    if data.nsaids >= 5:
        analysis.append(
            {
                "icon": "Pill",
                "title": "Thuoc giam dau" if lang == "vi" else "Painkillers",
                "desc": "Lam dung NSAIDs co the gay hai cho than, nhat la khi dung keo dai." if lang == "vi" else "NSAIDs abuse can harm the kidneys, especially with long-term use.",
            }
        )
    if data.water == 0.0:
        analysis.append(
            {
                "icon": "Water",
                "title": "Nguon nuoc" if lang == "vi" else "Water Quality",
                "desc": "Nguon nuoc kem chat luong co the lam tang ganh nang dao thai cua than." if lang == "vi" else "Poor water quality can increase the kidney's elimination burden.",
            }
        )

    return analysis


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/predict/medical")
def predict_medical(data: MedicalInput, lang: str = "vi"):
    med_df = pd.DataFrame(
        [[data.age, data.gender, data.bmi, data.egfr, data.creatinine, data.systolic_bp]],
        columns=MEDICAL_COLUMNS,
    )
    med_scaled, risk_encoded, risk_label = _predict_medical_risk(med_df)
    med_values = [
        f"{data.age:.0f}",
        ("Nam" if data.gender == 0 else "Nu") if lang == "vi" else ("Male" if data.gender == 0 else "Female"),
        f"{data.bmi:.1f}",
        f"{data.egfr:.1f} mL/min",
        f"{data.creatinine:.2f} mg/dL",
        f"{data.systolic_bp:.0f} mmHg",
    ]

    shap_data = _scale_shap_data(_medical_shap_data(med_scaled, risk_encoded, risk_label, med_values, lang))

    ctx = data.behavior_context or {}
    if ctx:
        ctx["medical_input"] = data.dict(exclude={"behavior_context"})
        if "medical" not in ctx.get("steps_completed", []):
            ctx.setdefault("steps_completed", []).append("medical")
        ctx.setdefault("model_outputs", []).append({"step": "medical", "risk_label": risk_label})
        ctx["next_step"] = "action_plan"


    return {
        "risk_level": RISK_DISPLAY.get(lang, RISK_DISPLAY["vi"]).get(risk_label, risk_label),
        "risk_label": risk_label,
        "medical_estimates": {
            "eGFR": round(data.egfr, 1),
            "Creatinine": round(data.creatinine, 2),
            "Systolic_BP": round(data.systolic_bp, 0),
        },
        "recommendations": _medical_recommendations(data, lang),
        "shap_data": shap_data,
        "workflow_context": ctx if ctx else data.behavior_context,
    }


@app.post("/predict/behavior")
def predict_behavior(data: BehaviorInput, lang: str = "vi"):
    analysis = _behavior_analysis(data, lang)
    penalty = len(analysis) * 10.0

    input_df = pd.DataFrame(
        [
            [
                data.age,
                data.gender,
                data.bmi,
                data.smoking,
                data.alcohol,
                data.physical,
                data.diet,
                data.sleep,
                data.family_kidney,
                data.family_hypertension,
                data.family_diabetes,
                data.nsaids,
                data.water,
                data.checkups,
            ]
        ],
        columns=BEHAVIOR_COLUMNS,
    )

    input_scaled = b2m_scaler.transform(input_df)
    medical_preds = b2m_model.predict(input_scaled)[0]
    egfr_adjusted = max(15.0, medical_preds[0] - penalty)

    med_df = pd.DataFrame(
        [[data.age, data.gender, data.bmi, egfr_adjusted, medical_preds[1], medical_preds[2]]],
        columns=MEDICAL_COLUMNS,
    )
    med_scaled, risk_encoded, risk_label = _predict_medical_risk(med_df)

    if risk_label == "Minimal Risk":
        analysis.insert(
            0,
            {
                "icon": "OK",
                "title": "Rat tot" if lang == "vi" else "Excellent",
                "desc": "Loi song hien tai dang bao ve than kha tot. Hay tiep tuc duy tri." if lang == "vi" else "Current lifestyle protects kidneys well. Keep it up.",
            },
        )
    elif risk_label == "Low Risk":
        analysis.insert(
            0,
            {
                "icon": "Info",
                "title": "Kha on" if lang == "vi" else "Fair",
                "desc": "Rui ro hien tai o muc thap, nhung van nen duy tri kham suc khoe dinh ky." if lang == "vi" else "Current risk is low, but regular health checkups are advised.",
            },
        )
    elif risk_label == "Moderate Risk":
        analysis.insert(
            0,
            {
                "icon": "Warn",
                "title": "Canh bao" if lang == "vi" else "Warning",
                "desc": "AI phat hien rui ro trung binh dua tren ho so hien tai." if lang == "vi" else "AI detected moderate risk based on current profile.",
            },
        )
    else:
        analysis.insert(
            0,
            {
                "icon": "High",
                "title": "Nguy co cao" if lang == "vi" else "High Risk",
                "desc": "Ho so hien tai co nhieu yeu to bat loi. Nen di kham va xet nghiem som." if lang == "vi" else "Current profile has many adverse factors. Early checkup and testing advised.",
            },
        )

    if data.age >= 50:
        analysis.append(
            {
                "icon": "Age",
                "title": "Tuoi tac" if lang == "vi" else "Age",
                "desc": f"O do tuoi {int(data.age)}, chuc nang loc cua than co xu huong giam tu nhien." if lang == "vi" else f"At age {int(data.age)}, kidney filtration function tends to decline naturally.",
            }
        )

    med_values = [
        f"{data.age:.0f}",
        ("Nam" if data.gender == 0 else "Nu") if lang == "vi" else ("Male" if data.gender == 0 else "Female"),
        f"{data.bmi:.1f}",
        f"{egfr_adjusted:.1f} mL/min",
        f"{medical_preds[1]:.2f} mg/dL",
        f"{medical_preds[2]:.0f} mmHg",
    ]
    shap_data = _medical_shap_data(med_scaled, risk_encoded, risk_label, med_values, lang)

    raw_b2m_values = b2m_explainer.shap_values(input_scaled)
    b2m_values = _normalize_shap_values(raw_b2m_values, output_index=0)
    if lang == "en":
        behavior_features = [
            "Age", "Gender", "BMI", "Smoking", "Alcohol", "Physical Activity", "Diet", "Sleep",
            "Kidney Genetics", "BP Genetics", "Diabetes Genetics", "NSAIDs Abuse", "Water Quality", "Regular Checkups"
        ]
        behavior_values = [
            "", "", "",
            "Yes" if data.smoking > 0 else "No",
            "Yes" if data.alcohol >= 5 else "Little/None",
            "Poor" if data.physical < 5 else "Good",
            "Poor" if data.diet < 5 else "Good",
            "Poor" if data.sleep < 6 else "Good",
            "Yes" if data.family_kidney > 0 else "No",
            "Yes" if data.family_hypertension > 0 else "No",
            "Yes" if data.family_diabetes > 0 else "No",
            "Yes" if data.nsaids >= 5 else "No",
            "Poor" if data.water == 0 else "Clean",
            "Regular" if data.checkups > 0 else "Little/None",
        ]
    else:
        behavior_features = [
            "Tuoi", "Gioi", "BMI", "Thuoc la", "Ruou bia", "Van dong", "An uong", "Giac ngu",
            "Di truyen Than", "Di truyen HA", "Di truyen Tieu duong", "Lam dung NSAIDs", "Nguon nuoc", "Kham dinh ky"
        ]
        behavior_values = [
            "", "", "",
            "Co" if data.smoking > 0 else "Khong",
            "Co" if data.alcohol >= 5 else "It/Khong",
            "Kem" if data.physical < 5 else "Tot",
            "Kem" if data.diet < 5 else "Tot",
            "Kem" if data.sleep < 6 else "Tot",
            "Co" if data.family_kidney > 0 else "Khong",
            "Co" if data.family_hypertension > 0 else "Khong",
            "Co" if data.family_diabetes > 0 else "Khong",
            "Co" if data.nsaids >= 5 else "Khong",
            "Kem" if data.water == 0 else "Sach",
            "Thuong xuyen" if data.checkups > 0 else "It/Khong",
        ]

    for index in range(3, len(behavior_features)):
        impact = float(b2m_values[index])
        if abs(impact) < 0.001:
            continue

        shap_data.append(
            {
                "feature": behavior_features[index],
                "value": behavior_values[index],
                "impact": abs(impact),
                "is_positive_risk": bool(impact < 0),
            }
        )

    medical_estimates = {
        "eGFR": round(egfr_adjusted, 1),
        "Creatinine": round(medical_preds[1], 2),
        "Systolic_BP": round(medical_preds[2], 0),
    }

    return {
        "risk_level": RISK_DISPLAY.get(lang, RISK_DISPLAY["vi"]).get(risk_label, risk_label),
        "risk_label": risk_label,
        "medical_estimates": medical_estimates,
        "analysis_list": analysis,
        "shap_data": _scale_shap_data(shap_data),
        "workflow_context": _behavior_workflow_context(data, medical_estimates, risk_label),
    }



@app.post("/predict/symptoms")
def predict_symptoms(data: SymptomInput, lang: str = "vi"):
    symptoms = data.dict(exclude={"workflow_context"})
    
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
    
    ctx = data.workflow_context
    if not ctx:
        import uuid
        from datetime import datetime
        ctx = {
            "session_id": str(uuid.uuid4()),
            "steps_completed": [],
            "behavior_input": {},
            "symptom_input": {},
            "medical_input": {},
            "inferred_medical_estimates": {},
            "model_outputs": [],
            "risk_factors": [],
            "protective_factors": [],
            "next_step": "medical",
            "created_at": datetime.now().isoformat(),
        }
        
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
    
    ctx.setdefault("steps_completed", [])
    if "symptoms" not in ctx["steps_completed"]:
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



@app.get("/research/summary")
def research_summary():
    import json
    import os
    import pandas as pd
    
    metrics_dir = BASE_DIR / "reports" / "metrics"
    figures_dir = BASE_DIR / "reports" / "figures"
    
    summary = {}
    if (metrics_dir / "dataset_summary.json").exists():
        with open(metrics_dir / "dataset_summary.json", "r", encoding="utf-8") as f:
            summary = json.load(f)
            
    def read_csv_if_exists(filename):
        path = metrics_dir / filename
        if path.exists():
            return pd.read_csv(path).to_dict(orient="records")
        return []
        
    behavior_metrics = read_csv_if_exists("behavior_model_metrics.csv")
    medical_metrics = read_csv_if_exists("medical_model_metrics.csv")
    per_class_metrics = read_csv_if_exists("medical_per_class_metrics.csv")
    leakage_ablation = read_csv_if_exists("leakage_ablation_metrics.csv")
    symptom_metrics = read_csv_if_exists("symptom_model_metrics.csv")
    symptom_per_class = read_csv_if_exists("symptom_per_class_metrics.csv")
        
    if not summary and not behavior_metrics and not medical_metrics:
        return {"message": "Run code/09_data_science_evaluation.py to generate research metrics."}
        
    project_timeline = [
        "Data Exploration: Đọc, làm sạch dữ liệu.",
        "EDA: Phân tích nhóm người trẻ, vẽ biểu đồ phân phối.",
        "Imbalance Analysis: Phát hiện sự lệch nhãn ở tập hành vi.",
        "Behavior Model: Thử mô hình hành vi, chứng minh tín hiệu yếu.",
        "Synthetic Data: Tạo tập dữ liệu cân bằng.",
        "Medical Model: Dùng chỉ số y khoa để phân tầng rủi ro lâm sàng.",
        "Advanced Baseline: So sánh chéo nhiều mô hình ML.",
        "Backend API: Viết API FastAPI.",
        "Flutter App: Hoàn thiện frontend với giao diện hiện đại.",
        "Evaluation: Sinh báo cáo Data Science chi tiết."
    ]
    
    scientific_story = "Kết quả quan trọng nhất của dự án không phải là ép mô hình hành vi dự đoán bệnh thật cao, mà là phát hiện rằng hành vi sống trong bộ dữ liệu hiện tại chỉ có tín hiệu yếu. Vì vậy, dự án chọn kiến trúc an toàn hơn: hành vi dùng để sàng lọc sớm và tạo động lực kiểm tra, còn phân tầng rủi ro lâm sàng dựa trên chỉ số y khoa như eGFR, Creatinine và huyết áp."
    
    before_after = [
        {
            "title": "Behavior Dataset Imbalance",
            "before": ["Raw behavior dataset: 1659 rows", "Diagnosis = 1: 1524", "Diagnosis = 0: 135", "Severe imbalance"],
            "after": ["Balanced/synthetic dataset: 2459 rows", "Có thêm dữ liệu cân bằng để thử nghiệm"],
            "insight": "Imbalance làm Accuracy dễ gây hiểu nhầm. Synthetic data giúp thử nghiệm nhưng không thay thế dữ liệu thật."
        },
        {
            "title": "Behavior Model Evaluation",
            "before": ["Chỉ nhìn Accuracy thì RandomForest/GradientBoosting có vẻ rất tốt, khoảng 0.91+"],
            "after": ["Thêm ROC-AUC cho thấy khả năng phân biệt gần random, khoảng 0.49-0.50", "Thêm F1/Recall để đánh giá cân bằng hơn"],
            "insight": "Hành vi không đủ để chẩn đoán. Phù hợp vai trò sàng lọc/behavioral nudge."
        },
        {
            "title": "Medical Model Evaluation",
            "before": ["Chỉ xem Accuracy tổng thể cho bài toán 5 lớp"],
            "after": ["Thêm Macro F1, Weighted F1, Per-class metrics", "Very High Risk F1 khoảng 0.8862", "Minimal Risk F1 = 0.0000"],
            "insight": "Model nhận diện nhóm nguy cơ rất cao tốt, nhưng chưa nhận diện nhóm nguy cơ tối thiểu. Điểm cần cải thiện."
        },
        {
            "title": "Leakage Ablation eGFR",
            "before": ["Model dùng eGFR trực tiếp trong feature"],
            "after": ["Chạy so sánh:", "with eGFR Macro F1 khoảng 0.4830", "without eGFR Macro F1 khoảng 0.4506"],
            "insight": "eGFR là biến quan trọng. Cần minh bạch nguy cơ data leakage nếu Risk_Level phụ thuộc vào eGFR."
        },
        {
            "title": "Product Workflow",
            "before": ["Model nằm trong script/notebook riêng lẻ"],
            "after": ["Tích hợp FastAPI và Flutter:", "/predict/behavior", "/predict/medical", "/recommendations/action-plan"],
            "insight": "Dự án không chỉ dừng ở phân tích dữ liệu, đã biến pipeline DS thành app demo end-to-end."
        }
    ]
    
    processing_flow = [
        "Raw Data",
        "Clean Data",
        "Imbalance Found",
        "Model Tested",
        "Negative Result",
        "Safer Two-tier Architecture",
        "API",
        "Flutter App"
    ]
    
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
    
    figures = {}
    for fig in ["behavior_confusion_matrix.png", "behavior_feature_importance.png", "medical_confusion_matrix.png", "medical_feature_importance.png", "symptom_confusion_matrix.png", "symptom_feature_importance.png"]:
        if (figures_dir / fig).exists():
            figures[fig.replace(".png", "")] = f"reports/figures/{fig}"
            
    return {
        "dataset_summary": summary,
        "behavior_metrics": behavior_metrics,
        "medical_metrics": medical_metrics,
        "per_class_metrics": per_class_metrics,
        "leakage_ablation": leakage_ablation,
        "project_timeline": project_timeline,
        "scientific_story": scientific_story,
        "before_after": before_after,
        "processing_flow": processing_flow,
        "key_findings": [
            "Mô hình hành vi phù hợp vai trò Behavioral Nudge, không phù hợp vai trò Clinical Diagnosis.",
            "Các chỉ số lâm sàng (eGFR, Creatinine) chi phối hoàn toàn việc phân tầng rủi ro.",
            "Tập dữ liệu hành vi bị mất cân bằng mạnh (imbalance).",
            "Mô hình y khoa có nguy cơ data leakage từ eGFR, do đó đóng vai trò là hệ thống hỗ trợ phân tầng (Risk Stratification Support)."
        ],
        "figures": figures,
        "symptom_module": symptom_module
    }


# Serve the compiled Flutter Web app from the same local preview URL as the API.
# API routes are registered above this mount, so /health, /predict/* and
# /research/* continue to work normally.
WEB_BUILD_DIR = BASE_DIR / "kidney_risk_web" / "build" / "web"
if WEB_BUILD_DIR.exists():
    app.mount(
        "/",
        StaticFiles(directory=str(WEB_BUILD_DIR), html=True),
        name="flutter-web",
    )
else:
    @app.get("/")
    def root():
        return {
            "status": "ok",
            "message": "Flutter Web has not been built yet.",
            "build_command": "cd kidney_risk_web && flutter build web",
            "api_docs": "/docs",
            "health": "/health",
        }

if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="127.0.0.1", port=8000)
