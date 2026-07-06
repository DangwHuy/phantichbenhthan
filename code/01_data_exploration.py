import pandas as pd
import os

# Đường dẫn đến các thư mục dữ liệu
base_dir = r"d:\Đồ án chuyên ngành khoa học dữ liệu"
hanh_vi_path = os.path.join(base_dir, "Hanh_vi", "Chronic_Kidney_Dsease_data.csv")
phan_tich_enhanced_path = os.path.join(base_dir, "Phan_Tich", "CKD_Dataset_Enhanced.csv")

def main():
    print("="*50)
    print("1. THU THẬP VÀ ĐỌC DỮ LIỆU")
    print("="*50)
    # Tải dữ liệu
    df_hanh_vi = pd.read_csv(hanh_vi_path)
    df_pt_enhanced = pd.read_csv(phan_tich_enhanced_path)

    print(f"[+] Tập Hành Vi (Chronic_Kidney_Dsease_data.csv): {df_hanh_vi.shape[0]} dòng, {df_hanh_vi.shape[1]} cột")
    print(f"[+] Tập Phân Tích Enhanced: {df_pt_enhanced.shape[0]} dòng, {df_pt_enhanced.shape[1]} cột")

    print("\n" + "="*50)
    print("2. KIỂM TRA DỮ LIỆU THIẾU (MISSING VALUES) VÀ TRÙNG LẶP")
    print("="*50)
    
    # Kiểm tra trùng lặp
    dup_hanh_vi = df_hanh_vi.duplicated().sum()
    dup_pt = df_pt_enhanced.duplicated().sum()
    print(f"[+] Số dòng trùng lặp tập Hành Vi: {dup_hanh_vi}")
    print(f"[+] Số dòng trùng lặp tập Phân Tích: {dup_pt}")

    # Kiểm tra missing values
    missing_hv = df_hanh_vi.isnull().sum()
    missing_hv = missing_hv[missing_hv > 0]
    print(f"\n[+] Số cột có giá trị thiếu tập Hành Vi: {len(missing_hv)}")
    if len(missing_hv) > 0:
        print(missing_hv)
        
    missing_pt = df_pt_enhanced.isnull().sum()
    missing_pt = missing_pt[missing_pt > 0]
    print(f"[+] Số cột có giá trị thiếu tập Phân Tích: {len(missing_pt)}")
    if len(missing_pt) > 0:
        print(missing_pt.head())

    print("\n" + "="*50)
    print("3. PHÂN TÍCH ĐỘ TUỔI (Kiểm tra tệp khách hàng mục tiêu là Giới trẻ)")
    print("="*50)
    print("Thống kê cột Tuổi (Age) tập Hành Vi:")
    print(df_hanh_vi['Age'].describe())
    
    youth_threshold = 35 # Định nghĩa giới trẻ (dưới 35 tuổi)
    youth_df = df_hanh_vi[df_hanh_vi['Age'] <= youth_threshold]
    print(f"\n[+] Số lượng người trẻ (<= {youth_threshold} tuổi): {len(youth_df)} người (chiếm {(len(youth_df)/len(df_hanh_vi))*100:.2f}%)")

if __name__ == "__main__":
    main()
