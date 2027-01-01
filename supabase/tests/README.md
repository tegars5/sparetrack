# SpareTrack — Database Security & RLS Tests (`T-205`)

Direktori ini berisi skrip pengujian keamanan PostgreSQL untuk SpareTrack berdasarkan:
- `supabase/migrations/20270101013000_initial_schema.sql` (`20261231191635`)
- `supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql` (`20261231191804`)
- Keputusan `D-018` (`AP-08` Pilihan A / Opsi 2) di `docs/DECISIONS.md`

## Daftar File

- [`rls_test.sql`](./rls_test.sql): Skrip pengujian 14 skenario (`TC-01`–`TC-14`) dalam satu transaksi terisolasi `BEGIN; ... ROLLBACK;`. Menggunakan 5 blok `DO $$` terpisah dengan `SET LOCAL ROLE` / `RESET ROLE` serta `set_config(...)` di level top-level SQL dan meneruskan UUID antarblok melalui transaction-local GUC (`app_test.*`).

## Cakupan Pengujian (`TC-01` – `TC-14`)

| ID | Area yang Diuji |
|---|---|
| `TC-01` | Signup sebelum email terverifikasi (`email_confirmed_at IS NULL`) → 0 workshop & 0 kategori (`D-018`). |
| `TC-02` | Verifikasi email (`UPDATE email_confirmed_at`) → tepat 1 workshop & 9 kategori bawaan sesuai nama persis di PRD. |
| `TC-03` | Idempotensi trigger `D-018` saat `email_confirmed_at` di-update ulang → tidak menduplikasi workshop/kategori. |
| `TC-04` | Insert user pre-confirmed (`email_confirmed_at IS NOT NULL`) → 1 workshop & 9 kategori bawaan persis PRD (User B). |
| `TC-05` | Akun belum terverifikasi (User C) → `my_workshop_id() IS NULL`, 0 baris terbaca pada 3 tabel, ditolak `INSERT` ke `workshops` (`42501`), `categories` (`23502`/`42501`), dan `transactions` (`23502`/`42501`). |
| `TC-06` | Role `anon` → ditolak (`42501`) pada `SELECT` 3 tabel, `EXECUTE` 3 RPC laporan (`get_summary`, `get_category_totals`, `get_monthly_totals`), dan `private.my_workshop_id()`. |
| `TC-07` | Isolasi 2 bengkel (`User A` vs `User B`) → `SELECT` hanya melihat data sendiri, `UPDATE` ke data bengkel lain berdampak 0 baris. |
| `TC-08` | Composite FK pada `transactions` → menolak (`23503`) `category_id` milik bengkel lain dan salah tipe kategori. |
| `TC-09` | Grant per kolom → menolak (`42501`) spoofing `workshop_id` saat `INSERT` di `categories` & `transactions`, serta menolak hard `DELETE` pada seluruh 3 tabel (`workshops`, `categories`, `transactions`). |
| `TC-10` | Unique index kategori → menolak (`23505`) nama kategori duplikat (case-insensitive + `btrim`). |
| `TC-11` | Soft delete (`deleted_at = now()`) dan undo (`deleted_at = NULL`) oleh pemilik dengan verifikasi `row_count` dan nilai kolom. |
| `TC-12` | Seluruh 3 RPC laporan (`get_summary`, `get_category_totals`, `get_monthly_totals`) tunduk RLS, mengecualikan soft-delete, memverifikasi kolom hasil, dan mengembalikan `0` untuk setiap bulan kosong pada rentang 3 bulan (`2026-10`–`2026-12`). |
| `TC-13` | `CHECK` constraint `receipt_path` mewajibkan prefix `{workshop_id}/{transaction_id}/` (`23514`). |
| `TC-14` | Policy RLS `storage.objects` (`SELECT`, `INSERT`) pada bucket `receipts` mengisolasi folder bengkel A vs bengkel B (**level PostgreSQL saja**; `DELETE` dipindahkan ke uji Storage HTTP API Fase 5 sesuai Opsi B). |

## Keamanan Eksekusi

- **Hanya jalankan pada environment development/test** (`zyfaedunwiwrlszwezdg`) dan **hanya setelah persetujuan eksplisit pemilik**.
- Jangan pernah menjalankan skrip ini pada environment production.
- Seluruh skrip dibungkus `BEGIN; ... ROLLBACK;` memakai data sintetis (`@example.invalid`), sehingga nol data uji tersimpan.
- Tidak ada catch-all exception handler: error tak terduga selalu menggagalkan seluruh skrip dan otomatis memicu rollback.

## Batasan Pengujian SQL & Kebutuhan Uji Integrasi Terpisah

Status saat ini: **PASS pada runtime PostgreSQL 17.12 (`zyfaedunwiwrlszwezdg`, `2027-01-02`)** — seluruh 14 skenario (`TC-01`–`TC-14`, Opsi B) lulus tanpa error dalam transaksi atomik `BEGIN; ... ROLLBACK;` dengan preflight dan postflight terverifikasi 0 baris data sintetis. Meskipun telah lulus di level SQL PostgreSQL, skrip ini **tidak membuktikan** lapisan berikut:

1. **Supabase Auth HTTP API (GoTrue):** `rls_test.sql` menyimulasikan `auth.users` via SQL langsung, bukan endpoint `signUp()`, `verifyOTP()`, penolakan login unverified, pengiriman email OTP 8 digit (`{{ .Token }}`), masa berlaku 3600 detik, maupun rate limit Auth. Wajib dibuktikan pada **Fase 3 (`T-304`, `T-306`, `T-308`)**.
2. **Supabase Storage HTTP API (Fase 5 — `T-505` / `T-507`, BELUM dijalankan):** `TC-14` hanya menguji policy RLS `SELECT` dan `INSERT` `storage.objects` di level SQL PostgreSQL (sesuai keputusan Opsi B, `DELETE` langsung pada `storage.objects` tidak digunakan agar proteksi bawaan Supabase `protect_objects_delete` tetap utuh). Pengujian Storage HTTP API pada Fase 5 wajib memverifikasi:
   - Validasi MIME (`image/jpeg`, `image/png`, `image/webp`), batas ukuran 5 MB, dan masa berlaku signed URL maksimal 60 detik.
   - **Penghapusan receipt (`DELETE` via Storage HTTP API):**
     1. User yang memiliki izin `DELETE` dapat menghapus receipt miliknya sendiri.
     2. User yang tidak memiliki izin `DELETE` (termasuk `anon` / unverified) harus ditolak.
     3. User tidak boleh menghapus receipt milik workshop lain.
     4. Setelah penghapusan berhasil, objek benar-benar tidak dapat diakses lagi.
     5. Respons HTTP dan error handling diverifikasi secara eksplisit.
     6. Seluruh pengujian menggunakan data dan objek sintetis khusus testing.
     7. Tidak menggunakan receipt atau file pengguna nyata.
3. **Alur klien Flutter:** Pembersihan state saat logout, pencegahan double submit, dan penanganan koneksi terputus tetap wajib dibuktikan oleh tes aplikasi.
