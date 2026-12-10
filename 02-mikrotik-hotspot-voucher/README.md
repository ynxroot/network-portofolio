# Implementasi MikroTik Hotspot & Sistem WiFi Voucheran (GNS3 Lab)

Dokumentasi proyek portofolio jaringan komputer ini disusun untuk mensimulasikan implementasi router gateway **WiFi Voucheran** skala pemula menggunakan **MikroTik Cloud Hosted Router (CHR)** pada simulator **GNS3** di sistem operasi **Linux Mint XFCE**, dengan **Winbox** sebagai alat manajemen dan **gns3-webterm** sebagai client uji.

---

## 🛠️ Lingkungan Lab & Perangkat Lunak

| Komponen | Spesifikasi | Peran dalam Simulasi |
| :--- | :--- | :--- |
| **Host OS** | Linux Mint XFCE | Sistem operasi utama laptop |
| **Simulator** | GNS3 v2.2.63 | Menjalankan topologi jaringan virtual |
| **Router** | MikroTik CHR (`MikroTik-CHR-1`) | Router utama gateway & Hotspot Server |
| **Sumber Internet** | GNS3 `NAT1` | Simulasi jalur internet dari ISP / Modem |
| **Client Uji** | `gns3-webterm-1` | Pengujian DHCP, halaman login Hotspot, dan akses internet |
| **Manajemen** | Winbox | Konfigurasi GUI MikroTik |
| **Billing Voucher** | Mikhmon Server | Pembuatan profil tarif, generate, dan cetak voucher |

---

## 📐 Skema Topologi Jaringan

Berikut adalah skema topologi lab virtual yang dirancang di GNS3 untuk mensimulasikan alur internet dari ISP hingga ke perangkat client Hotspot:

```text
  [ Internet / NAT1 (GNS3 Cloud) ]
                 |
                 |  ether1 (WAN / ISP)
                 v
       [ MikroTik-CHR-1 ]
                 |
                 |  ether2 (LAN / Hotspot)
                 v
       [ gns3-webterm-1 ]
    (Client Browser & Terminal)
```

&lt;!-- <img width="1920" height="1047" alt="image" src="https://github.com/user-attachments/assets/c16834d5-6a7e-42f0-bba8-c13c34322de8" />
 --&gt;

> **Catatan Lab:** Pada implementasi fisik, node `NAT1` setara dengan kabel internet dari modem ISP, `MikroTik-CHR-1` setara dengan router fisik (seperti hAP Lite), dan `gns3-webterm-1` menggantikan Access Point eksternal + perangkat pelanggan.

---

## ⚙️ Tahapan Konfigurasi

### 1. Reset Konfigurasi, Keamanan Login & Identity
* Login ke `MikroTik-CHR-1` melalui **Winbox**, lalu bersihkan konfigurasi bawaan (**Remove Configuration**) jika diperlukan.
* Masuk ke **System -> Users**, buat user admin baru dengan grup `full` dan password yang aman, lalu **Disable** user default `admin`.
* Masuk ke **System -> Identity**, ubah nama identitas router agar mudah dikenali.

&lt;!-- Paste/drag screenshot System -&gt; Users &amp; Identity di Winbox di sini --&gt;

---

### 2. Penamaan Interface & Segmentasi Bridge (WAN & LAN)
* Masuk ke **Interfaces**, beri nama port sesuai fungsinya (misal `ether1` sebagai `ISP` dan `ether2` sebagai `hotspot1`).
* Masuk ke **Bridge**, buat dua bridge untuk memisahkan jalur WAN dan LAN:
  * `Bridge-WAN`: berisi port `ether1 (ISP)`.
  * `Bridge-LAN`: berisi port `ether2` (jalur client Hotspot).

&lt;!-- Paste/drag screenshot Interfaces &amp; Bridge di Winbox di sini --&gt;

---

### 3. Konfigurasi Internet WAN (DHCP Client & DNS)
* Masuk ke **IP -> DHCP Client**, tambahkan interface `Bridge-WAN` hingga statusnya **bound** dan memperoleh IP otomatis dari `NAT1`.
* Masuk ke **IP -> DNS**, isi server DNS (misal `8.8.8.8` dan `8.8.4.4`) serta centang **Allow Remote Requests**.
* Lakukan uji koneksi dari **New Terminal** dengan perintah `ping google.com`.

&lt;!-- Paste/drag screenshot DHCP Client, DNS, &amp; Ping Terminal di sini --&gt;

---

### 4. Konfigurasi IP LAN, DHCP Server & Firewall NAT
* Masuk ke **IP -> Addresses**, tambahkan IP gateway lokal pada `Bridge-LAN` (contoh: `10.10.10.1/24`).
* Masuk ke **IP -> DHCP Server**, jalankan **DHCP Setup** pada `Bridge-LAN` untuk menentukan *IP Pool* client.
* Masuk ke **IP -> Firewall -> NAT**, tambahkan rule `chain=srcnat`, `out-interface=Bridge-WAN`, `action=masquerade` agar client lokal dapat mengakses internet.

&lt;!-- Paste/drag screenshot IP Addresses, DHCP Server, &amp; Firewall NAT di sini --&gt;

---

### 5. Aktivasi Hotspot Server & Sinkronisasi Waktu (SNTP)
* Masuk ke **IP -> Hotspot**, jalankan **Hotspot Setup** pada interface `Bridge-LAN`, lalu tentukan **DNS Name** portal login serta akun admin awal.
* Masuk ke **System -> SNTP Client**, aktifkan dan arahkan ke server NTP Indonesia agar jam router akurat untuk perhitungan masa aktif voucher.

&lt;!-- Paste/drag screenshot Hotspot Setup &amp; SNTP Client di sini --&gt;

---

### 6. Integrasi Mikhmon & Pembuatan Paket Voucher
* **Di MikroTik (`System -> Users`)**: Buat user group khusus `mikhmon` (izin `read`, `write`, `policy`/`api`, `sensitive`) beserta user API-nya.
* **Di Mikhmon Server**: Tambahkan router menggunakan IP gateway MikroTik, user API, dan DNS Name Hotspot, lalu uji koneksi (**Ping** & **Connect**).
* **Paket & Voucher**: Buat **User Profile** (paket harian/mingguan, limitasi bandwidth, mode *Remove & Record*), lalu lakukan **Generate** dan **Print** voucher.

&lt;!-- Paste/drag screenshot Dashboard Mikhmon &amp; Daftar Voucher di sini --&gt;

---

## 🧪 Pengujian di Client (`gns3-webterm-1`)

1. Buka console **gns3-webterm-1** di GNS3 dan pastikan client memperoleh IP DHCP dari subnet Hotspot.
2. Buka browser di webterm untuk memverifikasi *redirect* otomatis ke halaman login Hotspot.
3. Login menggunakan kode voucher yang sudah dibuat di Mikhmon dan uji akses internet.

&lt;!-- Paste/drag screenshot Halaman Login Hotspot &amp; Uji Koneksi di gns3-webterm-1 di sini --&gt;
