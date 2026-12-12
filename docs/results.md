# Kết quả kiểm thử & Đánh giá hệ thống (Results & Evaluation)

## 1. Bảng tổng hợp kết quả kiểm thử (3 kịch bản)

| STT | Kịch bản tấn công | Công cụ | Cảnh báo ghi nhận (Suricata / Kibana) | Kết quả xử lý |
| :---: | :--- | :--- | :--- | :--- |
| 1 | Port Scan (TCP SYN) | `nmap -sS` | `SYN SCAN` (`sid:1000002`) | Phát hiện & ghi log đầy đủ |
| 2 | Web Vulnerability Scan | `nikto` | `ET WEB_SERVER ...` | Phát hiện & ghi log đầy đủ |
| 3 | DoS SYN Flood | `hping3 -S --flood` | `SURICATA STREAM 3way handshake SYNACK with wrong ack` | Phát hiện bất thường luồng TCP |

---

## 2. Kiểm chứng tính năng ngăn chặn (IPS — Block Offenders)
Khi bật chế độ **Block Offenders** kết hợp **Kill States** (chặn theo `SRC`) trên Suricata:
* Ngay sau khi phát hiện hành vi tấn công, địa chỉ IP của máy Kali Linux tự động bị đưa vào danh sách chặn (**Services → Suricata → Blocks**).
* Chạy lại lệnh quét cổng `nmap` từ IP đã bị chặn cho kết quả **999 filtered ports** (toàn bộ gói tin bị tường lửa âm thầm loại bỏ, không nhận được phản hồi).

![IP Attacker bị đưa vào danh sách chặn](images/suricata-blocked-ip.png)
![Nmap trả về 999 filtered ports sau khi bị chặn](images/nmap-filtered-after-block.png)

---

## 3. Observations & Limitations (Nhận xét & Hạn chế)

* **Phát hiện SYN Flood còn mang tính gián tiếp:** Cảnh báo `SURICATA STREAM 3way handshake SYNACK with wrong ack` chỉ là dấu hiệu gián tiếp của lỗi bắt tay TCP trong quá trình bị flood, chưa phải rule phát hiện SYN Flood chuyên biệt.
  * *Hướng cải tiến:* Bổ sung custom rule sử dụng cơ chế `threshold` theo cờ `flags:S` và `track by_dst` để đếm tổng lượng gói SYN đổ về một đích trong đơn vị thời gian.
* **Độ trễ chặn gói ở chế độ Legacy Mode:** Do Legacy Mode hoạt động dựa trên bản sao gói tin (`libpcap`) rồi mới chèn lệnh chặn IP vào bảng `pf` của pfSense, một lượng nhỏ gói tin tấn công ban đầu vẫn có thể lọt qua trước khi IP nguồn bị khóa hoàn toàn (muốn chặn tức thì cần chuyển sang **Inline IPS Mode** với card mạng hỗ trợ Netmap).
* **Chưa đánh giá định lượng độ chính xác:** Bài lab mới dừng ở mức kiểm chứng chức năng phát hiện/ngăn chặn (functional testing), chưa xây dựng tập dữ liệu nền (normal traffic) để đo đạc tỷ lệ báo động giả (**False Positive**) và bỏ sót (**False Negative**).