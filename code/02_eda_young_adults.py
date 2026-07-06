import pandas as pd
import os
import matplotlib.pyplot as plt
import seaborn as sns

# Đường dẫn
base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
hanh_vi_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
output_dir = os.path.join(base_dir, "output_eda")

# Tạo thư mục chứa biểu đồ nếu chưa có
if not os.path.exists(output_dir):
    os.makedirs(output_dir)

def main():
    print("="*60)
    print("PHÂN TÍCH TƯƠNG QUAN (EDA) - NHÓM GIỚI TRẺ (<= 35 TUỔI)")
    print("="*60)
    
    # 1. Tải và lọc dữ liệu
    df = pd.read_csv(hanh_vi_path)
    youth_df = df[df['Age'] <= 35].copy()
    print(f"[+] Kích thước tệp khách hàng trẻ tuổi: {youth_df.shape[0]} bệnh nhân.\n")

    # 2. Chỉ định các cột hành vi và chỉ số y khoa để so sánh
    behaviors = ['Smoking', 'AlcoholConsumption', 'PhysicalActivity', 'DietQuality', 'SleepQuality']
    medical_indicators = ['GFR', 'SerumCreatinine', 'SystolicBP', 'ProteinInUrine', 'HbA1c']
    
    # 3. Tính ma trận tương quan (Pearson)
    corr_matrix = youth_df[behaviors + medical_indicators].corr()
    
    # Chỉ lấy phần giao nhau giữa Hành vi (Rows) và Y tế (Cols)
    corr_focus = corr_matrix.loc[behaviors, medical_indicators]
    
    print("[+] MA TRẬN TƯƠNG QUAN GIỮA HÀNH VI VÀ CHỈ SỐ Y TẾ (Pearson):")
    print("-" * 60)
    print(corr_focus.round(3))
    print("-" * 60)
    
    # 4. Vẽ Heatmap
    plt.figure(figsize=(10, 6))
    sns.heatmap(corr_focus, annot=True, cmap='coolwarm', fmt=".2f", vmin=-1, vmax=1)
    plt.title('Correlation: Behaviors vs Medical Indicators (Youth <= 35)', pad=15)
    plt.tight_layout()
    
    # Lưu ảnh biểu đồ
    heatmap_path = os.path.join(output_dir, "correlation_heatmap_youth.png")
    plt.savefig(heatmap_path, dpi=300)
    print(f"\n[+] Đã xuất biểu đồ Heatmap thành công tại:")
    print(f"    -> {heatmap_path}")
    
    # 5. Phân tích chi tiết nhanh (Insights)
    print("\n[+] KẾT LUẬN SƠ BỘ TỪ DATA:")
    
    print("\n1. GFR (Mức lọc cầu thận - Càng cao càng tốt):")
    print("   Thói quen ảnh hưởng tích cực (làm tăng GFR):")
    gfr_pos = corr_focus['GFR'][corr_focus['GFR'] > 0].sort_values(ascending=False)
    for k, v in gfr_pos.items():
        print(f"   - {k}: {v:.3f}")
        
    print("   Thói quen ảnh hưởng tiêu cực (làm giảm GFR):")
    gfr_neg = corr_focus['GFR'][corr_focus['GFR'] < 0].sort_values()
    for k, v in gfr_neg.items():
        print(f"   - {k}: {v:.3f}")

    print("\n2. Serum Creatinine (Creatinine huyết thanh - Càng thấp càng tốt):")
    print("   Thói quen làm TĂNG Creatinine (xấu):")
    crea_pos = corr_focus['SerumCreatinine'][corr_focus['SerumCreatinine'] > 0].sort_values(ascending=False)
    for k, v in crea_pos.items():
        print(f"   - {k}: {v:.3f}")
        
    print("   Thói quen làm GIẢM Creatinine (tốt):")
    crea_neg = corr_focus['SerumCreatinine'][corr_focus['SerumCreatinine'] < 0].sort_values()
    for k, v in crea_neg.items():
        print(f"   - {k}: {v:.3f}")

if __name__ == "__main__":
    main()
