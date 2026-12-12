# Setup Guide — Mini SOC Lab (pfSense + Suricata + ELK Stack)

Tài liệu hướng dẫn từng bước dựng lại toàn bộ hệ thống Mini SOC Lab trên VMware Workstation Pro.

---

## 1. Yêu cầu hệ thống & Bộ cài
* **Phần mềm ảo hóa:** VMware Workstation Pro
* **Phần cứng khuyến nghị:** RAM từ 16 GB trở lên, ổ đĩa trống tối thiểu 150 GB
* **File ISO cần chuẩn bị:**
  * pfSense CE `2.7.2`
  * Ubuntu Server `24.04 LTS`
  * Kali Linux
  * Windows 10

## 2. Cấu hình mạng ảo (VMware Virtual Network Editor)
Mở **Edit → Virtual Network Editor** (chọn *Change Settings* bằng quyền Administrator):
* **VMnet8 (NAT):** Dải mạng `192.168.6.0/24` (đóng vai trò mạng WAN/Internet).
* **VMnet2 (Host-only):** Dải mạng `192.168.1.0/24`, **bỏ tick** *Use local DHCP service* (để pfSense làm DHCP/Gateway cho mạng LAN).

## 3. Quy hoạch máy ảo (5 VMs)

| VM | Hệ điều hành | RAM | CPU | Card mạng (Adapter) | Địa chỉ IP | Vai trò |
| :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **pfSense** | pfSense CE 2.7.2 | 2 GB | 2 | VMnet8 (WAN) + VMnet2 (LAN) | WAN: `192.168.6.132`<br>LAN: `192.168.1.1/24` | Firewall & Suricata IDS/IPS |
| **ELK-Server** | Ubuntu Server 24.04 | 6–8 GB | 4 | VMnet2 | `192.168.1.102` | SIEM (Elasticsearch, Logstash, Kibana) |
| **Web-Victim** | Ubuntu Server 24.04 | 2 GB | 2 | VMnet2 | `192.168.1.129` | Máy chủ Web mục tiêu (Port 80) |
| **SOC-Analyst** | Windows 10 | 4 GB | 2 | VMnet2 | `192.168.1.10` | Máy trạm truy cập pfSense & Kibana |
| **Attacker** | Kali Linux | 2 GB | 2 | VMnet8 | `192.168.6.x` (DHCP) | Máy tấn công (Nmap, Nikto, hping3) |

---

## 4. Cài đặt pfSense
1. Tạo máy ảo gắn 2 card mạng: **VMnet8** (`em0` - WAN) và **VMnet2** (`em1` - LAN).
2. Cài đặt pfSense từ ISO, gán giao diện:
   * `em0` → **WAN** (nhận IP động DHCP từ VMnet8: `192.168.6.132`).
   * `em1` → **LAN** (đặt IP tĩnh `192.168.1.1/24`, bật DHCP Server nếu cần).
3. Từ máy Windows 10 (`192.168.1.10`), truy cập `https://192.168.1.1` để cấu hình Firewall Rules và NAT Port Forward (chi tiết xem tại `configs/pfsense/README.md`).

---

## 5. Cài đặt ELK Stack (Trên Ubuntu Server `192.168.1.102`)

### 5.1. Thêm kho lưu trữ Elastic 8.x và cài đặt
```bash
wget -qO - [https://artifacts.elastic.co/GPG-KEY-elasticsearch](https://artifacts.elastic.co/GPG-KEY-elasticsearch) | sudo gpg --dearmor -o /usr/share/keyrings/elastic.gpg
echo "deb [signed-by=/usr/share/keyrings/elastic.gpg] [https://artifacts.elastic.co/packages/8.x/apt](https://artifacts.elastic.co/packages/8.x/apt) stable main" | sudo tee /etc/apt/sources.list.d/elastic-8.x.list
sudo apt update
sudo apt install elasticsearch kibana logstash -y
```
> **Lưu ý:** Ghi lại mật khẩu của tài khoản `elastic` hiển thị trên màn hình ngay sau khi cài xong Elasticsearch (không đưa mật khẩu này vào file cấu hình hay GitHub).

### 5.2. Kích hoạt dịch vụ và kiểm tra Elasticsearch
```bash
sudo systemctl enable --now elasticsearch
sudo systemctl enable --now kibana
sudo systemctl enable --now logstash
curl -k -u elastic https://localhost:9200
```
*Xác nhận:* Lệnh `curl` trả về JSON chứa thông tin cluster và dòng `"tagline": "You Know, for Search"`.

### 5.3. Cấu hình truy cập Kibana từ mạng LAN
Mở file `/etc/kibana/kibana.yml`, bỏ dấu `#` và chỉnh dòng sau để máy Windows 10 có thể truy cập:
```yaml
server.host: "0.0.0.0"
```
Khởi động lại Kibana:
```bash
sudo systemctl restart kibana
```

### 5.4. Cấu hình Logstash Keystore & Pipeline
1. Tạo Keystore lưu mật khẩu `ES_PWD` và phân quyền cho user `logstash`:
   ```bash
   sudo /usr/share/logstash/bin/logstash-keystore --path.settings /etc/logstash create
   sudo /usr/share/logstash/bin/logstash-keystore --path.settings /etc/logstash add ES_PWD
   sudo chown logstash:logstash /etc/logstash/logstash.keystore
   ```
2. Copy file `configs/logstash/pfsense-suricata.conf` vào `/etc/logstash/conf.d/` và kiểm tra cú pháp:
   ```bash
   sudo /usr/share/logstash/bin/logstash --path.settings /etc/logstash -t -f /etc/logstash/conf.d/pfsense-suricata.conf
   sudo systemctl restart logstash
   ```

---

## 6. Cài đặt Suricata trên pfSense
1. Vào **System → Package Manager → Available Packages**, tìm và cài đặt **Suricata**.
2. Vào **Services → Suricata → Global Settings**, bật bộ luật **ETOpen Emerging Threats** và cập nhật ở tab **Updates**.
3. Tạo giao diện giám sát trên **WAN (`em0`)**, bật **Legacy Mode**, **Block Offenders**, **Kill States**, chọn **Which IP to Block: SRC**, và thêm rule từ `configs/suricata/custom.rules` (chi tiết xem tại `configs/suricata/README.md`).

---

## 7. Nối log từ pfSense sang Logstash
1. **Bật gửi cảnh báo Suricata vào System Log:**
   * Trên pfSense vào **Services → Suricata → chọn WAN → tab Logging Settings** → tick **Send Alerts to System Log** (`Facility: LOCAL1`, `Priority: NOTICE`).
2. **Bật Remote Logging trên pfSense:**
   * Vào **Status → System Logs → Settings** → tick **Enable Remote Logging**.
   * **Remote log servers:** `192.168.1.102:5140`.
   * **Remote Syslog Contents:** Chọn **Everything**.
3. **Kiểm tra gói tin log đến máy chủ ELK:**
   ```bash
   sudo tcpdump -i any port 5140 -n
   ```
   *Xác nhận:* Thấy các gói tin UDP từ `192.168.1.1` gửi tới `192.168.1.102.5140`.
4. **Kiểm tra Index đã được tạo trên Elasticsearch:**
   ```bash
   curl -k -u elastic "https://localhost:9200/_cat/indices/soc-pfsense-*?v"
   ```
   *Xác nhận:* Xuất hiện index dạng `soc-pfsense-YYYY.MM.dd` với số lượng `docs.count` lớn hơn 0.

---

## 8. Cấu hình Kibana Dashboard
1. Từ máy Windows 10 (`192.168.1.10`), mở trình duyệt truy cập `http://192.168.1.102:5601`.
2. Import file `kibana/soc-dashboard.ndjson` theo hướng dẫn tại `kibana/README.md`.

---

## 9. Kiểm tra tổng thể
1. Từ máy **Kali Linux** (`VMnet8`), thử ping tới WAN pfSense (`192.168.6.132`) hoặc chạy quét cổng nhanh `nmap -sS -p 1-100 192.168.6.132`.
2. Kiểm tra tab **Alerts** trên Suricata và **Dashboard** trên Kibana xem cảnh báo có hiển thị đầy đủ `src_ip`, `dest_ip`, `alert_description` hay không.

---

## 10. Troubleshooting (Các lỗi thường gặp & Cách xử lý)

| Triệu chứng / Lỗi | Nguyên nhân phổ biến | Cách khắc phục |
| :--- | :--- | :--- |
| **Logstash không nhận được log từ pfSense** | Firewall Ubuntu (`ufw`) chặn cổng `5140`, hoặc sai địa chỉ IP/cổng trong Remote Logging. | Chạy `sudo ufw allow 5140/udp` trên máy ELK; dùng `tcpdump -i any port 5140 -n` để kiểm tra gói tin đến. |
| **Log vào Kibana nhưng không tách được `src_ip`, `alert_description`** | Biểu thức Grok không khớp định dạng log thực tế (có gắn thẻ `_grok_suricata_failure`). | Mở **Kibana → Discover**, copy giá trị trường `event.original` rồi đưa vào **Dev Tools → Grok Debugger** để chỉnh lại pattern. |
| **Không truy cập được giao diện web Kibana từ Windows 10** | `server.host` trong `/etc/kibana/kibana.yml` vẫn để mặc định `localhost`, hoặc bị `ufw` chặn cổng `5601`. | Đổi thành `server.host: "0.0.0.0"`, chạy `sudo ufw allow 5601/tcp` và `sudo systemctl restart kibana`. |
| **Index `soc-pfsense-*` luôn ở trạng thái `yellow`** | Mặc định Elasticsearch tạo 1 shard replica, nhưng lab chỉ chạy 1 node duy nhất (Single Node) nên không có nơi lưu bản sao. | Chạy lệnh đặt số replica về `0` trong **Kibana → Dev Tools**:<br>`PUT /soc-pfsense-*/_settings { "index": { "number_of_replicas": 0 } }` |
| **Lỗi `logstash-keystore` không tìm thấy thư mục `/usr/share/logstash/config`** | Bản cài đặt qua APT trên Ubuntu lưu cấu hình ở `/etc/logstash`. | Luôn thêm cờ `--path.settings /etc/logstash` khi chạy lệnh `logstash-keystore`, sau đó cấp quyền `sudo chown logstash:logstash /etc/logstash/logstash.keystore`. |