from pathlib import Path

import joblib
import pandas as pd


BASE_DIR = Path(__file__).resolve().parents[1]
MODEL_DIR = BASE_DIR / "models"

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


print("[*] Dang tai cac mo hinh AI...")
model_phase1 = joblib.load(MODEL_DIR / "behavior_to_medical_model.pkl")
scaler_phase1 = joblib.load(MODEL_DIR / "scaler.pkl")

model_phase2 = joblib.load(MODEL_DIR / "medical_to_risk_model.pkl")
scaler_phase2 = joblib.load(MODEL_DIR / "risk_scaler.pkl")
le_phase2 = joblib.load(MODEL_DIR / "risk_label_encoder.pkl")


def predict_ckd_risk(
    *,
    age,
    gender,
    bmi,
    smoking,
    alcohol,
    physical,
    diet,
    sleep,
    family_kidney=0.0,
    family_hypertension=0.0,
    family_diabetes=0.0,
    nsaids=0.0,
    water=1.0,
    checkups=0.0,
):
    behavior_df = pd.DataFrame(
        [
            [
                age,
                gender,
                bmi,
                smoking,
                alcohol,
                physical,
                diet,
                sleep,
                family_kidney,
                family_hypertension,
                family_diabetes,
                nsaids,
                water,
                checkups,
            ]
        ],
        columns=BEHAVIOR_COLUMNS,
    )

    behavior_scaled = scaler_phase1.transform(behavior_df)
    egfr, creatinine, systolic_bp = model_phase1.predict(behavior_scaled)[0]

    medical_df = pd.DataFrame(
        [[age, gender, bmi, egfr, creatinine, systolic_bp]],
        columns=MEDICAL_COLUMNS,
    )
    medical_scaled = scaler_phase2.transform(medical_df)
    risk_encoded = model_phase2.predict(medical_scaled)[0]
    risk_label = le_phase2.inverse_transform([risk_encoded])[0]

    return egfr, creatinine, systolic_bp, risk_label


def print_profile(title, **kwargs):
    egfr, creatinine, systolic_bp, risk = predict_ckd_risk(**kwargs)
    print(f"\n[PROFILE] {title}")
    print(f"  eGFR: {egfr:.1f} mL/min")
    print(f"  Creatinine: {creatinine:.2f} mg/dL")
    print(f"  Systolic BP: {systolic_bp:.0f} mmHg")
    print(f"  Risk: {risk}")


def main():
    print("\n" + "=" * 70)
    print("KIEM THU END-TO-END: HANH VI -> CHI SO Y KHOA -> RUI RO CKD")
    print("=" * 70)

    print_profile(
        "Thanh nien song lanh manh",
        age=24,
        gender=0,
        bmi=22.0,
        smoking=0.0,
        alcohol=0.0,
        physical=8.0,
        diet=8.0,
        sleep=8.0,
        checkups=2.0,
    )

    print_profile(
        "Nguoi tre thuc khuya, uong ruou bia, it van dong",
        age=28,
        gender=0,
        bmi=28.5,
        smoking=1.0,
        alcohol=8.0,
        physical=1.0,
        diet=3.0,
        sleep=4.0,
        nsaids=5.0,
        water=0.0,
    )

    print_profile(
        "Nguoi lon tuoi co nhieu yeu to nguy co",
        age=65,
        gender=1,
        bmi=30.0,
        smoking=0.0,
        alcohol=2.0,
        physical=2.0,
        diet=4.0,
        sleep=4.0,
        family_hypertension=1.0,
        family_diabetes=1.0,
    )

    print("\n" + "=" * 70)


if __name__ == "__main__":
    main()
