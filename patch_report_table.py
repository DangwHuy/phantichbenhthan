import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\code\09_data_science_evaluation.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

table_markdown = """
## 13. Trước và sau xử lý dữ liệu/mô hình

| Hạng mục | Trước xử lý | Sau xử lý | Kết luận khoa học dữ liệu |
|---|---|---|---|
| **Behavior Dataset Imbalance** | Raw behavior dataset: 1659 rows<br>Diagnosis = 1: 1524<br>Diagnosis = 0: 135<br>Severe imbalance | Balanced/synthetic dataset: 2459 rows<br>Có thêm dữ liệu cân bằng để thử nghiệm | Imbalance làm Accuracy dễ gây hiểu nhầm. Synthetic data giúp thử nghiệm nhưng không thay thế dữ liệu thật. |
| **Behavior Model Evaluation** | Chỉ nhìn Accuracy thì RandomForest/GradientBoosting có vẻ rất tốt, khoảng 0.91+ | Thêm ROC-AUC cho thấy khả năng phân biệt gần random, khoảng 0.49-0.50<br>Thêm F1/Recall để đánh giá cân bằng hơn | Hành vi không đủ để chẩn đoán. Phù hợp vai trò sàng lọc/behavioral nudge. |
| **Medical Model Evaluation** | Chỉ xem Accuracy tổng thể cho bài toán 5 lớp | Thêm Macro F1, Weighted F1, Per-class metrics<br>Very High Risk F1 khoảng 0.8862<br>Minimal Risk F1 = 0.0000 | Model nhận diện nhóm nguy cơ rất cao tốt, nhưng chưa nhận diện nhóm nguy cơ tối thiểu. Điểm cần cải thiện. |
| **Leakage Ablation eGFR** | Model dùng eGFR trực tiếp trong feature | Chạy so sánh:<br>with eGFR Macro F1 khoảng 0.4830<br>without eGFR Macro F1 khoảng 0.4506 | eGFR là biến quan trọng. Cần minh bạch nguy cơ data leakage nếu Risk_Level phụ thuộc vào eGFR. |
| **Product Workflow** | Model nằm trong script/notebook riêng lẻ | Tích hợp FastAPI và Flutter:<br>/predict/behavior<br>/predict/medical<br>/recommendations/action-plan | Dự án không chỉ dừng ở phân tích dữ liệu, đã biến pipeline DS thành app demo end-to-end. |
"""

if "## 13. Trước và sau xử lý dữ liệu/mô hình" not in code:
    code = code.replace(
        "---",
        table_markdown + "\n---"
    )
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(code)
    print("Markdown table added to 09_data_science_evaluation.py")
else:
    print("Markdown table already exists.")
