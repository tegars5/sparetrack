# SpareTrack — Database Security & RLS Tests (`T-205`)

Direktori ini berisi skrip pengujian keamanan PostgreSQL untuk SpareTrack sesuai `PRD.md` v1.2 §7–§8, `docs/DATABASE.md`, `docs/TESTING.md`, dan keputusan `D-018` (`AP-08` Pilihan A).

## Daftar File

- [`rls_test.sql`](./rls_test.sql): Skrip pengujian otomatis 14 skenario (`TC-01` s.d. `TC-14`) yang berjalan di dalam satu transaksi terisolasi `BEGIN; ... ROLLBACK;`.

## Cakupan Pengujian (`TC-01` – `TC-14`)

| ID | Area yang Diuji |
|---|---|
| `TC-01` | Signup sebelum email terverifikasi (`email_confirmed_at IS NULL`) → 0 workshop & 0 kategori (`D-018`). |
| `TC-02` | Verifikasi email (`UPDATE email_confirmed_at`) → tepat 1 workshop & 9 kategori bawaan sesuai nama di PRD. |
| `TC-03` | Idempotensi trigger `D-018` saat `email_confirmed_at` di-update ulang → tidak menduplikasi workshop/kategori. |
| `TC-04` | Insert user pre-confirmed (`email_confirmed_at IS NOT NULL`) → 1 workshop & 9 kategori bawaan (User B). |
| `TC-05` | Akun belum terverifikasi (User C) → `my_workshop_id() IS NULL`, 0 baris terbaca, ditolak `INSERT` ke `workshops`/`categories`. |
| `TC-06` | Role `anon` → ditolak `SELECT` pada `workshops`, `categories`, `transactions`, dan ditolak `EXECUTE` pada RPC laporan. |
| `TC-07` | Isolasi 2 bengkel (`User A` vs `User B`) → `SELECT` hanya melihat data sendiri, `UPDATE` ke data bengkel lain berdampak 0 baris. |
| `TC-08` | Composite FK pada `transactions` → menolak `category_id` milik bengkel lain dan menolak salah tipe kategori. |
| `TC-09` | Grant per kolom → menolak spoofing `workshop_id` saat `INSERT` dan menolak hard `DELETE` di `transactions`/`categories`. |
| `TC-10` | Unique index kategori → menolak nama kategori duplikat (case-insensitive + `btrim`). |
| `TC-11` | Soft delete (`deleted_at = now()`) dan undo (`deleted_at = NULL`) oleh pemilik bengkel. |
| `TC-12` | RPC laporan (`get_summary`, `get_category_totals`, `get_monthly_totals`) tunduk pada RLS, mengecualikan baris soft-delete, dan mengembalikan `0` untuk bulan kosong. |
| `TC-13` | `CHECK` constraint `receipt_path` mewajibkan prefix `{workshop_id}/{transaction_id}/`. |
| `TC-14` | Policy RLS `storage.objects` untuk bucket `receipts` mengizinkan folder bengkel sendiri dan menolak folder bengkel lain. |

## Keamanan Eksekusi

- **Hanya jalankan pada environment development/test** (misalnya project dev `zyfaedunwiwrlszwezdg`) dan **hanya setelah persetujuan eksplisit pemilik**.
- Jangan pernah menjalankan skrip ini pada environment production.
- Seluruh skrip dibungkus `BEGIN; ... ROLLBACK;` dan menggunakan data sintetis (`@example.invalid`), sehingga tidak meninggalkan data uji apa pun di database.

## Batasan Pengujian SQL & Kebutuhan Uji Integrasi Terpisah

Keberhasilan penyusunan skrip — maupun keberhasilan eksekusinya di PostgreSQL — **belum membuktikan** seluruh lapisan sistem berikut:

1. **Lapisan HTTP Supabase Auth (GoTrue):** `rls_test.sql` menyimulasikan `auth.users` via SQL langsung. Pengujian ini **tidak** menguji endpoint `signUp()`, `verifyOTP()`, penolakan login sebelum verifikasi email, pengiriman email OTP 8 digit (`{{ .Token }}`), masa berlaku 3600 detik, maupun rate limit Auth. Semua ini wajib dibuktikan pada uji integrasi/manual **Fase 3 (`T-304`, `T-306`, `T-308`)**.
2. **Lapisan HTTP Supabase Storage API:** `TC-14` menguji policy RLS `storage.objects` di level PostgreSQL, **bukan** validasi MIME/batas ukuran 5 MB di Storage API maupun masa berlaku signed URL maksimal 60 detik. Ini wajib dibuktikan pada uji integrasi **Fase 5 (`T-505`, `T-507`)**.
3. **Alur klien Flutter:** Pembersihan state antar-akun saat logout, tombol nonaktif saat menyimpan, serta penanganan koneksi terputus tetap wajib dibuktikan oleh widget & integration tests aplikasi.
