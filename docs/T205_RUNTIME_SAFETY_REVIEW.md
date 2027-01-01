# SpareTrack — T-205 Runtime Readiness & Safety Review (Evidence-Based)

- **Tanggal review:** 2027-01-02 (diperbarui setelah remediasi TC-14 Opsi B)
- **File yang direview:** `supabase/tests/rls_test.sql` (remediasi TC-14 Opsi B — `SELECT` & `INSERT` pada `storage.objects`, tanpa `DELETE` langsung)
- **Target environment:** Supabase **Development** — project `sparetrack`, project ref **`zyfaedunwiwrlszwezdg`**, PostgreSQL **17.12** (`D-012`)
- **Sifat review:** 100% READ-ONLY terhadap Supabase dev. Tidak ada DML, DDL, perubahan migrasi, perubahan Auth/Storage, commit, maupun push.

---

## 1. Kesimpulan Kesiapan Eksekusi

**Kesimpulan: `READY WITH CONDITIONS`**

**Status blocker TC-14 (SELESAI — Opsi B):**
- Inspeksi PostgreSQL 17.12 menemukan trigger bawaan Supabase `protect_objects_delete` (`storage.protect_delete()`) yang menolak `DELETE` SQL langsung pada `storage.objects` (`ERRCODE 42501`).
- Sesuai keputusan pemilik proyek (**Opsi B**), seluruh operasi `DELETE` langsung pada `storage.objects` telah dihapus dari `TC-14` di `supabase/tests/rls_test.sql` tanpa menggunakan bypass internal dan tanpa mengubah trigger/policy Supabase.
- `TC-14` tetap menguji isolasi RLS `SELECT` dan `INSERT` lintas-bengkel di PostgreSQL, sementara seluruh skenario `DELETE` Storage dipindahkan ke pengujian Storage HTTP API pada Fase 5 (`T-505` / `T-507`).

Seluruh aspek keamanan lainnya (`BEGIN ... ROLLBACK`, data sintetis, kompatibilitas `auth.users`, `storage.objects` `INSERT`/`SELECT`, role privileges, dan single-transaction `execute_sql`) telah **terverifikasi aman dan kompatibel**.

---

## 2. Bukti Inspeksi Read-Only PostgreSQL 17.12 (`zyfaedunwiwrlszwezdg`)

### 2.1 Kompatibilitas Kolom `NOT NULL`, Constraint, & Trigger

| Tabel | Kolom `NOT NULL` | Constraint | Trigger Aktif | Kompatibilitas dengan `rls_test.sql` |
|---|---|---|---|---|
| `auth.users` | `id` (no default — diisi test), `is_sso_user` (`false`), `is_anonymous` (`false`) | `users_pkey (id)`, `users_phone_key (phone)`, `users_email_change_confirm_status_check` | `on_auth_user_created` (`D-018`) | **COMPATIBLE** — seluruh kolom wajib terpenuhi. |
| `storage.objects` | `id` (`gen_random_uuid()`), `is_delete_marker` (`false`), `is_versioned` (`false`) | `objects_pkey (id)`, `objects_bucketId_fkey (bucket_id -> storage.buckets)` | `update_objects_updated_at`, `protect_objects_delete` (`storage.protect_delete()`) | **COMPATIBLE (Opsi B)** — `rls_test.sql` hanya menjalankan `INSERT` & `SELECT` pada `storage.objects`; `DELETE` dipindahkan ke Storage HTTP API (Fase 5 `T-505`/`T-507`). |

### 2.2 Hak Akses Role (`pg_has_role` & `has_table_privilege`)
- `postgres_can_set_authenticated = true`, `postgres_can_set_anon = true` (`SET LOCAL ROLE` dapat dijalankan oleh role `postgres`).
- `postgres_insert_auth_users = true`, `postgres_update_auth_users = true`.
- `authenticated_insert/select/delete_storage_objects = true`.
- `anon_select_workshops/categories/transactions = false`.

---

## 3. Bukti Perilaku `execute_sql` (Atomicity & Transaksi)

Diperiksa menggunakan skema `execute_sql.json` (tidak mendokumentasikan kontrak transaksi secara eksplisit) **dan** dibuktikan dengan satu probe **100% read-only** (`BEGIN; SELECT set_config('app_test.probe', 'in_tx_value', true); ... SET LOCAL ROLE authenticated; SELECT pg_backend_pid(), current_setting('app_test.probe', true), current_user; RESET ROLE; ROLLBACK;`):

- **Terbukti secara empiris pada `zyfaedunwiwrlszwezdg`:**
  1. Seluruh statement dalam satu panggilan `execute_sql` dikirim dalam **1 request & 1 koneksi backend** (`pid_after_role = 122774`).
  2. `set_config(..., true)` (transaction-local) bertahan melintasi statement top-level dan melintasi `SET LOCAL ROLE authenticated` (`probe_after_role = "in_tx_value"`, `role_during = "authenticated"`), membuktikan `BEGIN;` dan `ROLLBACK;` berjalan dalam **transaksi yang sama**.
  3. `execute_sql` hanya mengembalikan result set `SELECT` terakhir (bukan pesan `RAISE NOTICE`), sehingga keberhasilan runtime dibuktikan oleh tidak adanya `RAISE EXCEPTION` + hasil query verifikasi.
- **Belum dapat diverifikasi langsung (`NOT VERIFIED`):**
  - Perilaku aktual saat terjadi **request timeout atau putus koneksi di tengah eksekusi sebelum `ROLLBACK`** (bergantung pada standar PostgreSQL yang otomatis membatalkan transaksi belum commit saat koneksi backend putus; dimitigasi oleh prosedur Postflight §4.2).
  - Perilaku saat **SQL exception** di tengah transaksi (secara standar PostgreSQL menandai transaksi *aborted* sampai `ROLLBACK`, namun belum diuji dengan DML pada project dev).

---

## 4. Prosedur Preflight & Postflight Berbasis Collision (Diperbaiki)

Persyaratan lama (*seluruh tabel harus 0 baris*) **diganti** dengan pemeriksaan collision spesifik terhadap data sintetis `T-205` agar tetap aman digunakan meski database dev kelak sudah berisi data pengujian lain:

### 4.1 Preflight Collision Check (Read-Only)
Data sintetis target:
- UUID: `'11111111-1111-4111-8111-111111111111'`, `'22222222-2222-4222-8222-222222222222'`, `'33333333-3333-4333-8333-333333333333'`
- Email: `'rls-user-a@example.invalid'`, `'rls-user-b@example.invalid'`, `'rls-user-c@example.invalid'`
- Storage paths: `bucket_id = 'receipts'` dengan akhiran `'%/nota_b.jpg'`, `'%/1700000000.jpg'`, `'%/hack.jpg'`

**Hasil aktual pada `zyfaedunwiwrlszwezdg` (2027-01-01):**
- `collision_auth_users = 0`
- `collision_workshops = 0`
- `collision_categories = 0`
- `collision_transactions = 0`
- `collision_storage_objects = 0`
→ **Tidak ada benturan data.**

### 4.2 Postflight Verification & Penanganan Timeout / Disconnect
1. Setelah eksekusi `rls_test.sql` selesai (baik sukses maupun gagal), jalankan ulang **kueri collision read-only §4.1** dan pastikan seluruh 5 hitungan tetap **`0`**.
2. **Jika terjadi timeout atau koneksi terputus di tengah eksekusi:**
   - **JANGAN** langsung mengulangi test.
   - Jalankan kueri collision read-only §4.1 terhadap UUID, email, workshop, kategori, transaksi, dan storage path sintetis.
   - Jika ada hitungan `> 0` atau status transaksi tidak dapat dipastikan, **HENTIKAN** dan laporkan ke pemilik sebelum mengambil tindakan pembersihan apa pun.

---

## 5. Daftar Operasi SQL, Risiko Tersisa, & Rekomendasi

- **Operasi DDL / `TRUNCATE` / `COMMIT`:** `0` ditemukan pada `rls_test.sql`.
- **Efek non-rollback:** Tidak ada sequence pada tabel aplikasi (semuanya UUID); hanya WAL sementara & dead tuples ringan.
- **Risiko tersisa & pekerjaan lanjutan (Fase 5 — `T-505` / `T-507`, BELUM dijalankan):**
  1. **Pengujian `DELETE` Storage via Storage HTTP API (Opsi B — dipindahkan dari `TC-14` SQL):**
     - User yang memiliki izin `DELETE` dapat menghapus receipt miliknya sendiri.
     - User yang tidak memiliki izin `DELETE` harus ditolak.
     - User tidak boleh menghapus receipt milik workshop lain.
     - Objek benar-benar tidak dapat diakses setelah penghapusan berhasil.
     - Respons HTTP dan error handling diverifikasi.
     - Menggunakan data dan objek sintetis khusus testing (tidak menggunakan receipt atau file pengguna nyata).
  2. **Timeout/disconnect sebelum `ROLLBACK` (`NOT VERIFIED`):** Dimitigasi prosedur Postflight §4.2.
  3. **Cakupan uji HTTP lainnya:** Lapisan HTTP Supabase Auth (OTP 8 digit, 3600 dtk, rate limit — Fase 3 `T-308`) dan validasi MIME/5 MB/signed URL 60 dtk Storage API (Fase 5 `T-505`/`T-507`) tetap diuji terpisah.
