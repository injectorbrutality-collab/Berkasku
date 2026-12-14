# Berkasku untuk Cloudflare Workers (tanpa R2)

Toko file digital: pembeli tanpa login, bayar lewat QRIS, admin konfirmasi manual.
Database di **D1**, isi file/bukti bayar/QRIS/sesi di **KV**, situs di **Workers Static Assets**.

## Deploy (sekali di awal)
Butuh akun Cloudflare dan Node.js 18+.

    npm install
    npx wrangler login

    # 1. buat database, salin database_id ke wrangler.toml
    npx wrangler d1 create berkasku

    # 2. buat KV, salin id ke wrangler.toml
    npx wrangler kv namespace create KV

    # 3. buat tabel
    npx wrangler d1 execute berkasku --remote --file=schema.sql

    # 4. (disarankan) tentukan password admin sebelum login pertama
    npx wrangler secret put ADMIN_PASSWORD
    #    email admin lain (opsional): npx wrangler secret put ADMIN_EMAIL

    # 5. deploy
    npx wrangler deploy

Buka alamat `https://berkasku.<akun-anda>.workers.dev` dan `/admin`.

Akun admin dibuat otomatis saat permintaan pertama ke API.
Bawaan: `injectorbrutality@gmail.com` / `admin123` bila ADMIN_PASSWORD tidak diisi.
**Ganti password segera** di Admin > Settings. Mengubah ADMIN_PASSWORD setelah akun terbentuk tidak berpengaruh.

## Coba di komputer
    npx wrangler d1 execute berkasku --local --file=schema.sql
    npx wrangler dev

## Alur
1. Admin > Settings: unggah gambar QRIS, isi petunjuk bayar dan kontak.
2. Admin > Files: unggah file dan harga (0 = gratis).
3. Pembeli: pilih file > isi nama dan kontak > bayar QRIS tepat sesuai harga file (tanpa fee/biaya tambahan) > unggah bukti.
4. Admin > Orders: cek bukti dan mutasi rekening/e-wallet, lalu Confirm paid. Unduhan terbuka (maks 5x per order).

QRIS statis tidak terverifikasi otomatis. Cocokkan nominal sebelum konfirmasi.

## Batasan penting (karena tanpa R2)
- **Ukuran file maksimal 100 MB** (`MAX_MB` di wrangler.toml; batas body request Cloudflare di paket Free/Pro sekitar 100 MB, cek dokumentasi terbaru). File dipotong per 20 MiB karena KV membatasi 25 MiB per nilai.
- **Kuota KV paket gratis kecil** (jumlah tulis per hari dan total penyimpanan, cek halaman harga terbaru). Satu potongan 20 MiB = satu tulis. Untuk banyak file besar, pertimbangkan paket berbayar.
- **KV bersifat eventually consistent:** setelah unggah, file bisa butuh sampai sekitar 1 menit sebelum terbaca di semua lokasi.
- Pembatas percobaan login dan pesanan memakai KV sehingga bersifat perkiraan, bukan hitungan atomik.
- Tidak ada pemindaian malware dan tidak ada notifikasi pembayaran otomatis.

## Struktur
`worker.js` (API) · `schema.sql` (tabel D1) · `wrangler.toml` (binding DB, KV, ASSETS) · `public/` (situs, admin, `_headers`)


## Revisi fitur
- Tampilan admin dan toko dirapikan untuk layar ponsel.
- Admin dapat mengunggah ikon file PNG/JPG/WEBP (maks. 2 MiB).
- Setiap file memiliki tautan berbagi `/file/ID`.
- Bukti pembayaran yang masuk dapat mengirim notifikasi ke Telegram dengan tombol Setujui/Tolak.

### Migrasi database untuk instalasi yang sudah berjalan
Jalankan `migration-0002.sql` sekali melalui D1 > Console. Jangan jalankan ulang karena perintah `ALTER TABLE` menambah kolom.

### Telegram bot
1. Buat bot melalui `@BotFather`, simpan token.
2. Dapatkan chat ID admin (mulai chat bot, lalu gunakan layanan/API Telegram untuk mengetahui chat ID).
3. Set secrets pada Worker: `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`, `TELEGRAM_WEBHOOK_SECRET`.
4. Daftarkan webhook ke URL `https://berkasku.xyzh.workers.dev/api/telegram/webhook` dengan secret token yang sama. Gunakan metode `setWebhook` Telegram dan isi `secret_token`.
5. Tombol Telegram hanya mengubah status pesanan. Tetap periksa bukti transfer terlebih dahulu sebelum menekan Setujui.

Push notification layar HP belum diaktifkan dalam build ini. Itu memerlukan service worker, kunci VAPID, penyimpanan subscription, dan endpoint push; jangan menjanjikan notifikasi layar kunci sampai komponen tersebut dikonfigurasi dan diuji. Website dapat ditambahkan ke layar utama sebagai PWA pada tahap berikutnya.
\n\n## Revisi desain dan pembayaran\n- UI marketplace diperbarui dengan gradasi biru-ungu-pink dan tampilan mobile yang lebih bersih.\n- Pembayaran baru tidak menambahkan kode unik, fee, atau biaya layanan: total = harga file.\n- Upload ikon file dilengkapi preview, validasi ukuran 2 MiB, dan pesan status upload.\n