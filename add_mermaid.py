import re

file_path = r'd:\Đồ án chuyên ngành khoa học dữ liệu\code\09_data_science_evaluation.py'

with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

mermaid_diagram = """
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
"""

# Insert the Mermaid diagram into the markdown report content in the script
if "```mermaid" not in code:
    code = code.replace('## 3. Toàn bộ quy trình thực hiện', '## 3. Toàn bộ quy trình thực hiện\n' + mermaid_diagram)
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(code)
    print("Mermaid diagram added to 09_data_science_evaluation.py")
