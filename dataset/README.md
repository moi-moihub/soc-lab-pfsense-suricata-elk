# Sample Alerts Dataset

Tập dữ liệu mẫu ghi nhận các cảnh báo an ninh mạng thu thập từ hệ thống Mini SOC Lab.

* **Nguồn dữ liệu:** Suricata IDS/IPS trên pfSense → Logstash → Elasticsearch (`soc-pfsense-*`).
* **Số lượng bản ghi:** 500 dòng (mẫu trích xuất từ dữ liệu kiểm thử).
* **Các cột chính:** `@timestamp`, `src_ip`, `dest_ip`, `src_port`, `dest_port`, `proto`, `sid`, `alert_description`, `classification`, `priority` *(tùy chỉnh theo các trường thực tế xuất ra từ Kibana)*.
* **Trạng thái nhãn (Labels):** Chưa gán nhãn sẵn. Có thể gán nhãn theo 3 kịch bản tấn công (`nmap`, `nikto`, `hping3`) dựa trên mốc thời gian `@timestamp` và nội dung `alert_description`.
* **Lưu ý bảo mật:** Toàn bộ dữ liệu được sinh ra trong môi trường lab cô lập; các địa chỉ IP đều là dải IP riêng (Private IP: `192.168.6.0/24`, `192.168.1.0/24`).