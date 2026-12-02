# Logstash Pipeline — pfSense & Suricata

Pipeline tiếp nhận log Syslog từ pfSense/Suricata, phân tách trường bằng Grok và đẩy dữ liệu về Elasticsearch.

## 1. Kiến trúc Pipeline (`pfsense-suricata.conf`)
* **Input:** Lắng nghe giao thức Syslog trên cổng `5140`.
* **Filter:** Kiểm tra log chứa chuỗi `"suricata"` trong `[event][original]`, sau đó dùng `grok` để trích xuất thông tin cảnh báo. Nếu không khớp, gắn thẻ `_grok_suricata_failure`.
* **Output:** Gửi dữ liệu đã chuẩn hóa tới Elasticsearch (`https://192.168.1.102:9200`) theo index hằng ngày `soc-pfsense-YYYY.MM.dd` sử dụng kết nối HTTPS (`http_ca.crt`).

## 2. Các trường (Fields) được trích xuất
| Trường | Mô tả |
| :--- | :--- |
| `gid`, `sid`, `rev` | ID định danh và phiên bản của rule Suricata |
| `alert_description` | Nội dung mô tả cảnh báo tấn công |
| `classification` | Phân loại mối đe dọa |
| `priority` | Mức độ ưu tiên (1 = cao nhất) |
| `proto` | Giao thức mạng (TCP, UDP, ICMP...) |
| `src_ip`, `src_port` | Địa chỉ IP và cổng nguồn (kẻ tấn công) |
| `dest_ip`, `dest_port` | Địa chỉ IP và cổng đích (mục tiêu) |

## 3. Cấu hình mật khẩu bằng Logstash Keystore
Không lưu mật khẩu dạng chữ rõ trong file `.conf`. Tạo biến môi trường `ES_PWD` trên máy chủ ELK trước khi khởi chạy:
```bash
sudo /usr/share/logstash/bin/logstash-keystore create
sudo /usr/share/logstash/bin/logstash-keystore add ES_PWD