# 🛡️ Mini SOC Lab: pfSense + Suricata + ELK Stack

Hệ thống phát hiện và giám sát tấn công mạng quy mô lab: phát hiện Port Scan, Web Vulnerability Scan và SYN Flood, tập trung log về ELK Stack và trực quan hóa trên Kibana.

![Kibana SOC Dashboard](docs/images/kibana-dashboard.png)

## ✨ Tính năng
- **Firewall & Routing:** pfSense với NAT Port Forward cho Web Server và chính sách Default Deny trên WAN.
- **IDS/IPS:** Suricata chạy bộ luật ETOpen Emerging Threats kết hợp `custom.rules`, bật **Block Offenders** tự động chặn IP tấn công.
- **Log Pipeline:** Chuyển tiếp Syslog từ pfSense → Logstash (phân tách trường bằng Grok, bảo mật mật khẩu với Keystore) → Elasticsearch → Kibana.
- **Giám sát & Dữ liệu:** Dashboard 5 panel trực quan hóa cảnh báo, hỗ trợ xuất CSV phục vụ phân tích sau sự cố.

## 🏗️ Kiến trúc hệ thống
![Architecture](docs/images/architecture.png)

| Vùng mạng | Dải mạng | Thiết bị |
| :--- | :--- | :--- |
| **WAN (VMnet8)** | `192.168.6.0/24` | Kali Linux (Attacker), pfSense WAN (`192.168.6.132`) |
| **LAN (VMnet2)** | `192.168.1.0/24` | pfSense LAN (`192.168.1.1`), Web Victim (`192.168.1.129`), ELK Server (`192.168.1.102`), Windows 10 (`192.168.1.10`) |

## 🧰 Công nghệ sử dụng
`pfSense 2.7.2` · `Suricata` · `Elasticsearch 8.19` · `Logstash` · `Kibana` · `VMware Workstation` · `Kali Linux`

## 🚀 Bắt đầu nhanh
Xem hướng dẫn dựng lab chi tiết và xử lý lỗi tại: **[docs/setup-guide.md](docs/setup-guide.md)**

## 🎯 Kết quả kiểm thử

| Kịch bản | Công cụ | Alert ghi nhận | Kết quả |
| :--- | :--- | :--- | :--- |
| **Port Scan** | `nmap -sS` | `SYN SCAN` (`sid:1000002`) | Phát hiện & chặn IP |
| **Web Scan** | `nikto` | `ET WEB_SERVER ...` | Phát hiện & ghi log |
| **DoS (SYN Flood)** | `hping3` | `SURICATA STREAM 3way handshake SYNACK with wrong ack` | Phát hiện bất thường |

Chi tiết kịch bản và đánh giá xem tại **[docs/attack-scenarios.md](docs/attack-scenarios.md)** và **[docs/results.md](docs/results.md)**.

## 📂 Cấu trúc repo
```text
soc-lab-pfsense-suricata-elk/
├── attack-scripts/
│   └── run_scenarios.sh          # Script tự động hóa 3 kịch bản tấn công trên Kali
├── configs/
│   ├── logstash/
│   │   ├── pfsense-suricata.conf # Pipeline nhận Syslog, parse Grok và đẩy về ES
│   │   └── README.md
│   ├── pfsense/
│   │   └── README.md             # Cấu hình Interface, Firewall Rules, NAT, Remote Logging
│   └── suricata/
│       ├── custom.rules          # Rule tự viết phát hiện ICMP Ping & TCP SYN Scan
│       └── README.md
├── dataset/
│   ├── sample-alerts.csv         # 500 bản ghi cảnh báo mẫu xuất từ Kibana
│   └── README.md
├── docs/
│   ├── images/                   # Sơ đồ kiến trúc và ảnh chụp minh họa
│   ├── attack-scenarios.md       # Chi tiết 3 kịch bản kiểm thử
│   ├── results.md                # Bảng kết quả, kiểm chứng IPS & đánh giá hạn chế
│   └── setup-guide.md            # Hướng dẫn dựng lại toàn bộ lab + Troubleshooting
├── kibana/
│   ├── soc-dashboard.ndjson      # File export Dashboard & Data View
│   └── README.md
├── .gitignore
├── LICENSE
└── README.md
```

## ⚠️ Hạn chế & Hướng phát triển
- **Hạn chế hiện tại:** Chế độ Legacy Mode có độ trễ chặn gói ban đầu; rule SYN Flood mang tính gián tiếp; chưa đo tỷ lệ False Positive/Negative.
- **Hướng mở rộng:** Tích hợp **Wazuh** (HIDS/Endpoint monitoring), tự động hóa phản ứng **SOAR**, gửi cảnh báo thời gian thực qua **Telegram Bot**, ứng dụng **ML Anomaly Detection** và ánh xạ cảnh báo theo khung **MITRE ATT&CK**.

## ⚖️ Lưu ý
> Chỉ sử dụng tài liệu và script trong repository này cho mục đích học tập, nghiên cứu bên trong môi trường lab cô lập do bạn sở hữu.

## 📄 License
Phát hành theo giấy phép [MIT License](LICENSE).