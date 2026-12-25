# 🌍 Deploy ke Internet — WAKA eFL (Rust)

Binary Rust adalah satu file executable; data hidup di `data.json` + folder `logos/`.
Kunci deploy yang sehat: **simpan kedua hal itu di volume/disk persisten**, bukan filesystem sementara.

## Opsi A — Railway / Render / Fly.io (paling mudah, tanpa urus server)

1. Push folder `efootball-rust/` (isinya `Dockerfile`) ke GitHub.
2. Buat project baru dari repo tersebut di Railway (atau Render/Fly):
   - Railway: *New Project → Deploy from GitHub repo* → framework dideteksi sebagai Docker.
   - Render: *New Web Service* → pilih repo → Runtime: Docker.
3. **Tambahkan Volume** dan pasang di `/data` (Railway: Volumes → Mount Path `/data`;
   Render: Disk dengan Mount Path `/data`).
4. Environment variables (di platform sudah disetel oleh Dockerfile, sesuaikan bila perlu):
   - `PORT` — otomatis dari platform (Dockerfile default 8080 bila lokal).
   - `DATA_FILE=/data/data.json`
   - `LOGO_DIR=/data/logos`
5. Deploy selesai → platform memberi domain `*.up.railway.app` / `*.onrender.com` dst (HTTPS otomatis).
6. Domain sendiri (opsional): di menu Settings platform tambahkan domainmu, lalu buat DNS record
   di penyedia domain-mu sesuai petunjuk platform (biasanya CNAME ke alamat platform).

## Opsi B — VPS sendiri (mis. Hetzner/Contabo ±Rp50–80 rb/bln) + Caddy

1. Di VPS (Debian/Ubuntu), buat user khusus dan salin binary + folder:
   ```bash
   mkdir -p ~/wakaefl/logos
   cp target/release/efootball-tournament ~/wakaefl/
   cp -r assets ~/wakaefl/   # tidak wajib: CSS sudah tertanam di binary; folder ini hanya cadangan
   ```
2. Buat service systemd `wakaefl.service`:
   ```ini
   [Unit]
   Description=WAKA eFL Tournament (Rust)
   After=network.target
   [Service]
   WorkingDirectory=/home/USER/wakaefl
   Environment=PORT=8091
   Environment=DATA_FILE=/home/USER/wakaefl/data.json
   Environment=LOGO_DIR=/home/USER/wakaefl/logos
   ExecStart=/home/USER/wakaefl/efootball-tournament
   Restart=always
   [Install]
   WantedBy=multi-user.target
   ```
   Lalu: `sudo systemctl daemon-reload && sudo systemctl enable --now wakaefl`
3. Pasang **Caddy** sebagai reverse-proxy (HTTPS otomatis dari Let's Encrypt):
   ```
   namadomainmu.com {
       reverse_proxy 127.0.0.1:8091
   }
   ```
   Sebelumnya arahkan DNS: record **A** `namadomainmu.com` → IP VPS, tunggu propagasi.
4. Cek: `curl https://namadomainmu.com` harus membalas halaman WAKA eFL.

## Opsi C — Uji cepat via tunnel (sementara, bukan produksi)

Dari mesin yang menjalankan server (`cargo run --release`), buka tunnel gratis:
`cloudflared tunnel --url http://localhost:8080` (Cloudflare Tunnel) atau ngrok.
Alamatnya berubah tiap sesi dan bergantung laptop tetap menyala — hanya untuk demo/uji.

## ⚠️ Checklist sebelum go-public
- [ ] **Ganti password admin** dari default `admin123` (Panel → Pengaturan & Data) — login pertama wajib.
- [ ] **Volume persisten terpasang** di `/data` — tanpa itu, `data.json` & logo hilang setiap redeploy/restart platform.
- [ ] **Backup rutin**: unduh `data.json` (atau menu Export di panel admin) sebelum/deploy besar.
- [ ] Domain + HTTPS aktif (dari platform/Caddy) sebelum membagikan link ke peserta.
- [ ] Uji dari HP dengan koneksi seluler (bukan Wi-Fi rumah yang sama) untuk memastikan benar-benar publik.
