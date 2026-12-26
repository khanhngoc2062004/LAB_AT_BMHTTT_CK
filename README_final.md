# Software security in practice — partial replication and empirical extension

Nghiên cứu đối chiếu một phần Assal et al. (2025), DOI: 10.1093/cybsec/tyaf005. Công cụ thực nghiệm: Bash và Ruby (đã sử dụng Ruby 3.2.3 trên Ubuntu WSL2).

## Dữ liệu và phương pháp
Education Survey: 398 người, nhóm nghề nghiệp phân tích 199. Mobile Survey: 137 người, 338 đơn vị văn bản, 317 đủ điều kiện. Không gộp hai mẫu. Codebook gồm 12 mã kiến thức và 21 mã động lực/thiếu động lực. Mã hóa có đề xuất hỗ trợ AI và kiểm duyệt của sinh viên, không có đánh giá liên mã hóa độc lập.

## Chạy demo
Tại thư mục dự án: `bash scripts/run_final_demo.sh`. Cần đầy đủ dữ liệu, quyết định đã duyệt, script và manifest SHA-256 từ các giai đoạn trước. Demo kiểm tra hash, tái tổng hợp định tính, tái phân tích độ nhạy, so sánh CSV với kết quả đã lưu và tạo 12 SVG trong thư mục demo mới. Biểu đồ đọc kết quả định lượng đã lưu, không tái chạy tiền xử lý dữ liệu khảo sát thô.

## Kết quả
Baseline 83, Inclusive 80, Strict 51 lượt ánh xạ. Strict gồm 49 lượt kiến thức và 2 lượt thiếu động lực tương đồng về chủ đề. Không xác nhận đầy đủ SDT, không đo hiệu quả học tập hoặc quan hệ nhân quả. 48 chủ đề được chuẩn hóa thành 8 nhóm. Xem `docs/paper_comparison_final.md`.

## Công bố mã nguồn
Chỉ đưa lên GitHub dữ liệu được phép phân phối. Kiểm tra giấy phép từng nguồn, loại bỏ thông tin nhận dạng và thông tin xác thực. Không đưa PDF hoặc dữ liệu khảo sát thô lên kho công khai khi chưa xác nhận quyền. Không tuyên bố tái lập đầy đủ phỏng vấn gốc.
