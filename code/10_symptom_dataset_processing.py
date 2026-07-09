import os
import json
import warnings
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, roc_auc_score, confusion_matrix, classification_report
from sklearn.ensemble import RandomForestClassifier, GradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
import joblib

warnings.filterwarnings('ignore')

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_PATH = os.path.join(BASE_DIR, 'Hanh_vi', 'Chronic_Kidney_Dsease_data.csv')
OUTPUT_DATA_PATH = os.path.join(BASE_DIR, 'Hanh_vi', 'symptom_screening_dataset.csv')
MODEL_DIR = os.path.join(BASE_DIR, 'models')
REPORT_DIR = os.path.join(BASE_DIR, 'reports')
METRICS_DIR = os.path.join(REPORT_DIR, 'metrics')
FIGURES_DIR = os.path.join(REPORT_DIR, 'figures')

os.makedirs(MODEL_DIR, exist_ok=True)
os.makedirs(METRICS_DIR, exist_ok=True)
os.makedirs(FIGURES_DIR, exist_ok=True)

def process_symptoms():
    if not os.path.exists(DATA_PATH):
        print(f"Data file not found at {DATA_PATH}")
        return

    print("Loading data...")
    df = pd.read_csv(DATA_PATH)
    
    symptom_df = pd.DataFrame()
    
    # 1. edema -> Edema
    if 'Edema' in df.columns:
        symptom_df['edema'] = df['Edema'].fillna(0)
    else:
        symptom_df['edema'] = 0
        
    # 2. fatigue -> FatigueLevels
    if 'FatigueLevels' in df.columns:
        symptom_df['fatigue'] = df['FatigueLevels'].fillna(0)
    else:
        symptom_df['fatigue'] = 0
        
    # 3. itchy_skin -> Itching
    if 'Itching' in df.columns:
        symptom_df['itchy_skin'] = df['Itching'].fillna(0)
    else:
        symptom_df['itchy_skin'] = 0
        
    # 4. history_uti -> UrinaryTractInfections
    if 'UrinaryTractInfections' in df.columns:
        symptom_df['history_uti'] = df['UrinaryTractInfections'].fillna(0)
    else:
        symptom_df['history_uti'] = 0
        
    # 5. known_hypertension -> SystolicBP >= 140 or DiastolicBP >= 90
    if 'SystolicBP' in df.columns and 'DiastolicBP' in df.columns:
        symptom_df['known_hypertension'] = ((df['SystolicBP'] >= 140) | (df['DiastolicBP'] >= 90)).astype(int)
    else:
        symptom_df['known_hypertension'] = 0
        
    # 6. foamy_urine_proxy -> ProteinInUrine > 0 or ACR > median
    if 'ProteinInUrine' in df.columns and 'ACR' in df.columns:
        acr_median = df['ACR'].median() if not df['ACR'].isnull().all() else 0
        symptom_df['foamy_urine_proxy'] = ((df['ProteinInUrine'] > 0) | (df['ACR'] > acr_median)).astype(int)
    else:
        symptom_df['foamy_urine_proxy'] = 0
        
    # 7. nausea_vomiting -> NauseaVomiting
    if 'NauseaVomiting' in df.columns:
        symptom_df['nausea_vomiting'] = df['NauseaVomiting'].fillna(0)
    else:
        symptom_df['nausea_vomiting'] = 0
        
    # 8. muscle_cramps -> MuscleCramps
    if 'MuscleCramps' in df.columns:
        symptom_df['muscle_cramps'] = df['MuscleCramps'].fillna(0)
    else:
        symptom_df['muscle_cramps'] = 0
        
    # 9. previous_aki -> PreviousAcuteKidneyInjury
    if 'PreviousAcuteKidneyInjury' in df.columns:
        symptom_df['previous_aki'] = df['PreviousAcuteKidneyInjury'].fillna(0)
    else:
        symptom_df['previous_aki'] = 0
        
    if 'Diagnosis' not in df.columns:
        print("Diagnosis column not found!")
        return
        
    symptom_df['Diagnosis'] = df['Diagnosis']
    
    # Save the processed dataset
    symptom_df.to_csv(OUTPUT_DATA_PATH, index=False)
    print(f"Saved symptom dataset to symptom_screening_dataset.csv ({len(symptom_df)} rows)")

    # Features and Target
    features = ['edema', 'fatigue', 'itchy_skin', 'history_uti', 'known_hypertension', 
                'foamy_urine_proxy', 'nausea_vomiting', 'muscle_cramps', 'previous_aki']
    X = symptom_df[features]
    y = symptom_df['Diagnosis']
    
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, stratify=y, random_state=42)
    
    models = {
        'LogisticRegression': LogisticRegression(class_weight='balanced', random_state=42, max_iter=1000),
        'RandomForest': RandomForestClassifier(class_weight='balanced', random_state=42),
        'GradientBoosting': GradientBoostingClassifier(random_state=42)
    }
    
    results = []
    best_model = None
    best_f1 = -1
    best_name = ""
    
    for name, model in models.items():
        model.fit(X_train, y_train)
        y_pred = model.predict(X_test)
        y_proba = model.predict_proba(X_test)[:, 1] if hasattr(model, "predict_proba") else None
        
        acc = accuracy_score(y_test, y_pred)
        prec = precision_score(y_test, y_pred, zero_division=0)
        rec = recall_score(y_test, y_pred, zero_division=0)
        f1 = f1_score(y_test, y_pred, zero_division=0)
        auc = roc_auc_score(y_test, y_proba) if y_proba is not None else 0
        
        results.append({
            'Model': name,
            'Accuracy': acc,
            'Precision': prec,
            'Recall': rec,
            'F1': f1,
            'ROC_AUC': auc
        })
        
        if f1 > best_f1:
            best_f1 = f1
            best_model = model
            best_name = name

    res_df = pd.DataFrame(results)
    res_df.to_csv(os.path.join(METRICS_DIR, 'symptom_model_metrics.csv'), index=False)
    print(f"Metrics saved. Best model: {best_name} with F1: {best_f1:.4f}")

    if best_model is not None:
        joblib.dump(best_model, os.path.join(MODEL_DIR, 'symptom_to_diagnosis_model.pkl'))
        joblib.dump(features, os.path.join(MODEL_DIR, 'symptom_feature_names.pkl'))
        
        metadata = {
            "module": "Hybrid Early Symptom Screening",
            "model_type": type(best_model).__name__,
            "features": features,
            "target": "Diagnosis",
            "dataset": "Hanh_vi/Chronic_Kidney_Dsease_data.csv",
            "notes": [
                "This model uses symptom-related features available in the dataset.",
                "Some app symptoms are handled with weighted heuristics because they are not directly available in the dataset.",
                "This module is for screening support only, not medical diagnosis."
            ]
        }
        with open(os.path.join(MODEL_DIR, 'symptom_model_metadata.json'), 'w', encoding='utf-8') as f:
            json.dump(metadata, f, indent=4)
            
        y_pred = best_model.predict(X_test)
        cm = confusion_matrix(y_test, y_pred)
        plt.figure(figsize=(6,5))
        sns.heatmap(cm, annot=True, fmt='d', cmap='Blues')
        plt.title(f'Symptom Model Confusion Matrix ({best_name})')
        plt.ylabel('True')
        plt.xlabel('Predicted')
        plt.tight_layout()
        plt.savefig(os.path.join(FIGURES_DIR, 'symptom_confusion_matrix.png'))
        plt.close()
        
        if hasattr(best_model, 'feature_importances_'):
            importances = best_model.feature_importances_
            indices = np.argsort(importances)
            plt.figure(figsize=(8,6))
            plt.title('Symptom Feature Importances')
            plt.barh(range(len(indices)), importances[indices], color='c', align='center')
            plt.yticks(range(len(indices)), [features[i] for i in indices])
            plt.xlabel('Relative Importance')
            plt.tight_layout()
            plt.savefig(os.path.join(FIGURES_DIR, 'symptom_feature_importance.png'))
            plt.close()
        elif hasattr(best_model, 'coef_'):
            importances = np.abs(best_model.coef_[0])
            indices = np.argsort(importances)
            plt.figure(figsize=(8,6))
            plt.title('Symptom Feature Importances (Abs Coef)')
            plt.barh(range(len(indices)), importances[indices], color='c', align='center')
            plt.yticks(range(len(indices)), [features[i] for i in indices])
            plt.xlabel('Relative Importance')
            plt.tight_layout()
            plt.savefig(os.path.join(FIGURES_DIR, 'symptom_feature_importance.png'))
            plt.close()
            
        report = classification_report(y_test, y_pred, output_dict=True)
        report_df = pd.DataFrame(report).transpose()
        report_df.to_csv(os.path.join(METRICS_DIR, 'symptom_per_class_metrics.csv'))

    print("Symptom model processing completed.")

if __name__ == "__main__":
    process_symptoms()
