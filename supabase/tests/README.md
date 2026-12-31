# SpareTrack — Database Security & RLS Tests (`T-205`)

Direktori ini berisi skrip pengujian keamanan PostgreSQL untuk SpareTrack sesuai `PRD.md` v1.2 §7–§8, `docs/DATABASE.md`, `docs/TESTING.md`, dan keputusan `D-018` (`AP-08` Pilihan A).

## Daftar File

- [`rls_test.sql`](./rls_test.sql): Skrip pengujian otomatis 14 skenario (`TC-01` s.d. `TC-14`) yang berjalan dalam satu transaksi terisolasi `BEGIN; ... ROLLBACK;` dengan perpindahan role (`SET LOCAL ROLE` / `RESET ROLE`) pada level top-level SQL di antara blok `DO $$` terpisah.

## Cakupan Pengujian (`TC-01` – `TC-14`)

| ID | Area yang Diuji |
|---|---|
| `TC-01` | Signup sebelum email terverifikasi (`email_confirmed_at IS NULL`) → 0 workshop & 0 kategori (`D-018`). |
| `TC-02` | Verifikasi email (`UPDATE email_confirmed_at`) → tepat 1 workshop & 9 kategori bawaan sesuai nama persis di PRD. |
| `TC-03` | Idempotensi trigger `D-018` saat `email_confirmed_at` di-update ulang → tidak menduplikasi workshop/kategori. |
| `TC-04` | Insert user pre-confirmed (`email_confirmed_at IS NOT NULL`) → 1 workshop & 9 kategori bawaan (User B). |
| `TC-05` | Akun belum terverifikasi (User C) → `my_workshop_id() IS NULL`, 0 baris terbaca, ditolak `INSERT` ke `workshops` (`42501`) dan `categories` (`23502`/`42501`, tanpa `WHEN OTHERS`). |
| `TC-06` | Role `anon` → ditolak (`42501`) pada `SELECT` seluruh 3 tabel, `EXECUTE` seluruh 3 RPC laporan (`get_summary`, `get_category_totals`, `get_monthly_totals`), dan `private.my_workshop_id()`. |
| `TC-07` | Isolasi 2 bengkel (`User A` vs `User B`) → `SELECT` hanya melihat data sendiri, `UPDATE` ke data bengkel lain berdampak 0 baris. |
| `TC-08` | Composite FK pada `transactions` → menolak (`23503`) `category_id` milik bengkel lain dan salah tipe kategori. |
| `TC-09` | Grant per kolom → menolak (`42501`) spoofing `workshop_id` saat `INSERT` dan menolak hard `DELETE` di `transactions`/`categories`. |
| `TC-10` | Unique index kategori → menolak (`23505`) nama kategori duplikat (case-insensitive + `btrim`). |
| `TC-11` | Soft delete (`deleted_at = now()`) dan undo (`deleted_at = NULL`) oleh pemilik bengkel dengan verifikasi `row_count` dan nilai kolom. |
| `TC-12` | Seluruh 3 RPC laporan (`get_summary`, `get_category_totals`, `get_monthly_totals`) tunduk RLS, mengecualikan soft-delete, memverifikasi kolom hasil, dan mengembalikan `0` untuk bulan kosong (rentang 3 bulan). |
| `TC-13` | `CHECK` constraint `receipt_path` mewajibkan prefix `{workshop_id}/{transaction_id}/` (`23514`). |
| `TC-14` | Policy RLS `storage.objects` (`SELECT`, `INSERT`, `DELETE`) pada bucket `receipts` mengisolasi folder bengkel A vs bengkel B (**level PostgreSQL saja**). |

## Keamanan Eksekusi

- **Hanya jalankan pada environment development/test** (project dev `zyfaedunwiwrlszwezdg`) dan **hanya setelah persetujuan eksplisit pemilik**.
- Jangan pernah menjalankan skrip ini pada environment production.
- Seluruh skrip dibungkus `BEGIN; ... ROLLBACK;` dan menggunakan data sintetis (`@example.invalid`), sehingga tidak meninggalkan data uji apa pun di database.
- Tidak ada `EXCEPTION WHEN OTHERS`: error tak terduga selalu menggagalkan seluruh skrip dan otomatis memicu rollback.

## Batasan Pengujian SQL & Kebutuhan Uji Integrasi Terpisah

Keberhasilan review statis maupun eksekusi `rls_test.sql` di PostgreSQL **tidak membuktikan** lapisan sistem berikut:

1. **Supabase Auth HTTP API (GoTrue):** `rls_test.sql` menyimulasikan `auth.users` via SQL langsung. Pengujian ini **tidak** menguji endpoint `signUp()`, `verifyOTP()`, penolakan login sebelum verifikasi email, pengiriman email OTP 8 digit (`{{ .Token }}`), masa berlaku 3600 detik, maupun rate limit Auth. Wajib diuji pada **Fase 3 (`T-304`, `T-306`, `T-308`)**.
2. **Supabase Storage HTTP API:** `TC-14` hanya menguji policy RLS `storage.objects` di level SQL PostgreSQL, **bukan** validasi MIME/batas ukuran 5 MB di Storage API maupun masa berlaku signed URL maksimal 60 detik. Wajib diuji pada **Fase 5 (`T-505`, `T-507`)**.
3. **Alur klien Flutter:** Pembersihan state antar-akun saat logout, tombol nonaktif saat menyimpan, serta penanganan koneksi terputus tetap wajib dibuktikan oleh widget & integration tests aplikasi.
