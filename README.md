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
3. Pembeli: pilih file > isi nama dan kontak > bayar QRIS sesuai nominal unik > unggah bukti.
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
