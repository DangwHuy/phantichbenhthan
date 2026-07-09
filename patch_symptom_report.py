import os

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\reports\DATA_SCIENCE_EVALUATION.md'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

symptom_markdown = """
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
"""

if "## 14. Mô-đun sàng lọc triệu chứng sớm" not in code:
    code = code + "\n" + symptom_markdown
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(code)
    print("Markdown symptom section added to DATA_SCIENCE_EVALUATION.md")
else:
    print("Markdown symptom section already exists.")
