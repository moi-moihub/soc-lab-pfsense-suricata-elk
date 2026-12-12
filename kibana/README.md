# Kibana Dashboard — Giám sát an ninh hệ thống

Tài liệu hướng dẫn import và mô tả các biểu đồ trực quan hóa dữ liệu cảnh báo từ pfSense/Suricata trên Kibana.

## 1. Hướng dẫn Import Dashboard
1. Tạo index có dữ liệu (hoặc khởi chạy lab và bắn tấn công mẫu để sinh log vào index `soc-pfsense-*`) trước khi import.
2. Mở Kibana → menu **☰** → **Stack Management** → **Saved Objects** → bấm **Import**.
3. Chọn file `soc-dashboard.ndjson` trong thư mục này và bấm **Import**.
4. Nếu Kibana báo xung đột **Data View**, chọn **Create new**.
5. Mở mục **Analytics → Dashboard** → chọn **"Giám sát an ninh hệ thống hoạt động"** và chỉnh **Time Range** (khoảng thời gian) cho phù hợp với thời điểm có log.

## 2. Danh sách các Visualization

| Visualization | Loại biểu đồ | Trường dữ liệu (Fields) |
| :--- | :--- | :--- |
| **Số lượng bản ghi** | Metric | `Records` |
| **Top IP tấn công** | Bar | `src_ip` |
| **Công cụ tấn công** | Pie / Donut | `alert_description` |
| **Thời gian tấn công** | Area | `@timestamp`, break down theo `alert_description` |
| **Danh sách tấn công** | Data Table | `src_ip`, `dest_ip`, `alert_description` |

## 3. Ảnh chụp Dashboard
![Kibana SOC Dashboard](../docs/images/kibana-dashboard.png)