# Đề cương Slide Thuyết trình: Hệ thống AI Dự đoán Rủi ro Bệnh Thận (CKD)

Dưới đây là cấu trúc gợi ý cho Slide thuyết trình bảo vệ đồ án của bạn. Cấu trúc này được thiết kế để làm nổi bật tư duy khoa học dữ liệu (phát hiện vấn đề, giải quyết nhiễu dữ liệu) và khả năng triển khai ứng dụng thực tế (AI + XAI + App).

---

## Slide 1: Tiêu đề
*   **Tên đề tài:** Hệ thống Trí tuệ Nhân tạo Phân tích và Dự đoán Rủi ro Bệnh Thận Mãn Tính (CKD) qua Hành vi Sinh hoạt và Chỉ số Y khoa.
*   **Sinh viên thực hiện:** [Tên của bạn]
*   **Giảng viên hướng dẫn:** [Tên GVHD]

---

## Slide 2: Đặt vấn đề & Mục tiêu
*   **Thực trạng:** Bệnh thận mãn tính (CKD) diễn biến âm thầm, giới trẻ thường chủ quan bỏ qua các dấu hiệu ban đầu và ít đi khám định kỳ.
*   **Mục tiêu dự án:** Xây dựng một công cụ sàng lọc sớm (Web App) giúp người dùng tự đánh giá rủi ro thông qua bộ câu hỏi về thói quen sinh hoạt hàng ngày, từ đó tạo "cú hích" (nudge) khuyên họ đi xét nghiệm y tế kịp thời.

---

## Slide 3: Thu thập & Khám phá Dữ liệu (EDA)
*   **Nguồn dữ liệu:**
    *   Tập hành vi (1.659 bệnh nhân): Diet, Sleep, Smoking, Alcohol...
    *   Tập y khoa (25.800 bệnh nhân): eGFR, Creatinine, Systolic_BP...
*   **Phân tích Khám phá (EDA):**
    *   *Show biểu đồ phân phối tuổi (chứng minh có data giới trẻ).*
    *   *Show biểu đồ Boxplot & Heatmap Ma trận tương quan.*
*   **Phát hiện chấn động (Negative Result):** Dữ liệu cho thấy hệ số tương quan giữa thói quen sinh hoạt và chỉ số máu (như eGFR) là cực kỳ thấp (gần bằng 0). Việc dùng một mô hình học máy duy nhất để ánh xạ thẳng từ "giấc ngủ" ra "bệnh thận" là phi thực tế và thiếu cơ sở y khoa.

---

## Slide 4: Giải pháp - Hệ sinh thái 2 Lớp (Dual-Tier Architecture)
*   Thay vì ép AI làm điều không tưởng, chúng em thiết kế hệ thống thành 2 Giai đoạn:
    *   **Giai đoạn 1 (Sàng lọc Lối sống):** Biến 14 thói quen sinh hoạt ➔ Nội suy ra các chỉ số Y tế dự kiến (eGFR, Creatinine, Huyết áp).
    *   **Giai đoạn 2 (Chẩn đoán Y khoa chuẩn KDIGO):** Từ các chỉ số y tế ➔ Phân loại Rủi ro thành 5 cấp độ (Minimal đến Very High Risk).
*   **Công nghệ sử dụng:** Random Forest Regressor (GĐ1) và Random Forest Classifier (GĐ2).

---

## Slide 5: Xử lý Lệch Phân Phối (Data Bias) & Khắc phục Dữ liệu
*   **Vấn đề:** Tập dữ liệu gốc bị mất cân bằng nghiêm trọng (Quá nhiều người bệnh, quá ít người khỏe). Mô hình AI ban đầu chẩn đoán thanh niên khỏe mạnh thành "Rủi ro cao".
*   **Giải pháp Kỹ thuật 1 - Synthetic Data:** Sinh thêm dữ liệu ảo (SMOTE & Numpy) cho nhóm người khỏe mạnh để cân bằng nhận thức của AI.
*   **Giải pháp Kỹ thuật 2 - Hybrid AI-Heuristic (Điểm nhấn):** Do dữ liệu bệnh viện bị nhiễu, em đã thiết kế thêm cơ chế **Phạt điểm (Penalty)**. Nếu AI phát hiện người dùng có thói quen xấu (hút thuốc, nhậu nhẹt...), hệ thống thuật toán sẽ tự động trừ điểm eGFR, ép cảnh báo rủi ro tăng lên để bám sát thực tế y khoa.

---

## Slide 6: XAI - Minh bạch hóa Trí tuệ Nhân tạo
*   **Vấn đề Hộp đen (Black-box):** AI thường chỉ đưa ra kết quả mà không giải thích lý do, gây thiếu tin cậy cho người dùng.
*   **Giải pháp (SHAP - SHapley Additive exPlanations):** 
    *   Tích hợp thư viện SHAP trực tiếp vào API Server.
    *   Mỗi khi người dùng bấm chẩn đoán, AI sẽ nội suy và "bóc tách" trọng số của từng hành vi.
    *   *Show hình ảnh màn hình XAI trên điện thoại:* Giải thích chi tiết yếu tố nào đẩy rủi ro lên (Màu đỏ), yếu tố nào kéo rủi ro xuống (Màu xanh) theo thời gian thực (Real-time).

---

## Slide 7: Giao diện Ứng dụng Thực tế (Frontend)
*   **Công nghệ:** Flutter Web (Giao diện) + FastAPI (Backend Python).
*   **Trải nghiệm người dùng (UX):**
    *   Thiết kế giao diện hiện đại, thân thiện với giới trẻ.
    *   Hỗ trợ 2 luồng: Phân tích thói quen (nhanh chóng) & Nhập chỉ số máu (chính xác cao).
    *   Đồng bộ logic: Mức độ rủi ro (Màu sắc) và Các lời khuyên (Nudge) luôn ăn khớp với nhau nhờ API trả về dữ liệu chuẩn hóa.

---

## Slide 8: Kết luận & Hướng phát triển
*   **Kết luận:** Đồ án đã hoàn thiện một quy trình Data Science từ A-Z (Data ➔ Train ➔ API ➔ App). Không che giấu "Negative Result" mà dùng kiến thức Kỹ thuật (Hybrid Heuristic & XAI) để xử lý triệt để.
*   **Hướng phát triển:**
    *   Thu thập thêm dữ liệu cộng đồng thực sự (vd: NHANES) thay vì dùng Synthetic Data để mô hình Giai đoạn 1 chính xác hơn.
    *   Triển khai hệ thống lên Server (VPS) và đóng gói thành Mobile App.
    *   Tích hợp lưu trữ hồ sơ bệnh án qua Firebase/SQL.

---

## Slide 9: Q&A (Hỏi & Đáp)
*   Cảm ơn thầy cô đã lắng nghe.
*   (Trang này nên để sẵn một mã QR hoặc link để Ban giám khảo dùng thử Web App ngay trên điện thoại của họ).
