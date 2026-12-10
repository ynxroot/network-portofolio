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

```text
  [ Internet / NAT1 (GNS3 Cloud) ]
                 |
                 |  ether1 (WAN / ISP)
                 v
       [ MikroTik-CHR-1 ]
                 |
                 |  ether2-4 (LAN / Hotspot)
                 v
       [ gns3-webterm-1 ]
    (Client Browser & Terminal)
```

<p align="center">
  <img width="900" alt="Topologi GNS3" src="https://github.com/user-attachments/assets/c16834d5-6a7e-42f0-bba8-c13c34322de8" />
  <br><em>Gambar 1. Topologi lab di GNS3</em>
</p>

> **Catatan Lab:** Pada implementasi fisik, node `NAT1` setara dengan kabel internet dari modem ISP, `MikroTik-CHR-1` setara dengan router fisik (seperti hAP Lite), dan `gns3-webterm-1` menggantikan Access Point eksternal + perangkat pelanggan.

---

## ⚙️ Tahapan Konfigurasi

### 1. Reset Konfigurasi, Keamanan Login & Identity
* Login ke `MikroTik-CHR-1` melalui **Winbox**, lalu bersihkan konfigurasi bawaan (**Remove Configuration**) jika diperlukan.
* Masuk ke **System -> Users**, buat user admin baru dengan grup `full` dan password yang aman, lalu **Disable** user default `admin`.
* Masuk ke **System -> Identity**, ubah nama identitas router agar mudah dikenali.

<p align="center">
  <img width="650" alt="System Users" src="https://github.com/user-attachments/assets/b67932b6-9e97-4f41-9e64-797d1c22da75" />
  <br><em>Gambar 2. User admin baru dibuat, user default dinonaktifkan</em>
</p>

<p align="center">
  <img width="420" alt="System Identity" src="https://github.com/user-attachments/assets/10fb9c42-5d8d-4c7a-a254-919386d4d0fd" />
  <br><em>Gambar 3. Pengaturan Identity router</em>
</p>

---

### 2. Penamaan Interface & Segmentasi Bridge (WAN & LAN)
* Masuk ke **Interfaces**, beri nama port sesuai fungsinya (misal `ether1` sebagai `ISP` dan `ether2` sebagai `hotspot1`).
* Masuk ke **Bridge**, buat dua bridge untuk memisahkan jalur WAN dan LAN:
  * `Bridge-WAN`: berisi port `ether1 (ISP)`.
  * `Bridge-LAN`: berisi port `ether2-4` (jalur client Hotspot).

<p align="center">
  <img width="650" alt="Interface" src="https://github.com/user-attachments/assets/2d215636-f2b9-4afb-9404-afd559a0f877" />
  <br><em>Gambar 4. Penamaan interface</em>
</p>

<p align="center">
  <img width="700" alt="Bridge" src="https://github.com/user-attachments/assets/2770c08a-2355-4927-8457-76604cbf8c89" />
  <br><em>Gambar 5. Bridge WAN dan LAN</em>
</p>

---

### 3. Konfigurasi Internet WAN (DHCP Client & DNS)
* Masuk ke **IP -> DHCP Client**, tambahkan interface `Bridge-WAN` hingga statusnya **bound** dan memperoleh IP otomatis dari `NAT1`.
* Masuk ke **IP -> DNS**, isi server DNS (misal `8.8.8.8` dan `8.8.4.4`) serta centang **Allow Remote Requests**.
* Lakukan uji koneksi dari **New Terminal** dengan perintah `ping google.com`.

<p align="center">
  <img width="850" alt="DHCP Client" src="https://github.com/user-attachments/assets/6e0a146e-a193-440d-a68c-928c8c9cdb4e" />
  <br><em>Gambar 6. DHCP Client status bound</em>
</p>

<p align="center">
  <img width="500" alt="DNS Settings" src="https://github.com/user-attachments/assets/178c8855-28f6-4b17-b977-2a6340569eae" />
  <img width="500" alt="Ping Google" src="https://github.com/user-attachments/assets/5be3d0e6-32af-44e1-8894-2662a41b1dc9" />
  <br><em>Gambar 7. Pengaturan DNS (kiri) dan uji ping (kanan)</em>
</p>

---

### 4. Konfigurasi IP LAN, DHCP Server & Firewall NAT
* Masuk ke **IP -> Addresses**, tambahkan IP gateway lokal pada `Bridge-LAN` (contoh: `10.10.10.100/24`).
* Masuk ke **IP -> DHCP Server**, jalankan **DHCP Setup** pada `Bridge-LAN` untuk menentukan *IP Pool* client.
* Masuk ke **IP -> Firewall -> NAT**, tambahkan rule `chain=srcnat`, `out-interface=Bridge-WAN`, `action=masquerade` agar client lokal dapat mengakses internet.

<p align="center">
  <img width="650" alt="IP Address" src="https://github.com/user-attachments/assets/706ba1d9-58ef-4c59-a6f1-765cc9d98d8c" />
  <br><em>Gambar 8. IP gateway LAN</em>
</p>

<p align="center">
  <img width="850" alt="DHCP Server" src="https://github.com/user-attachments/assets/55f151b9-bf82-4922-af5c-fcbbd456e701" />
  <br><em>Gambar 9. DHCP Server</em>
</p>

<p align="center">
  <img width="900" alt="NAT Masquerade" src="https://github.com/user-attachments/assets/be938356-bb00-41a0-96f3-58e2b50aa634" />
  <br><em>Gambar 10. Rule NAT masquerade</em>
</p>

---

### 5. Aktivasi Hotspot Server & Sinkronisasi Waktu (SNTP)
* Masuk ke **IP -> Hotspot**, jalankan **Hotspot Setup** pada interface `Bridge-LAN`, lalu tentukan **DNS Name** portal login serta akun admin awal.
* Masuk ke **System -> SNTP Client**, aktifkan dan arahkan ke server NTP Indonesia agar jam router akurat untuk perhitungan masa aktif voucher.

<p align="center">
  <img width="800" alt="Hotspot" src="https://github.com/user-attachments/assets/78dcc6af-729c-4986-8e82-af6c209844fa" />
  <br><em>Gambar 11. Hotspot Server aktif</em>
</p>

<p align="center">
  <img width="530" alt="SNTP Client" src="https://github.com/user-attachments/assets/96ad76e4-ecdd-4929-b110-cab2c49c377c" />
  <br><em>Gambar 12. SNTP Client</em>
</p>

---

### 6. Integrasi Mikhmon & Pembuatan Paket Voucher
* **Di MikroTik (`System -> Users`)**: Buat user group khusus `mikhmon` (izin `read`, `write`, `policy`/`api`, `sensitive`) beserta user API-nya.
* **Di Mikhmon Server**: Tambahkan router menggunakan IP gateway MikroTik, user API, dan DNS Name Hotspot, lalu uji koneksi (**Ping** & **Connect**).
* **Paket & Voucher**: Buat **User Profile** (paket harian/mingguan, limitasi bandwidth, mode *Remove & Record*), lalu lakukan **Generate** dan **Print** voucher.

<p align="center">
  <img width="900" alt="Mikhmon 1" src="https://github.com/user-attachments/assets/2accd700-4fdb-4f2e-8391-1a68bd905cf8" />
  <br><em>Gambar 13. Koneksi router di Mikhmon</em>
</p>

<p align="center">
  <img width="900" alt="Mikhmon 2" src="https://github.com/user-attachments/assets/8dff36b6-8c42-470a-9fb7-b18c1e8f8fd1" />
  <br><em>Gambar 14. User Profile / paket</em>
</p>

<p align="center">
  <img width="900" alt="Mikhmon 3" src="https://github.com/user-attachments/assets/2c4c2e10-eee8-435a-9352-0fda4a260b7f" />
  <br><em>Gambar 15. Generate voucher</em>
</p>

<p align="center">
  <img width="900" alt="Mikhmon 4" src="https://github.com/user-attachments/assets/762437a6-e8d4-4021-a0e9-20fdbd109d62" />
  <br><em>Gambar 16. Cetak voucher</em>
</p>

---

## 🧪 Pengujian di Client (`gns3-webterm-1`)

1. Buka console **gns3-webterm-1** di GNS3 dan pastikan client memperoleh IP DHCP dari subnet Hotspot.
2. Buka browser di webterm untuk memverifikasi *redirect* otomatis ke halaman login Hotspot.
3. Login menggunakan kode voucher yang sudah dibuat di Mikhmon dan uji akses internet.

<p align="center">
  <img width="520" alt="Redirect login" src="https://github.com/user-attachments/assets/4e5a9a7a-5e46-45a6-88da-d4b8d3ddca02" />
  <img width="520" alt="Halaman login" src="https://github.com/user-attachments/assets/44428dc6-f502-4281-a65b-c9fb640838b3" />
  <br><em>Gambar 17. Redirect otomatis dan halaman login Hotspot</em>
</p>

<p align="center">
  <img width="520" alt="Login berhasil" src="https://github.com/user-attachments/assets/d5f7c1ae-8a27-43ea-992d-78b4c95959d7" />
  <img width="520" alt="Akses internet" src="https://github.com/user-attachments/assets/45a15634-5fd8-4bfc-804c-ca1626891458" />
  <br><em>Gambar 18. Login berhasil dan akses internet</em>
</p>
