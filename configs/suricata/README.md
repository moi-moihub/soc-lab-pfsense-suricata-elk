# Cấu hình Suricata IDS/IPS trên pfSense

Tài liệu ghi lại các thiết lập cốt lõi của Suricata dùng để phát hiện và ngăn chặn quét cổng (Port Scan), quét lỗ hổng web (Web Scan) và tấn công SYN Flood trong hệ thống Mini SOC Lab.

## 1. Thông tin môi trường
* **Firewall:** pfSense CE `2.7.2`
* **IDS/IPS Package:** Suricata (cài đặt trực tiếp qua pfSense Package Manager)
* **Bộ luật (Rule sets):** ETOpen Emerging Threats kết hợp với `custom.rules` tự viết.
* **Giao diện giám sát:** WAN (`em0`) hoạt động ở chế độ **Legacy Mode**.

## 2. Bảng thiết lập quan trọng

| Thiết lập | Giá trị |
| :--- | :--- |
| **Interface** | WAN (`em0`) |
| **IPS Mode** | Legacy Mode |
| **Block Offenders** | Bật (Enabled) |
| **Kill States** | Bật (Enabled) |
| **Which IP to Block** | `SRC` (Chặn IP nguồn tấn công) |
| **Send Alerts to System Log** | Bật (`Facility: LOCAL1`, `Priority: NOTICE`) |
| **Rule set** | ETOpen Emerging Threats + `custom.rules` |

## 3. Custom Rules (`custom.rules`)
* **`sid:1000001` (`PING DETECTED`):** Phát hiện gói tin ICMP Echo Request (`itype:8`) hướng vào mạng nội bộ `$HOME_NET`.
* **`sid:1000002` (`SYN SCAN`):** Phát hiện hành vi quét cổng TCP SYN khi một IP nguồn gửi từ 20 gói SYN trở lên trong vòng 5 giây.