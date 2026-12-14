CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
INSERT OR IGNORE INTO settings (key, value) VALUES
  ('siteName', 'Berkasku'),
  ('payNote', 'Scan kode QRIS, bayar sesuai nominal yang tertera (termasuk 3 digit terakhir), lalu unggah bukti pembayaran.'),
  ('contact', ''),
  ('qris', '0'),
  ('qrisV', '0');

CREATE TABLE IF NOT EXISTS admin (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  email TEXT NOT NULL, salt TEXT NOT NULL, hash TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS files (
  id TEXT PRIMARY KEY, title TEXT NOT NULL, name TEXT NOT NULL, category TEXT NOT NULL,
  size INTEGER NOT NULL, chunks INTEGER NOT NULL, price INTEGER NOT NULL DEFAULT 0,
  downloads INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL,
  description TEXT NOT NULL DEFAULT '', visible INTEGER NOT NULL DEFAULT 1, icon INTEGER
);

CREATE TABLE IF NOT EXISTS orders (
  id TEXT PRIMARY KEY, file_id TEXT NOT NULL, file_title TEXT NOT NULL,
  price INTEGER NOT NULL, code INTEGER NOT NULL, total INTEGER NOT NULL,
  buyer TEXT NOT NULL, contact TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending',
  created_at INTEGER NOT NULL, paid_at INTEGER NOT NULL DEFAULT 0,
  proof INTEGER NOT NULL DEFAULT 0, downloads INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders (status, total);
CREATE INDEX IF NOT EXISTS idx_orders_created ON orders (created_at);
