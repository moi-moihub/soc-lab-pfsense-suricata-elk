# Cấu hình Firewall & Routing trên pfSense

Tài liệu mô tả cấu hình giao diện mạng, luật tường lửa (Firewall Rules), NAT Port Forward và chuyển tiếp log (Remote Logging) từ pfSense sang máy chủ ELK Stack.

> **Lưu ý bảo mật:** File `config.xml` gốc không được đưa vào repository vì chứa hash mật khẩu quản trị và khóa riêng tư.

## 1. Cấu hình Interfaces

| Interface | Adapter (VMware) | Dải mạng | Địa chỉ IP |
| :--- | :--- | :--- | :--- |
| **WAN (`em0`)** | VMnet8 | `192.168.6.0/24` | `192.168.6.132` (DHCP) |
| **LAN (`em1`)** | VMnet2 | `192.168.1.0/24` | `192.168.1.1/24` |

## 2. Firewall Rules (Giao diện WAN)

Thứ tự ưu tiên các luật áp dụng trên cổng WAN (`em0`):
1. **Pass IPv4 ICMP** từ `any` đến `WAN address` — phục vụ kiểm tra kết nối (ping).
2. **Pass IPv4 TCP** từ `any` đến `192.168.1.129:80` — luật tự động sinh ra từ cấu hình NAT Port Forward cho Web Server.
3. **Default deny** — chặn toàn bộ các lưu lượng không khớp với luật phía trên (mặc định của pfSense).

## 3. NAT Port Forward
* **Interface:** `WAN`
* **Protocol:** `TCP`
* **Destination:** `WAN address`, Port `80` (HTTP)
* **Redirect target IP:** `192.168.1.129` (Ubuntu Web Server), Port `80`

## 4. Remote Logging (Đẩy log sang ELK Stack)
* **Đường dẫn:** `Status` → `System Logs` → `Settings`
* **Enable Remote Logging:** Bật (Checked)
* **Remote log servers:** `192.168.1.102:5140`
* **Remote Syslog Contents:** Chọn **Everything** (gửi toàn bộ log hệ thống và cảnh báo Suricata).

## 5. Ảnh chụp minh họa
*(Bỏ dấu chú thích hoặc cập nhật đúng tên file ảnh sau khi copy ảnh vào `docs/images/`)*

![Firewall Rules trên WAN](../../docs/images/pfsense-wan-rules.png)
![Cấu hình NAT Port Forward](../../docs/images/pfsense-nat.png)
![Cấu hình Remote Logging](../../docs/images/pfsense-remote-logging.png)