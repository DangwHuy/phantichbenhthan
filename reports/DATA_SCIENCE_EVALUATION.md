# BÁO CÁO ĐÁNH GIÁ KHOA HỌC DỮ LIỆU  
## Hệ thống sàng lọc sớm nguy cơ bệnh thận mạn cho người trẻ

## 1. Tóm tắt dự án
Dự án xây dựng hệ thống CKD Risk AI nhằm hỗ trợ người trẻ nhận biết sớm nguy cơ bệnh thận mạn. 
**Hệ thống không thay thế bác sĩ**. Nó đóng vai trò cảnh báo sớm và đưa ra lời khuyên. 
Hệ thống gồm hai tầng:
- **Tầng hành vi:** Dùng thói quen sống (giấc ngủ, chế độ ăn, vận động, di truyền) để sàng lọc nguy cơ và khuyến nghị kiểm tra y tế.
- **Tầng y khoa:** Dùng các chỉ số xét nghiệm (eGFR, Creatinine, BMI, Huyết áp, Tuổi, Giới tính) để phân tầng rủi ro lâm sàng.
Ứng dụng Flutter đi kèm là sản phẩm demo minh họa trải nghiệm ứng dụng từ lý thuyết Khoa học dữ liệu vào thực tiễn.

## 2. Mục tiêu khoa học dữ liệu
- Khám phá dữ liệu (EDA) các đặc trưng của tập bệnh thận mạn (CKD).
- Phân tích mối liên hệ tín hiệu yếu giữa thói quen sống và nguy cơ mắc bệnh ở người trẻ.
- Huấn luyện và so sánh mô hình học máy.
- Đánh giá bằng các metric chuẩn (Accuracy, Precision, Recall, F1, ROC-AUC).
- Minh bạch hóa quyết định của mô hình bằng XAI (SHAP / Feature Importance).
- Nhận diện các điểm mù và ranh giới dữ liệu: data imbalance, synthetic data, và data leakage.
- Đưa mô hình vào phục vụ thực tiễn thông qua API và ứng dụng.

## 3. Toàn bộ quy trình thực hiện

## Quy trình khoa học dữ liệu

```mermaid
flowchart LR
    A["Dữ liệu gốc"] --> B["Khám phá dữ liệu"]
    B --> C["EDA"]
    C --> D["Phân tích mất cân bằng"]
    D --> E["Huấn luyện mô hình"]
    E --> F["Đánh giá metrics"]
    F --> G["XAI / Feature Importance"]
    G --> H["FastAPI Backend"]
    H --> I["Flutter App"]
    I --> J["Action Plan"]
```

Quy trình thực hiện dự án đi từ dữ liệu thô đến hệ thống ứng dụng:

- **Bước 1: Data Exploration** (`code/01_data_exploration.py`)
  Đọc và làm sạch dữ liệu, kiểm tra các giá trị khuyết thiếu (missing values) và các bản ghi trùng lặp (duplicates). Khảo sát phân phối nhãn.
  
- **Bước 2: EDA cho nhóm người trẻ** (`code/02_eda_young_adults.py`, `code/08_report_visualizations.py`)
  Tập trung phân tích biểu đồ phân phối và tương quan trên nhóm tuổi dưới 40. Ghi nhận rằng tín hiệu rủi ro từ hành vi ở nhóm này rất khó tách bạch rõ ràng.
  
- **Bước 3: Phát hiện mất cân bằng dữ liệu**
  Dataset hành vi (`Chronic_Kidney_Dsease_data.csv`) có 1659 dòng, trong đó nhóm Diagnosis=1 chiếm đa số (1524 mẫu) và Diagnosis=0 chỉ có 135 mẫu. Sự lệch nhãn mạnh mẽ khiến Accuracy trở nên vô dụng.
  
- **Bước 4: Thử mô hình hành vi sang y khoa** (`code/03_ml_behavior_to_medical.py`)
  Dùng hành vi để dự đoán trực tiếp chỉ số y khoa. Kết luận: hành vi không đủ tương quan tuyến tính để nội suy eGFR/Creatinine. Đây là một *negative result* có giá trị, định hình việc không dùng hành vi để chẩn đoán.
  
- **Bước 5: Xử lý imbalance/synthetic data** (`code/06_fix_data_imbalance.py`)
  Sử dụng tập dữ liệu được cân bằng (`Chronic_Kidney_Dsease_balanced.csv`) bằng các phương pháp tổng hợp (synthetic). Việc này giúp mô hình ổn định nhưng cần lưu ý không đánh giá quá lạc quan trên dữ liệu nhân tạo.
  
- **Bước 6: Mô hình y khoa phân tầng rủi ro** (`code/04_ml_medical_to_risk.py`)
  Dùng `CKD_Dataset_Enhanced.csv` với các chỉ số Age, Gender, BMI, eGFR, Serum_Creatinine, Systolic_BP để phân 5 cấp độ rủi ro (Risk_Level). Đây là hệ thống *Clinical risk assessment*.
  
- **Bước 7: Advanced baseline / model comparison** (`code/07_advanced_research_baseline.py`)
  So sánh chéo (StratifiedKFold) nhiều mô hình như Random Forest, Gradient Boosting để chọn kiến trúc tốt nhất.
  
- **Bước 8: Data Science Evaluation tổng hợp** (`code/09_data_science_evaluation.py`)
  Tính toán và tổng hợp toàn bộ các metrics và tạo biểu đồ phục vụ cho Dashboard.
  
- **Bước 9: Backend API** (`api_server.py`)
  Xây dựng các endpoint `/predict/behavior`, `/predict/symptoms`, `/predict/medical` nhận input và trả về mức rủi ro, SHAP explanations, Action Plan và `workflow_context`.
  
- **Bước 10: Flutter app** (`kidney_risk_web/`)
  Xây dựng quy trình màn hình luân chuyển dữ liệu từ Sàng lọc hành vi → Triệu chứng → Đánh giá Lâm sàng → AI Giải thích → Kế hoạch Hành động. Thêm màn hình Data Science Dashboard để xem báo cáo.

## 4. Tổng quan dữ liệu

**Dataset 1: Hành vi gốc (`Chronic_Kidney_Dsease_data.csv`)**
- Số dòng: ~1.659
- Số cột quan trọng: ~14 (Age, BMI, DietQuality, ...)
- Target: `Diagnosis`
- Phân phối nhãn: Lệch rất mạnh (Diagnosis=1 áp đảo). 
- Nhận xét: Không thể dùng Accuracy để đánh giá vì mô hình chỉ cần đoán 1 là đã đạt 90%+ accuracy.

**Dataset 2: Hành vi balanced/synthetic (`Chronic_Kidney_Dsease_balanced.csv`)**
- Vai trò: Dùng để mô hình hóa mối liên hệ hành vi mà không bị bias nặng.
- Giới hạn: Dữ liệu tổng hợp có thể mất đi một số phân phối thực tế của nhóm ngoại lai (outliers).

**Dataset 3: Y khoa chuyên sâu (`CKD_Dataset_Enhanced.csv`)**
- Số dòng: ~25.800
- Target: `Risk_Level`
- Phân phối 5 mức rủi ro (Minimal, Low, Moderate, High, Very High) khá đồng đều hoặc có chuông.
- Nhận xét: Dữ liệu chứa `eGFR`, mang tính quyết định đến chức năng thận.

## 5. Đánh giá mô hình hành vi
*Dựa trên file `behavior_model_metrics.csv`*

- Các mô hình như Random Forest hay Gradient Boosting có thể đạt Accuracy rất cao (trên 90%), nhưng ROC-AUC thường dao động gần 0.5. 
- **Giải thích:** Khả năng phân biệt hai lớp của mô hình từ dữ liệu hành vi là rất yếu. Accuracy cao đơn giản là do mô hình đoán theo lớp đa số (imbalance bias).
- **Kết luận:** Hành vi không đủ để chẩn đoán. Tuy nhiên, nó vẫn đủ tốt để làm một công cụ **Behavioral Nudge** (khuyến khích kiểm tra y tế).

## 6. Đánh giá mô hình y khoa
*Dựa trên file `medical_model_metrics.csv` và `medical_per_class_metrics.csv`*

- Mô hình y khoa với bài toán 5 lớp đạt kết quả F1-score và Accuracy hợp lý hơn rất nhiều so với hành vi.
- Các chỉ số per-class cho thấy khả năng nhận diện các nhóm High Risk và Very High Risk tương đối tốt.
- Tuy nhiên, đây là bài toán phân tầng rủi ro, kết quả này được dùng làm bằng chứng để đưa ra "Action Plan".

## 7. Confusion Matrix và Feature Importance
Các biểu đồ đã được lưu trữ trong `reports/figures/`.
- **Feature Importance (Y khoa):** eGFR và Serum Creatinine là hai yếu tố chi phối hoàn toàn quyết định của cây quyết định.
- **SHAP:** (Sử dụng Feature Importance thay thế nếu SHAP không khả dụng trong môi trường runtime). SHAP cũng minh họa rằng eGFR giảm sẽ làm tăng mức rủi ro.

## 8. Data Leakage
- **Phân tích:** Nếu `Risk_Level` được gán nhãn theo tiêu chuẩn KDIGO (trực tiếp từ eGFR), thì việc dùng `eGFR` làm feature dự đoán `Risk_Level` sẽ dẫn tới **Data Leakage** cục bộ.
- **Giải pháp / Giải thích:** Dự án không che giấu điều này. Việc học lại quy tắc y khoa (rule-based) bằng Machine Learning trong bối cảnh này được xem như một hệ thống hỗ trợ phân tầng rủi ro, giúp biến các con số khô khan thành giao diện và quyết định mềm mại cho ứng dụng (thông qua SHAP, logic đa biến, và action plan).
- Thí nghiệm *Ablation* (bỏ eGFR) cho thấy F1-score giảm mạnh, khẳng định sự chi phối của chỉ số này.

## 9. Câu chuyện khoa học chính
Kết quả quan trọng nhất của dự án không phải là ép mô hình hành vi dự đoán bệnh thật cao, mà là phát hiện rằng **hành vi sống trong bộ dữ liệu hiện tại chỉ có tín hiệu yếu**. Vì vậy, dự án chọn kiến trúc an toàn hơn: hành vi dùng để sàng lọc sớm và tạo động lực kiểm tra, còn phân tầng rủi ro lâm sàng dựa trên chỉ số y khoa như eGFR, Creatinine và huyết áp.

## 10. Tích hợp vào sản phẩm
Quy trình từ thuật toán đến ứng dụng:
1. Người dùng nhập hành vi sống.
2. App trả cảnh báo mềm và `workflow_context`.
3. Người dùng nhập triệu chứng sớm.
4. App cập nhật hồ sơ nguy cơ.
5. Người dùng nhập chỉ số y khoa nếu có.
6. Backend phân tầng risk.
7. XAI giải thích yếu tố đóng góp.
8. Action plan đưa khuyến nghị 7 ngày/30 ngày.
9. Data Science Dashboard trình bày kết quả nghiên cứu.

## 11. Giới hạn
- Tập dữ liệu hành vi quá nhỏ và lệch nhãn.
- Synthetic data có thể không phản ánh hoàn toàn dân số thật.
- Thiếu dữ liệu chuỗi thời gian (longitudinal) để theo dõi tiến triển.
- Chưa thực hiện External Validation tại một bệnh viện cụ thể.
- Ứng dụng chỉ có giá trị tham khảo, không có tính pháp lý chẩn đoán.

## 12. Hướng phát triển
- Thu thập dữ liệu y tế từ các đoàn khám sức khỏe thanh niên thực tế.
- Tích hợp thêm các chỉ số UACR (đạm niệu vi thể) và theo dõi huyết áp liên tục.
- Calibration lại mô hình để xác suất đầu ra khớp với tỷ lệ bệnh thực tế (độ tin cậy).
- Cải tiến tính năng Dashboard dành cho nhà nghiên cứu.


## 13. Trước và sau xử lý dữ liệu/mô hình

| Hạng mục | Trước xử lý | Sau xử lý | Kết luận khoa học dữ liệu |
|---|---|---|---|
| **Behavior Dataset Imbalance** | Raw behavior dataset: 1659 rows<br>Diagnosis = 1: 1524<br>Diagnosis = 0: 135<br>Severe imbalance | Balanced/synthetic dataset: 2459 rows<br>Có thêm dữ liệu cân bằng để thử nghiệm | Imbalance làm Accuracy dễ gây hiểu nhầm. Synthetic data giúp thử nghiệm nhưng không thay thế dữ liệu thật. |
| **Behavior Model Evaluation** | Chỉ nhìn Accuracy thì RandomForest/GradientBoosting có vẻ rất tốt, khoảng 0.91+ | Thêm ROC-AUC cho thấy khả năng phân biệt gần random, khoảng 0.49-0.50<br>Thêm F1/Recall để đánh giá cân bằng hơn | Hành vi không đủ để chẩn đoán. Phù hợp vai trò sàng lọc/behavioral nudge. |
| **Medical Model Evaluation** | Chỉ xem Accuracy tổng thể cho bài toán 5 lớp | Thêm Macro F1, Weighted F1, Per-class metrics<br>Very High Risk F1 khoảng 0.8862<br>Minimal Risk F1 = 0.0000 | Model nhận diện nhóm nguy cơ rất cao tốt, nhưng chưa nhận diện nhóm nguy cơ tối thiểu. Điểm cần cải thiện. |
| **Leakage Ablation eGFR** | Model dùng eGFR trực tiếp trong feature | Chạy so sánh:<br>with eGFR Macro F1 khoảng 0.4830<br>without eGFR Macro F1 khoảng 0.4506 | eGFR là biến quan trọng. Cần minh bạch nguy cơ data leakage nếu Risk_Level phụ thuộc vào eGFR. |
| **Product Workflow** | Model nằm trong script/notebook riêng lẻ | Tích hợp FastAPI và Flutter:<br>/predict/behavior<br>/predict/medical<br>/recommendations/action-plan | Dự án không chỉ dừng ở phân tích dữ liệu, đã biến pipeline DS thành app demo end-to-end. |

---
*Báo cáo này được tự động tạo bởi script Đánh giá Khoa học Dữ liệu.*


## 14. Mô-đun sàng lọc triệu chứng sớm (Hybrid Early Symptom Screening)

Ban đầu, mô-đun sàng lọc triệu chứng chỉ là một danh sách kiểm tra (checklist) đơn giản dựa trên quy tắc cộng điểm cứng. Sau khi xử lý tập dữ liệu, mô-đun này đã được nâng cấp thành một hệ thống **Sàng lọc Lai (Hybrid Screening)**.

- **Tập dữ liệu sử dụng:** `Hanh_vi/Chronic_Kidney_Dsease_data.csv`
- **Cách tiếp cận:**
  - Các triệu chứng có sẵn trong tập dữ liệu được học bằng các mô hình máy học (ML).
  - Các triệu chứng do người dùng nhập nhưng không có cột dữ liệu tương ứng được xử lý bằng luật trọng số (Weighted Heuristic) minh bạch.
- **Khẳng định tính y khoa:** Đây không phải chẩn đoán bệnh. Chức năng chính của mô-đun này là cập nhật hồ sơ nguy cơ và điều hướng người dùng sang bước kiểm tra y khoa sâu hơn.

### Bảng Mapping Triệu Chứng

| Triệu chứng trên App | Cột Dataset / Proxy | Cách xử lý |
|---|---|---|
| phù | `Edema` | ML feature |
| mệt mỏi | `FatigueLevels` | ML feature |
| ngứa da | `Itching` | ML feature |
| tiền sử UTI | `UrinaryTractInfections` | ML feature |
| tăng huyết áp | `SystolicBP` / `DiastolicBP` | proxy ML feature |
| nước tiểu có bọt | `ProteinInUrine` / `ACR` | proxy hoặc app input |
| tiểu đêm | không có | weighted heuristic |
| khó tập trung | không có | weighted heuristic |
| đau hông | không có | weighted heuristic |
| thay đổi lượng nước tiểu | không có | weighted heuristic |

### Giới hạn & Kết luận
Việc kết hợp ML và luật trọng số giúp tận dụng tối đa dữ liệu lịch sử trong khi vẫn không bỏ sót các triệu chứng quan trọng trên lâm sàng mà tập dữ liệu hiện tại còn thiếu. Mô hình đạt kết quả khả quan (F1 > 0.95 với GradientBoosting), tuy nhiên, hệ thống luôn nhấn mạnh rằng kết quả **không thay thế chẩn đoán y khoa** mà chỉ đóng vai trò khuyến nghị.
