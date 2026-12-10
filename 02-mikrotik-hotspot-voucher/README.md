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

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Topologi Lab GNS3 (NAT1 - MikroTik-CHR-1 - gns3-webterm-1)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/c16834d5-6a7e-42f0-bba8-c13c34322de8&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 1.&lt;/b&gt; Topologi Lab GNS3 (&lt;code&gt;NAT1&lt;/code&gt; → &lt;code&gt;MikroTik-CHR-1&lt;/code&gt; → &lt;code&gt;gns3-webterm-1&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

> **Catatan Lab:** Pada implementasi fisik, node `NAT1` setara dengan kabel internet dari modem ISP, `MikroTik-CHR-1` setara dengan router fisik (seperti hAP Lite), dan `gns3-webterm-1` menggantikan Access Point eksternal + perangkat pelanggan.

---

## ⚙️ Tahapan Konfigurasi

### 1. Reset Konfigurasi, Keamanan Login & Identity
* Login ke `MikroTik-CHR-1` melalui **Winbox**, lalu bersihkan konfigurasi bawaan (**Remove Configuration**) jika diperlukan.
* Masuk ke **System -> Users**, buat user admin baru dengan grup `full` dan password yang aman, lalu **Disable** user default `admin`.
* Masuk ke **System -> Identity**, ubah nama identitas router agar mudah dikenali.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;651&quot; alt=&quot;Konfigurasi User Baru dan Menonaktifkan User admin (System -&gt; Users)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/b67932b6-9e97-4f41-9e64-797d1c22da75&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 2.&lt;/b&gt; Pengaturan User Admin Baru &amp;amp; Menonaktifkan User Default &lt;code&gt;admin&lt;/code&gt; (&lt;code&gt;System -&amp;gt; Users&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;416&quot; alt=&quot;Pengaturan Identitas Router (System -&gt; Identity)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/10fb9c42-5d8d-4c7a-a254-919386d4d0fd&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 3.&lt;/b&gt; Mengubah Identitas Router (&lt;code&gt;System -&amp;gt; Identity&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

---

### 2. Penamaan Interface & Segmentasi Bridge (WAN & LAN)
* Masuk ke **Interfaces**, beri nama port sesuai fungsinya (misal `ether1` sebagai `ISP` dan `ether2` sebagai `hotspot1`).
* Masuk ke **Bridge**, buat dua bridge untuk memisahkan jalur WAN dan LAN:
  * `Bridge-WAN`: berisi port `ether1 (ISP)`.
  * `Bridge-LAN`: berisi port `ether2` (jalur client Hotspot).

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;456&quot; alt=&quot;Penamaan Interface Ethernet (Interfaces)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/2d215636-f2b9-4afb-9404-afd559a0f877&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 4.&lt;/b&gt; Penamaan Port Ethernet pada Menu &lt;code&gt;Interfaces&lt;/code&gt;&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;713&quot; alt=&quot;Pembuatan Bridge-WAN dan Bridge-LAN (Bridge)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/2770c08a-2355-4927-8457-76604cbf8c89&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 5.&lt;/b&gt; Pembuatan &amp;amp; Pemetaan Port &lt;code&gt;Bridge-WAN&lt;/code&gt; dan &lt;code&gt;Bridge-LAN&lt;/code&gt;&lt;/sub&gt;
&lt;/p&gt;

---

### 3. Konfigurasi Internet WAN (DHCP Client & DNS)
* Masuk ke **IP -> DHCP Client**, tambahkan interface `Bridge-WAN` hingga statusnya **bound** dan memperoleh IP otomatis dari `NAT1`.
* Masuk ke **IP -> DNS**, isi server DNS (misal `8.8.8.8` dan `8.8.4.4`) serta centang **Allow Remote Requests**.
* Lakukan uji koneksi dari **New Terminal** dengan perintah `ping google.com`.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Konfigurasi DHCP Client WAN (IP -&gt; DHCP Client)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/6e0a146e-a193-440d-a68c-928c8c9cdb4e&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 6.&lt;/b&gt; Status DHCP Client pada &lt;code&gt;Bridge-WAN&lt;/code&gt; (&lt;code&gt;IP -&amp;gt; DHCP Client&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;628&quot; alt=&quot;Konfigurasi DNS Server dan Allow Remote Requests (IP -&gt; DNS)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/178c8855-28f6-4b17-b977-2a6340569eae&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 7.&lt;/b&gt; Pengaturan DNS Server &amp;amp; &lt;i&gt;Allow Remote Requests&lt;/i&gt; (&lt;code&gt;IP -&amp;gt; DNS&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;672&quot; alt=&quot;Uji Koneksi Internet via Terminal MikroTik (ping google.com)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/5be3d0e6-32af-44e1-8894-2662a41b1dc9&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 8.&lt;/b&gt; Uji Koneksi Internet Router melalui &lt;code&gt;New Terminal&lt;/code&gt;&lt;/sub&gt;
&lt;/p&gt;

---

### 4. Konfigurasi IP LAN, DHCP Server & Firewall NAT
* Masuk ke **IP -> Addresses**, tambahkan IP gateway lokal pada `Bridge-LAN` (contoh: `10.10.10.1/24`).
* Masuk ke **IP -> DHCP Server**, jalankan **DHCP Setup** pada `Bridge-LAN` untuk menentukan *IP Pool* client.
* Masuk ke **IP -> Firewall -> NAT**, tambahkan rule `chain=srcnat`, `out-interface=Bridge-WAN`, `action=masquerade` agar client lokal dapat mengakses internet.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;652&quot; alt=&quot;Konfigurasi IP Address Gateway LAN (IP -&gt; Addresses)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/706ba1d9-58ef-4c59-a6f1-765cc9d98d8c&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 9.&lt;/b&gt; Penambahan IP Gateway Lokal untuk &lt;code&gt;Bridge-LAN&lt;/code&gt; (&lt;code&gt;IP -&amp;gt; Addresses&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Konfigurasi DHCP Server LAN (IP -&gt; DHCP Server)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/55f151b9-bf82-4922-af5c-fcbbd456e701&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 10.&lt;/b&gt; Konfigurasi DHCP Server untuk Client Hotspot (&lt;code&gt;IP -&amp;gt; DHCP Server&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Konfigurasi Firewall NAT Masquerade (IP -&gt; Firewall -&gt; NAT)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/be938356-bb00-41a0-96f3-58e2b50aa634&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 11.&lt;/b&gt; Rule Firewall NAT &lt;code&gt;masquerade&lt;/code&gt; pada &lt;code&gt;Bridge-WAN&lt;/code&gt; (&lt;code&gt;IP -&amp;gt; Firewall -&amp;gt; NAT&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

---

### 5. Aktivasi Hotspot Server & Sinkronisasi Waktu (SNTP)
* Masuk ke **IP -> Hotspot**, jalankan **Hotspot Setup** pada interface `Bridge-LAN`, lalu tentukan **DNS Name** portal login serta akun admin awal.
* Masuk ke **System -> SNTP Client**, aktifkan dan arahkan ke server NTP Indonesia agar jam router akurat untuk perhitungan masa aktif voucher.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;798&quot; alt=&quot;Konfigurasi Hotspot Server (IP -&gt; Hotspot)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/78dcc6af-729c-4986-8e82-af6c209844fa&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 12.&lt;/b&gt; Status Hotspot Server pada &lt;code&gt;Bridge-LAN&lt;/code&gt; (&lt;code&gt;IP -&amp;gt; Hotspot&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;535&quot; alt=&quot;Sinkronisasi Waktu SNTP Client (System -&gt; SNTP Client)&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/96ad76e4-ecdd-4929-b110-cab2c49c377c&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 13.&lt;/b&gt; Pengaturan Sinkronisasi Jam Router (&lt;code&gt;System -&amp;gt; SNTP Client&lt;/code&gt;)&lt;/sub&gt;
&lt;/p&gt;

---

### 6. Integrasi Mikhmon & Pembuatan Paket Voucher
* **Di MikroTik (`System -> Users`)**: Buat user group khusus `mikhmon` (izin `read`, `write`, `policy`/`api`, `sensitive`) beserta user API-nya.
* **Di Mikhmon Server**: Tambahkan router menggunakan IP gateway MikroTik, user API, dan DNS Name Hotspot, lalu uji koneksi (**Ping** & **Connect**).
* **Paket & Voucher**: Buat **User Profile** (paket harian/mingguan, limitasi bandwidth, mode *Remove & Record*), lalu lakukan **Generate** dan **Print** voucher.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Integrasi Router MikroTik pada Mikhmon Server&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/2accd700-4fdb-4f2e-8391-1a68bd905cf8&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 14.&lt;/b&gt; Integrasi &amp;amp; Koneksi Router MikroTik di Mikhmon&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Pembuatan User Profile Paket Tarif Voucher di Mikhmon&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/8dff36b6-8c42-470a-9fb7-b18c1e8f8fd1&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 15.&lt;/b&gt; Konfigurasi &lt;i&gt;User Profile&lt;/i&gt; / Paket Tarif Voucher di Mikhmon&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Generate Kode Voucher di Mikhmon&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/2c4c2e10-eee8-435a-9352-0fda4a260b7f&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 16.&lt;/b&gt; Proses &lt;i&gt;Generate&lt;/i&gt; Voucher pada Mikhmon&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;850&quot; alt=&quot;Daftar dan Cetak Voucher di Mikhmon&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/762437a6-e8d4-4021-a0e9-20fdbd109d62&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 17.&lt;/b&gt; Daftar Voucher yang Siap Digunakan / Dicetak&lt;/sub&gt;
&lt;/p&gt;

---

## 🧪 Pengujian di Client (`gns3-webterm-1`)

1. Buka console **gns3-webterm-1** di GNS3 dan pastikan client memperoleh IP DHCP dari subnet Hotspot.
2. Buka browser di webterm untuk memverifikasi *redirect* otomatis ke halaman login Hotspot.
3. Login menggunakan kode voucher yang sudah dibuat di Mikhmon dan uji akses internet.

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;800&quot; alt=&quot;Pengujian Client gns3-webterm-1 - Tahap 1&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/4e5a9a7a-5e46-45a6-88da-d4b8d3ddca02&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 18.&lt;/b&gt; Pengujian pada &lt;code&gt;gns3-webterm-1&lt;/code&gt; — Pemeriksaan IP DHCP &amp;amp; Koneksi Client&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;800&quot; alt=&quot;Pengujian Client gns3-webterm-1 - Tahap 2&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/44428dc6-f502-4281-a65b-c9fb640838b3&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 19.&lt;/b&gt; Pengujian pada &lt;code&gt;gns3-webterm-1&lt;/code&gt; — Tampilan Halaman Login Portal Hotspot&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;800&quot; alt=&quot;Pengujian Client gns3-webterm-1 - Tahap 3&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/d5f7c1ae-8a27-43ea-992d-78b4c95959d7&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 20.&lt;/b&gt; Pengujian pada &lt;code&gt;gns3-webterm-1&lt;/code&gt; — Proses Login Menggunakan Kode Voucher&lt;/sub&gt;
&lt;/p&gt;

&lt;p align=&quot;center&quot;&gt;
  &lt;img width=&quot;800&quot; alt=&quot;Pengujian Client gns3-webterm-1 - Tahap 4&quot; src=&quot;https://www.google.com/search?q=https://github.com/user-attachments/assets/45a15634-5fd8-4bfc-804c-ca1626891458&quot; /&gt;
  &lt;br /&gt;
  &lt;sub&gt;&lt;b&gt;Gambar 21.&lt;/b&gt; Pengujian pada &lt;code&gt;gns3-webterm-1&lt;/code&gt; — Status Terhubung &amp;amp; Uji Akses Internet&lt;/sub&gt;
&lt;/p&gt;
