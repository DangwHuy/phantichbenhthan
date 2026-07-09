# Data Science Evaluation Report & Dashboard

Thư mục `reports/` này chứa các kết quả đánh giá (evaluation) của hệ thống máy học CKD EarlySense. Các báo cáo và biểu đồ được sinh ra tự động nhằm mục đích minh bạch hóa mô hình, hỗ trợ bảo vệ đồ án, và chứng minh tính hợp lệ của việc phân tầng rủi ro.

## Cấu trúc thư mục
- `DATA_SCIENCE_EVALUATION.md`: Báo cáo chi tiết đánh giá khoa học dữ liệu, bao gồm giải thích các giới hạn, data imbalance, data leakage, và XAI. (Đã bao gồm sơ đồ Mermaid quy trình 10 bước).
- `metrics/`: Chứa các file CSV và JSON tóm tắt các chỉ số mô hình (Accuracy, Precision, Recall, F1, ROC-AUC) cho cả mô hình hành vi (Behavior) và mô hình y khoa (Medical).
- `figures/`: Chứa biểu đồ Confusion Matrix và Feature Importance.

## Cách chạy Data Science Evaluation

Để tạo mới hoặc cập nhật báo cáo đánh giá, hãy chạy script Python sau tại thư mục gốc của dự án:
```bash
python code/09_data_science_evaluation.py
```
Script sẽ nạp các tập dữ liệu, huấn luyện nhanh các mô hình học máy cơ bản, và lưu kết quả vào thư mục `reports/`.
Để xem báo cáo chi tiết, bạn có thể mở trực tiếp file `reports/DATA_SCIENCE_EVALUATION.md`.

## Cách chạy Backend (API)

Backend FastAPI cung cấp endpoint `/research/summary` để đọc kết quả từ thư mục `reports/` và trả về cho Frontend hiển thị. Endpoint này bao gồm tất cả thông số khoa học:
```bash
uvicorn api_server:app --reload --port 8000
```
*(Nếu bạn đã chạy sẵn, API sẽ tự động lấy dữ liệu JSON và CSV mới nhất)*

## Cách chạy Frontend (Flutter Dashboard)

Giao diện **Data Science Dashboard** trong ứng dụng Flutter sẽ trực quan hóa các kết quả này thành bảng biểu đẹp mắt cho người xem. Bảng điều khiển này đã được nâng cấp chuyên sâu để thể hiện rõ: Hành trình dự án (Project Timeline), Sơ đồ dữ liệu (Data Pipeline), Tổng quan dữ liệu, Hiệu năng các mô hình và Phân tích chuyên sâu.
```bash
cd kidney_risk_web
flutter run -d chrome
```
Trong ứng dụng web, click vào biểu tượng **"Data Science Report"** trên màn hình chính để xem các chỉ số.

---

### Ý nghĩa & Đạo đức Y Khoa
Dự án được xây dựng dựa trên nguyên lý học thuật và y khoa cẩn trọng:
1. Báo cáo này dùng để **bảo vệ đồ án**, trình bày quy trình Data Science (DS), chứng minh metric và giải thích giới hạn.
2. **Hành vi (Behavior):** Giúp sàng lọc yếu tố rủi ro và "nudge" người dùng đi khám định kỳ. Không chẩn đoán bệnh.
3. **Y khoa (Medical):** Dựa trên eGFR, Creatinine và Huyết áp để phân tầng rủi ro, đóng vai trò như hệ thống hỗ trợ (Risk Stratification Support).
4. **Mọi kết luận** đều hướng tới giáo dục sức khỏe và minh bạch AI (XAI), không dùng để thay thế bác sĩ.
