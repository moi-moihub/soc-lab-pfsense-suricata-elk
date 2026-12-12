# Kịch bản tấn công mô phỏng (Attack Scenarios)

> ⚠️ **Cảnh báo pháp lý & đạo đức:** Chỉ thực hiện các lệnh trong tài liệu này bên trong môi trường lab cô lập do bạn sở hữu. Không sử dụng các công cụ và kỹ thuật này trên bất kỳ hệ thống nào không được phép.

## Tổng quan 3 kịch bản kiểm thử

| Mục | Kịch bản 1: Nmap | Kịch bản 2: Nikto | Kịch bản 3: hping3 |
| :--- | :--- | :--- | :--- |
| **Lệnh** | `sudo nmap -sS 192.168.6.132` | `nikto -h http://192.168.6.132` | `sudo hping3 -S --flood -p 80 192.168.6.132` |
| **Mục tiêu** | WAN pfSense (NAT → Victim) | Web Server qua cổng 80 | Cổng 80 (HTTP) |
| **Alert mong đợi** | `SYN SCAN` | `ET WEB_SERVER ...` | `SURICATA STREAM 3way handshake SYNACK with wrong ack` |

---

## Kịch bản 1: Quét cổng TCP SYN (Nmap)
* **Mục tiêu:** Rà quét các cổng đang mở trên giao diện WAN của pfSense (`192.168.6.132`), vốn đang NAT cổng 80 vào máy chủ Web Victim (`192.168.1.129`).
* **Lệnh thực thi (trên Kali Linux):**
  ```bash
  sudo nmap -sS 192.168.6.132
  ```
* **Alert quan sát được (Suricata):** Kích hoạt rule tự viết `sid:1000002` với thông điệp `SYN SCAN` khi lượng gói SYN vượt ngưỡng (20 gói / 5 giây).
* **Hiển thị trên Kibana:** Log được Logstash phân tách thành công các trường `src_ip` (IP Kali), `dest_ip` (`192.168.6.132`), `alert_description` (`SYN SCAN`) và hiển thị trên bảng danh sách tấn công.

![Nmap Attack Command](images/nmap-command.png)
![Nmap Suricata Alert](images/nmap-suricata-alert.png)
![Nmap Kibana View](images/nmap-kibana.png)

---

## Kịch bản 2: Quét lỗ hổng Web (Nikto)
* **Mục tiêu:** Dò tìm đường dẫn nhạy cảm, phiên bản máy chủ và lỗ hổng cấu hình trên Web Server thông qua cổng 80 (`http://192.168.6.132`).
* **Lệnh thực thi (trên Kali Linux):**
  ```bash
  nikto -h [http://192.168.6.132](http://192.168.6.132)
  ```
* **Alert quan sát được (Suricata):** Bộ luật ETOpen Emerging Threats phát hiện chuỗi request bất thường và sinh hàng loạt cảnh báo nhóm `ET WEB_SERVER ...` / `ET SCAN ...`.
* **Hiển thị trên Kibana:** Biểu đồ **Công cụ tấn công** (Pie/Donut) và **Thời gian tấn công** (Area) ghi nhận lưu lượng cảnh báo tăng đột biến theo nhóm rule Web Server.

![Nikto Attack Command](images/nikto-command.png)
![Nikto Suricata Alert](images/nikto-suricata-alert.png)
![Nikto Kibana View](images/nikto-kibana.png)

---

## Kịch bản 3: Tấn công từ chối dịch vụ SYN Flood (hping3)
* **Mục tiêu:** Làm cạn kiệt tài nguyên kết nối nửa mở (half-open connections) trên cổng 80 của mục tiêu `192.168.6.132`.
* **Lệnh thực thi (trên Kali Linux):**
  ```bash
  sudo hping3 -S --flood -p 80 192.168.6.132
  ```
* **Alert quan sát được (Suricata):** Ghi nhận bất thường ở tầng bắt tay TCP với cảnh báo `SURICATA STREAM 3way handshake SYNACK with wrong ack`.
* **Hiển thị trên Kibana:** Chỉ số **Số lượng bản ghi** (Metric) và biểu đồ **Top IP tấn công** (Bar) tăng vọt chỉ trong vài giây.

![hping3 Attack Command](images/hping3-command.png)
![hping3 Suricata Alert](images/hping3-suricata-alert.png)
![hping3 Kibana View](images/hping3-kibana.png)