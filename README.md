# ⚽ eFootball Tournament — Versi Rust

Website manajemen & publik turnamen komunitas eFootball Mobile, ditulis ulang **100% Rust**:
satu binary ringan (Axum) yang me-render semua halaman di server (template maud) dan menyimpan
data ke file `data.json`. Tanpa framework JavaScript, tanpa build frontend.

> Folder `../efootball-tournament/` berisi versi JavaScript sebelumnya — tetap disimpan sebagai cadangan/referensi.

## 🚀 Menjalankan

Butuh Rust toolchain (sudah terpasang di mesin ini via rustup: cargo/rustc 1.101):

```bash
cd efootball-rust
cargo run --release      # atau: ./target/release/efootball-tournament
# buka http://localhost:8080
```

Konfigurasi lewat environment variable:
- `PORT` — port server (default `8080`)
- `DATA_FILE` — lokasi file data (default `./data.json`; dibuat otomatis berisi data contoh bila belum ada)

Untuk produksi cukup jalankan binary-nya (mis. di VPS/Railway/Fly.io) — tidak ada proses build lain.

## 🔐 Login Admin
- Halaman: `/admin/login` — password default **`admin123`**, ganti di **Admin → Pengaturan & Data**.
- Sesi memakai cookie HttpOnly bertanda tangan hash.

## 🎮 Fitur
- **Publik:** Beranda (statistik, turnamen aktif, laga LIVE & jadwal berikutnya), daftar turnamen,
  detail turnamen dengan tab Ringkasan / Bracket·Klasemen / Peserta / Jadwal, halaman Jadwal & Hasil,
  **formulir pendaftaran peserta publik** (bila dibuka panitia).
- **Input skor langsung di Jadwal (admin):** bila admin sudah login, setiap kartu pertandingan di halaman Jadwal dan tab Jadwal turnamen langsung dilengkapi formulir skor/status/Room — tersimpan tanpa pindah halaman, lalu kembali ke halaman yang sama.
- **Chat per pertandingan + klaim hasil/WO:** peserta yang bertanding (dan admin) dapat mengobrol di chat tiap laga; tim bisa mengklik **Saya Menang** (dengan skor) atau **Lawan WO**, lawan/admin dapat menyetujui (hasil langsung tercatat; WO = 3–0 dengan penanda WO) atau membantah klaimnya di chat yang sama.
- **Sponsor dua lingkup:** sponsor **website** (global) tampil sebagai strip “Partner Resmi” di beranda dan footer semua halaman; sponsor **turnamen** hanya tampil di kartu & detail turnamen terkait. Setiap sponsor punya **tier** — Platinum > Gold > Silver > Bronze — yang menentukan urutan dan ukuran tampilannya. Dikelola dari menu admin **🤝 Sponsor** (tambah/edit tier/nama/URL/hapus per sponsor).
- **Login tim (per peserta):** tim masuk **cukup dengan ID Tim saja** (`/team/login`, satu kolom — tanpa username dan tanpa password). ID Tim adalah ID unik sistem tiap peserta (mis. `p_18f464a1b2c3`), terlihat panitia di halaman kelola untuk dibagikan ke timnya masing-masing; siapa pun yang memegang ID tersebut dianggap tim itu, jadi ID wajib dijaga kerahasiaannya. Setelah masuk, tim membuka halaman **Tim Saya**: profil, posisi klasemen, semua pertandingan timnya, edit profil, dan upload logo. Login hanya aktif untuk peserta yang sudah disetujui; sesi admin dan sesi tim terpisah.
- **Logo tim:** admin bisa upload/ganti/hapus logo peserta kapan saja; tim yang sudah login bisa mengedit profilnya dan upload logo **maksimal 2x** (selanjutnya minta admin). Logo tersimpan di folder `logos/` dan tampil sebagai avatar tim di semua daftar, klasemen, dan bracket. Admin dapat upload/ganti kapan saja; tim publik maksimal 2x upload. Chat klaim hasil/WO per pertandingan hanya terlihat bagi kedua tim yang bertanding dan admin.
- **Dropdown per matchday:** laga dikelompokkan per Matchday/babak dalam dropdown — matchday yang semua skornya terisi otomatis **tertutup**, matchday belum selesai pertama **terbuka otomatis** (berlabel Berlangsung), sisanya tertutup; berlaku di tab Jadwal publik dan halaman kelola admin. Pagination lama digantikan pengelompokan ini.
- **Format:** Knockout (BYE otomatis, pemenang maju sendiri, dukungan adu penalti),
  Liga Single Round Robin, dan **Liga Double Round Robin** (kandang–tandang, mis. sampel 12 tim = 22 matchday / 132 laga).
  Klasemen dihitung otomatis di server; juara liga = puncak klasemen saat semua laga selesai.
- **Admin:** CRUD turnamen & peserta, generate bracket/jadwal, input skor + status LIVE + Room ID,
  pengaturan komunitas & password, export/import JSON, reset data contoh.
- **Antre persetujuan:** pendaftar publik berstatus *pending* — tidak tampil di daftar peserta/klasemen
  sampai panitia menekan **Setujui** (atau **Tolak**) di kartu antrean halaman kelola turnamen.
- **Import peserta CSV:** unggah file CSV (`ign,teamName,region,whatsapp`, judul opsional) di halaman kelola;
  peserta hasil import langsung disetujui dan dibatasi kuota.
- **Pencarian & pagination kelola:** cari peserta (IGN/tim/wilayah) dan laga (tim/babak);
  daftar laga tampil 20 per halaman dengan navigasi Sebelumnya/Berikutnya.
- **Tampilan:** gaya modern gelap (panel kaca, aksen emerald) mengikuti situs wakaefl.my.id —
  warna solid + pola titik, tanpa gambar; bottom-nav melayang di mobile; klasemen pas satu layar di HP
  (kolom Kalah selalu tampil); responsif penuh.

## 🗂️ Struktur
```
Cargo.toml                  dependencies: axum, tokio, serde, maud, sha2
assets/main.css             seluruh tampilan (dimuat server apa adanya)
src/
  main.rs                   server Axum: routing, auth cookie, CRUD, generate, export/import
  model.rs                  struct data + seed contoh + logika (round robin, klasemen, bracket)
  views.rs                  template HTML (maud): publik + admin + dialog konfirmasi native
data.json                   data tersimpan (dibuat otomatis saat pertama jalan)
```

## 💾 Data & deploy
Data hidup di satu file `data.json` di samping binary — backup cukup dengan mengunduh file itu
(atau lewat menu Export di panel admin). Karena data ada di server, skor yang diinput panitia
**langsung terlihat semua pengunjung** (tidak bergantung browser panitia seperti versi localStorage lama).
