
# KIẾN THỨC VÀ ĐỘNG LỰC BẢO MẬT PHẦN MỀM

## Software Security in Practice: Knowledge and Motivation

![Ruby](https://img.shields.io/badge/Ruby-3.2-red)
![Bash](https://img.shields.io/badge/Bash-Scripting-green)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-orange)

## 1. Giới thiệu đề tài

Đề tài nghiên cứu tái lập một phần và mở rộng bài báo khoa học
"Software security in practice: knowledge and motivation"
của Assal và cộng sự (2025).

Nghiên cứu tập trung vào cách lập trình viên tiếp thu kiến thức
bảo mật phần mềm, các yếu tố thúc đẩy và những rào cản ảnh hưởng
đến việc thực hành bảo mật trong quá trình phát triển phần mềm.

Do không có toàn bộ dữ liệu phỏng vấn của bài báo gốc, đề tài
sử dụng hai bộ dữ liệu khảo sát độc lập để phân tích, đối chiếu
và mở rộng các phát hiện của nghiên cứu.

### Thông tin sinh viên

- Sinh viên: Trần Nguyễn Khánh Ngọc
- MSSV: 1150080109
- Lớp: 11-ĐH-CNPM2
- Học phần: An toàn và bảo mật hệ thống thông tin
- Hình thức: Đề tài nghiên cứu cuối kỳ

## 2. Mục tiêu nghiên cứu

- Phân tích các phương thức tiếp thu kiến thức bảo mật.
- Xác định những rào cản ảnh hưởng đến thực hành bảo mật.
- Tái lập hệ thống mã tham chiếu của bài báo gốc.
- Phân tích dữ liệu định lượng và định tính.
- Đánh giá độ nhạy của kết quả mã hóa.
- Đối chiếu kết quả với nghiên cứu gốc.
- Xây dựng quy trình thực nghiệm có khả năng tái tạo.

## 3. Nguồn dữ liệu

### Dataset 1: Secure Software Development Education Survey 2024

- Nguồn: Linux Foundation và OpenSSF.
- Tổng số người tham gia: 398.
- Nhóm phân tích chính: 199 người.
- Nội dung: Nguồn học bảo mật, đào tạo và rào cản bảo mật.

DOI: https://doi.org/10.70828/CADL1649

### Dataset 2: Mobile Application Security Survey

Tên nghiên cứu:
A Developer-Centric Study Exploring Mobile Application
Security Practices and Challenges.

- Nguồn: Zenodo.
- Số người tham gia: 137.
- Số đơn vị phản hồi văn bản được phân tích: 338.
- Nội dung: Nhận thức, kiến thức, nguồn học tập và khó khăn
  trong bảo mật ứng dụng di động.

Dataset: https://zenodo.org/records/13731929

### Bài báo gốc

Software security in practice: knowledge and motivation.

DOI: https://doi.org/10.1093/cybsec/tyaf005

Hai bộ dữ liệu được phân tích riêng biệt, không gộp thành
một mẫu khảo sát chung.

## 4. Công nghệ sử dụng

| Công nghệ | Mục đích |
|---|---|
| Ubuntu 24.04 | Môi trường thực nghiệm |
| WSL2 | Chạy Ubuntu trên Windows |
| Ruby 3.2 | Xử lý CSV, thống kê và phân tích |
| Bash | Tự động hóa quy trình thực nghiệm |
| CSV | Lưu trữ dữ liệu và kết quả |
| SVG | Trực quan hóa kết quả |
| SHA-256 | Kiểm tra tính toàn vẹn dữ liệu |
| Git/GitHub | Quản lý mã nguồn |

Chương trình thực nghiệm sử dụng Bash và Ruby, không yêu cầu
Python hoặc huấn luyện mô hình Machine Learning.

## 5. Phương pháp nghiên cứu

### Phân tích định lượng

- Thống kê tần suất câu trả lời.
- Tính tỷ lệ phần trăm theo từng câu hỏi.
- Phân tích nguồn học kiến thức bảo mật.
- Phân tích rào cản đào tạo và thực hành bảo mật.

### Phân tích định tính

Xây dựng 33 mã tham chiếu từ bài báo gốc:

| Nhóm mã | Số lượng |
|---|---:|
| Knowledge (K01-K12) | 12 |
| Motivation (M01-M12) | 12 |
| Amotivation (A01-A09) | 9 |
| Tổng cộng | 33 |

Quy trình mã hóa:

1. Chuẩn bị 338 đơn vị phản hồi văn bản.
2. Thực nghiệm Pilot trên 40 đơn vị.
3. Phân chia 298 đơn vị còn lại thành 6 batch.
4. Sử dụng AI hỗ trợ đề xuất mã.
5. Kiểm duyệt kết quả bằng người đánh giá.
6. Tổng hợp và kiểm tra các mã tham chiếu.
7. Phân tích độ nhạy và chuẩn hóa chủ đề.

### Phân tích độ nhạy

| Kịch bản | Số lượt ánh xạ mã |
|---|---:|
| Baseline | 83 |
| Inclusive | 80 |
| Strict | 51 |

Các số liệu trên là số lượt ánh xạ mã, không phải số người
tham gia khảo sát.

## 6. Cấu trúc thư mục

```text
LAB_AT_BMHTTT_CK/
├── README.md
├── README_final.md
├── .gitignore
├── data/                  # Dữ liệu đầu vào (cục bộ)
├── docs/                  # Tài liệu nghiên cứu
├── logs/                  # Nhật ký thực nghiệm (cục bộ)
├── replication/
│   ├── analysis/          # Dữ liệu mã hóa chi tiết (cục bộ)
│   ├── codebook/          # Hệ thống mã tham chiếu
│   └── source/            # Tài liệu bài báo (cục bộ)
├── results/
│   ├── charts/            # 12 biểu đồ SVG
│   ├── phase1/            # Kết quả định lượng
│   └── qualitative/
│       ├── pilot/
│       ├── baseline_v1/
│       ├── combined/
│       └── phase07_final/
└── scripts/               # Mã nguồn Bash và Ruby
```

Các thư mục được đánh dấu cục bộ không được công bố đầy đủ
trên repository công khai.

## 7. Hướng dẫn cài đặt

### Bước 1: Cài đặt Ubuntu trên Windows

Mở CMD hoặc PowerShell với quyền Administrator:

```bash
wsl --install -d Ubuntu-24.04
```

Khởi động lại máy nếu hệ thống yêu cầu.

Mở Ubuntu:

```bash
wsl -d Ubuntu-24.04
```

Nếu đã cài Ubuntu, có thể bỏ qua bước cài đặt.

### Bước 2: Cài đặt môi trường

```bash
sudo apt update
sudo apt install -y ruby-full git coreutils
```

Kiểm tra phiên bản:

```bash
ruby --version
bash --version
git --version
```

### Bước 3: Tải mã nguồn

```bash
git clone https://github.com/khanhngoc2062004/LAB_AT_BMHTTT_CK.git

cd LAB_AT_BMHTTT_CK
```

### Bước 4: Chuẩn bị dữ liệu

Tải dữ liệu từ các nguồn được cung cấp tại mục 3.

Dữ liệu cần được chuẩn hóa sang định dạng CSV UTF-8,
đúng cấu trúc mà chương trình yêu cầu.

```text
data/
├── education.csv
├── mobile.csv
└── mobile_questions.csv
```

Để chạy lại toàn bộ thực nghiệm định tính, cần bổ sung
các bảng mã hóa, kết quả kiểm duyệt và dữ liệu audit
trong thư mục replication/analysis/.

Các dữ liệu chi tiết không được công bố đầy đủ nhằm
bảo vệ thông tin người tham gia và tuân thủ điều kiện
chia sẻ dữ liệu của nguồn nghiên cứu.

Repository công khai chưa phải gói thực nghiệm độc lập
có thể chạy đầy đủ ngay sau khi clone.

## 8. Hướng dẫn chạy chương trình

Thực hiện các lệnh từ thư mục gốc của project.

### 8.1. Chạy phân tích định lượng

Sau khi chuẩn bị đầy đủ dữ liệu đầu vào:

```bash
bash scripts/run_final.sh
```

### 8.2. Kiểm tra Codebook

```bash
ruby scripts/validate_codebook.rb
```

### 8.3. Chạy demo tổng hợp

Trên môi trường đã có đầy đủ dữ liệu và các tệp
thực nghiệm cần thiết:

```bash
bash scripts/run_final_demo.sh
```

Kết quả kỳ vọng:

- Tổng hợp kết quả định lượng.
- Tổng hợp kết quả định tính.
- Phân tích Baseline, Inclusive và Strict.
- Tạo các biểu đồ thực nghiệm.

### 8.4. Xem biểu đồ

```bash
ls results/charts/
```

Nếu sử dụng WSL trên Windows:

```bash
explorer.exe "$(wslpath -w "$PWD/results/charts")"
```

### 8.5. Kiểm tra tính toàn vẹn dữ liệu

Trên bản thực nghiệm cục bộ có đầy đủ nhật ký checksum:

```bash
sha256sum -c logs/input_sha256.txt
sha256sum -c logs/qualitative_baseline_sha256.txt
sha256sum -c logs/phase07_final_sha256.txt
```

## 9. Kết quả thực nghiệm

### Kết quả định lượng

| Nội dung | Kết quả |
|---|---:|
| Tự học kiến thức bảo mật | 74,87% |
| Học qua công việc | 70,35% |
| Rào cản về thời gian | 65,64% |
| Đánh giá bảo mật rất hoặc cực kỳ quan trọng | 72,26% |
| Cho rằng tài liệu học chưa đầy đủ | 59,12% |

Các tỷ lệ sử dụng mẫu số riêng tương ứng với từng câu hỏi.

### Kết quả định tính

| Nội dung | Số lượng |
|---|---:|
| Đơn vị phản hồi được kiểm duyệt | 338 |
| Đơn vị đủ điều kiện | 317 |
| Mã tham chiếu | 33 |
| Lượt ánh xạ Baseline | 83 |
| Lượt ánh xạ Inclusive | 80 |
| Lượt ánh xạ Strict | 51 |
| Chủ đề được ghi nhận | 48 |
| Nhóm chủ đề chuẩn hóa | 8 |
| Biểu đồ thực nghiệm | 12 |

### Biểu đồ kết quả

#### Nguồn học kiến thức bảo mật

![Education](results/charts/02_education_q17.svg)

#### Rào cản thực hành bảo mật

![Barriers](results/charts/03_education_q28.svg)

#### Nhận thức về tầm quan trọng của bảo mật

![Importance](results/charts/05_mobile_importance.svg)

#### Phân tích độ nhạy

![Sensitivity](results/charts/09_scenarios.svg)

#### Đối chiếu mã tham chiếu

![Codes](results/charts/10_codes.svg)

#### Các nhóm chủ đề

![Themes](results/charts/12_themes.svg)

## 10. Đóng góp của đề tài

- Tái lập một phần khung phân loại kiến thức và động lực
  bảo mật của bài báo gốc.
- Đối chiếu kết quả trên hai bộ dữ liệu khảo sát độc lập.
- Bổ sung phân tích định lượng.
- Xây dựng quy trình mã hóa có kiểm duyệt.
- Thực hiện phân tích độ nhạy theo ba kịch bản.
- Ghi nhận chủ đề học tập bảo mật với sự hỗ trợ của AI.
- Xây dựng quy trình thực nghiệm bằng Bash và Ruby.

## 11. Giới hạn nghiên cứu

- Không sử dụng được toàn bộ dữ liệu phỏng vấn gốc.
- Chưa tái lập hoàn toàn phương pháp Grounded Theory.
- Chưa kiểm định đầy đủ lý thuyết Self-Determination Theory.
- Dữ liệu khảo sát dựa trên phản hồi tự báo cáo.
- Quá trình mã hóa có AI hỗ trợ và một người kiểm duyệt.
- Chưa đánh giá độ tin cậy giữa nhiều người mã hóa độc lập.
- Không suy luận quan hệ nhân quả từ kết quả thống kê.
- Không xem số lượt ánh xạ mã là tỷ lệ phổ biến trong
  toàn bộ cộng đồng lập trình viên.

## 12. Tài liệu tham khảo

1. Assal, H. và cộng sự (2025).
   Software security in practice: knowledge and motivation.
   Journal of Cybersecurity.
   https://doi.org/10.1093/cybsec/tyaf005

2. Linux Foundation và OpenSSF (2024).
   Secure Software Development Education Survey.
   https://doi.org/10.70828/CADL1649

3. A Developer-Centric Study Exploring Mobile Application
   Security Practices and Challenges (2024).
   https://zenodo.org/records/13731929

## 13. Kết luận

Đề tài cung cấp bằng chứng tương đồng với một phần phát hiện
của bài báo gốc về phương thức tiếp thu kiến thức bảo mật,
đồng thời bổ sung kết quả thống kê, các rào cản và chủ đề
học tập mới.

Nghiên cứu hướng đến việc nâng cao nhận thức, cải thiện
đào tạo và hỗ trợ lập trình viên thực hành bảo mật hiệu quả.

---

Project nghiên cứu cuối kỳ - An toàn và bảo mật hệ thống thông tin.

Thực hiện bởi Trần Nguyễn Khánh Ngọc.
