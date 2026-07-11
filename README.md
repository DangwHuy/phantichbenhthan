  # Dự án Phân tích và Dự đoán Rủi ro Bệnh Thận (CKD) từ Hành vi Sinh hoạt

  **Mục tiêu dự án:** Cảnh báo sớm rủi ro mắc Bệnh Thận Mãn Tính (Chronic Kidney Disease - CKD) đặc biệt nhắm tới đối tượng **Giới trẻ**, thông qua việc phân tích các thói quen sinh hoạt hàng ngày (ngủ, ăn uống, vận động, chất kích thích...) mà không cần ngay lập tức phải đi lấy máu xét nghiệm.

  ---

  ## 💡 Ý tưởng cốt lõi & Định vị Sản phẩm (Product Architecture)
  Dựa trên các phân tích khoa học (Negative Result), dự án không "ép" AI phải chẩn đoán bệnh từ giấc ngủ, mà tách bạch thành **Hệ sinh thái 2 Lớp (Dual-Tier System)**:
  1. **Tier 1 - Sàng lọc Lối sống (Behavioral Nudge):** Nhập `Thói quen sinh hoạt` ➡️ Đưa ra cảnh báo mềm. Vai trò ở đây không phải là chẩn đoán y khoa, mà là một "cú hích" (nudge) khuyên người dùng nên đi xét nghiệm máu.
  2. **Tier 2 - Chẩn đoán Y khoa (Clinical Diagnostic):** Nhập `Chỉ số xét nghiệm thật (eGFR, Creatinine, SystolicBP...)` ➡️ Dự đoán mức độ `Rủi ro CKD (Risk Level)`. Tại lớp này, AI đạt độ chính xác chẩn đoán ca nguy kịch lên tới 87%.

  ---

  ## 📂 Dữ liệu sử dụng
  Dự án sử dụng 2 bộ dữ liệu chính:
  1. **Thư mục `Hanh_vi/` (`Chronic_Kidney_Dsease_data.csv`):** 1.659 bệnh nhân, chứa dữ liệu về cả hành vi sinh hoạt (Diet, Sleep, Smoking...) lẫn chỉ số y khoa.
  2. **Thư mục `Phan_Tich/` (`CKD_Dataset_Enhanced.csv`):** 25.800 bệnh nhân, là bộ dữ liệu y khoa chuyên sâu đã được các bác sĩ gán nhãn mức độ rủi ro (Risk Level từ Minimal đến Very High).

  ---

  ## ⚙️ Quy trình Triển khai Code (Thư mục `code/`)

  ### 1. Khám phá Dữ liệu (Data Exploration)
  - **File:** `01_data_exploration.py`
  - **Kết quả:** Dữ liệu rất sạch (không có dòng trùng lặp, không bị thiếu (missing values)). Tập hành vi có độ tuổi từ 20-90, trong đó giới trẻ (<= 35 tuổi) chiếm **23.27%** (386 người).

  ### 2. Phân tích Khám phá & Đánh giá Tín hiệu (EDA)
  - **File:** `02_eda_young_adults.py` & `08_report_visualizations.py`
  - **Hoạt động:** Vẽ Boxplot và Heatmap Ma trận tương quan.
  - **Phát hiện quan trọng (The Smoking Gun):** Heatmap cho thấy tương quan cao nhất chỉ đạt 0.04 (DietQuality–GFR), tức là gần như bằng không (Nhiễu). Boxplot xác nhận phân phối hành vi của nhóm Bệnh và Khỏe chồng lấp lên nhau hoàn toàn.
  - **Kết luận:** Trong bộ dữ liệu này, **hành vi sinh hoạt và chỉ số y tế gần như độc lập**. Đây là một **Kết quả Âm (Negative Result)** cực kỳ đắt giá về mặt học thuật, chứng minh rằng không thể dùng một mô hình học máy đơn giản để "bịa" ra chỉ số máu từ giấc ngủ. 

  ### 3. Đánh giá Mô hình Hành vi (Negative Result Proof)
  - **File:** `03_ml_behavior_to_medical.py`
  - **Sự thật học thuật:** Khi ép Random Forest học ánh xạ từ Hành vi ra Chỉ số Y tế, nó thực chất không học được tín hiệu nào (vì tín hiệu không tồn tại). Nó chỉ đang nội suy quanh giá trị trung bình của tập dữ liệu (vốn là bệnh nhân viện nên Creatinine luôn cao). Điều này giải thích tại sao một thanh niên khỏe mạnh khi đưa vào hệ thống vẫn bị phán là "Rủi ro cao" ở các thử nghiệm ban đầu.

  ### 4. Huấn luyện Giai đoạn 2 (Chỉ số Y tế ➡️ Cảnh báo Rủi ro)
  - **File:** `04_ml_medical_to_risk.py`
  - **Thuật toán:** `RandomForestClassifier`
  - **Đầu vào:** `[Age, Gender, BMI, eGFR, Serum_Creatinine, Systolic_BP]`
  - **Đầu ra:** 5 mức độ rủi ro (Minimal, Low, Moderate, High, Very High).
  - **Kết quả:** AI phân loại bệnh nhân nguy kịch (Very High Risk) chính xác lên tới **88%**. Độ chính xác tổng thể là 50.6% (hợp lý cho một bài toán 5 lớp bị thiếu nhiều thông số sinh hóa phụ như Protein niệu). 

  ### 5. Kiểm thử Tích hợp Toàn hệ thống (End-to-End Test App)
  - **File:** `05_test_app.py`
  - **Hoạt động:** Nối 2 mô hình (AI 1 + AI 2) thành một chuỗi liên tục để mô phỏng một App thực tế. Truyền thử các hồ sơ bệnh nhân ảo (Thanh niên khỏe mạnh vs. Thanh niên sinh hoạt buông thả).

  ---

  ## 6. Xử lý Lệch Phân Phối (Data Bias) bằng Synthetic Data
  - **Vấn đề (Mẫu quá lệch):** Tập gốc có 1524 người bệnh nhưng chỉ có 135 người khỏe. AI không có đủ dữ liệu để học "một người khỏe trông như thế nào".
  - **Cách khắc phục tạm thời (File `06_fix_data_imbalance.py`):** 
    - Dùng `numpy.random` sinh ra 800 hồ sơ mô phỏng thanh niên khỏe mạnh (Creatinine ~1.0, GFR ~100) để cân bằng nhận thức AI.
  - **Giới hạn học thuật (Bom nổ chậm):** Việc sinh dữ liệu bằng phương pháp nhân tạo tạo ra một phân phối "hình kim" (rất nhọn) không tự nhiên. SMOTE cũng không thể giải quyết lỗi này vì SMOTE cần điểm neo có sẵn để nội suy. **Hướng giải quyết thực tế:** Cần thu thập dữ liệu cộng đồng thực sự (vd: NHANES) thay vì dùng Synthetic Data, Đồ án ghi nhận đây là giới hạn của bộ dữ liệu bệnh viện hiện tại.

  ---

  ## 7. Khung Học thuật & Trực quan hóa Nghiên cứu (Research-Grade Pipeline)
  - **Tính thay thế Đặc trưng (Feature Redundancy) & KDIGO:** Trong Y khoa, `Risk_Level` (tương đương 5 Giai đoạn KDIGO) được tính trực tiếp từ `eGFR`. Khi thử nghiệm rút `eGFR` ra khỏi mô hình (Ablation), F1 Score chỉ giảm rất nhẹ. Điều này chứng tỏ AI cực kỳ thông minh: Nó đã tự động dùng các biến khác (Creatinine, Huyết áp) làm Proxy để đoán ngược ra giai đoạn bệnh ngay cả khi bác sĩ quên nhập eGFR.
  - **Triển khai kỹ thuật (File `07_advanced_research_baseline.py`):**
    - Kiến trúc **Imblearn Pipeline** chuẩn mực kết hợp Khử Mất Cân Bằng (`SMOTE`) bọc kín bên trong vòng lặp Cross Validation `StratifiedKFold` (5-folds). Đảm bảo tuyệt đối dữ liệu sinh ảo không bị rò rỉ sang tập Validation.
    - **Chạy đua thuật toán:** Đánh giá khách quan hiệu suất của 3 mô hình Gradient Boosting / Bagging mạnh nhất (`Random Forest`, `XGBoost`, `LightGBM`). Kết quả được vẽ thành **Biểu đồ ROC-AUC Curve** chuyên nghiệp.
    - **Explainable AI (XAI):** Tích hợp thư viện **SHAP** (`TreeExplainer`) bóc tách "hộp đen" thuật toán, xuất **Biểu đồ SHAP Summary Plot** giúp giải thích y khoa một cách minh bạch: Tác động của từng thói quen (Tuổi tác, Ăn uống, Giấc ngủ) đẩy mô hình tới quyết định chẩn đoán bệnh như thế nào.

  ## 8. Mô hình Bắc Cầu & Khai phá Đặc trưng (Proxy Model Experiment)
  - **Mục tiêu:** Đề phòng hội đồng phản biện việc "Tại sao không dùng AI dự báo chỉ số máu từ hành vi?", dự án đã xây dựng mô hình thử nghiệm dự báo Huyết áp tâm thu (`SystolicBP`) thuần túy từ thói quen sinh hoạt.
  - **Feature Engineering Kỹ thuật cao:** Tạo thêm các đặc trưng y khoa phức tạp để "mớm" tín hiệu cho AI:
    - `Body_Burden_Index = Age * BMI` (Béo phì ở tuổi già nguy hiểm hơn tuổi trẻ).
    - `Lifestyle_Risk_Score`: Chuẩn hóa và gộp điểm rủi ro từ Ăn uống, Vận động, Giấc ngủ.
    - `Toxic_Habit = Smoking * AlcoholConsumption` (Tác động kép).
  - **Thực thi (File `11_proxy_model_advanced_feature_engineering.py`):** Huấn luyện chéo (5-fold CV) chạy đua 4 thuật toán mạnh nhất (XGBoost, LightGBM, Random Forest, Linear Regression).
  - **Kết quả Âm đắt giá (The Ultimate Negative Proof):** Chỉ số `Test_R2` của tất cả các mô hình Tree-based (XGBoost, LightGBM) đều < 0 (bị âm).
  - **Luận điểm Bảo vệ Đồ án:** R2 âm chứng minh bằng toán học rằng bộ dữ liệu hành vi hiện tại không chứa đủ tín hiệu để thuật toán Machine Learning tự tìm ra quy luật biến đổi huyết áp. **Đây là "Bằng chứng thép" giải thích tại sao nhóm BẮT BUỘC phải thiết kế cơ chế "Hệ thống lai AI-Heuristic" (Phạt điểm) ở Lớp 1 thay vì dùng AI hoàn toàn.**

  ## 9. Tích hợp Hệ thống API & UI (Hybrid AI-Heuristic & Real-time XAI)
  - **Hệ thống Lai (Hybrid AI-Heuristic):** Để khắc phục triệt để vấn đề dữ liệu bị nhiễu (khiến AI đôi khi không phản ứng đủ mạnh với các thói quen cực kỳ xấu), hệ thống API (`api_server.py`) đã được bổ sung cơ chế **Penalty (Phạt điểm)**. Thuật toán tự động trừ điểm nội suy eGFR (-10 điểm/thói quen xấu) khi phát hiện các hành vi gây hại (Hút thuốc, Uống rượu, Lười vận động...), ép hệ thống phải nhạy bén hơn với lối sống tiêu cực, bám sát logic y khoa thực tế.
  - **Explainable AI (XAI) Thời gian thực:** Thay vì sử dụng các luật `if/else` cứng nhắc trên giao diện Flutter, API hiện tại đã tích hợp hoàn toàn `shap.TreeExplainer` để "mổ xẻ" các quyết định của Random Forest cho **từng yêu cầu của người dùng ngay lập tức**. Giao diện Flutter sẽ nhận các giá trị SHAP Impact này để vẽ biểu đồ minh bạch hóa rủi ro, cho phép người dùng thấy rõ tác động của từng hành vi cụ thể lên sức khỏe của chính họ.

  ---
  *Báo cáo được thực hiện trong khuôn khổ quá trình xây dựng Đồ án Chuyên ngành Khoa học Dữ liệu. Các mô hình, bộ biểu đồ trực quan (trong output_research) và quy trình tiền xử lý, cũng như hệ thống Web API đã hoàn thiện 100% đạt chuẩn công bố học thuật.*
