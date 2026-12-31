# SpareTrack — T-205 SQL Test Suite Technical Review

- **Tanggal review:** 2027-01-01 (waktu lokal `+07:00`)
- **Objek review:** `supabase/tests/rls_test.sql` dan `supabase/tests/README.md`
- **Acuan migrasi aktual:**
  1. `supabase/migrations/20270101013000_initial_schema.sql` (`20261231191635`)
  2. `supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql` (`20261231191804`)
- **Sifat review:** 100% statis (tidak ada SQL yang dijalankan ke Supabase dev). **Skrip ini BELUM pernah dieksekusi ke database.**

---

## 1. Ringkasan 5 Temuan Wajib & Perbaikan yang Dilakukan

| # | Area | Temuan pada versi awal (`21d5c31`) | Tindakan perbaikan | Status |
|---|---|---|---|---|
| 1 | **TC-05** (`WHEN OTHERS`) | Menggunakan `EXCEPTION WHEN OTHERS` saat menguji penolakan `INSERT` ke `public.categories` oleh User C unverified → berisiko *false positive* jika terjadi error tak terduga. | Diganti dengan SQLSTATE spesifik: `EXCEPTION WHEN not_null_violation OR insufficient_privilege` (`23502` / `42501`), sesuai default `workshop_id = private.my_workshop_id()` yang bernilai `NULL` pada kolom `NOT NULL` + RLS `WITH CHECK`. | **PASS static review** (runtime: `NOT VERIFIED`) |
| 2 | **TC-06** (`anon` RPC) | Hanya menguji `public.get_summary`; belum menguji `public.get_category_totals`, `public.get_monthly_totals`, dan `private.my_workshop_id()`. | Ditambahkan pengujian eksplisit `insufficient_privilege` (`42501`) untuk seluruh 3 RPC laporan dan `private.my_workshop_id()`, cocok dengan `REVOKE ALL ... FROM public, anon` pada migrasi #1. | **PASS static review** (runtime: `NOT VERIFIED`) |
| 3 | **TC-12** (3 RPC laporan) | `get_category_totals` hanya memeriksa `count(*) = 1` tanpa memeriksa isi kolom (`category_id`, `category_name`, `type`, `total`); `get_monthly_totals` hanya menguji 2 bulan dan belum memverifikasi baris bulan aktif (`2026-12-01`). | Diverifikasi terhadap implementasi SQL aktual di migrasi #1 (`generate_series` per bulan + `LEFT JOIN`). Diperluas ke rentang 3 bulan (`2026-10-01` s.d. `2026-12-31`), memeriksa isi seluruh 4 kolom `get_category_totals`, serta memverifikasi bulan kosong (`2026-11-01` = `0/0`) dan bulan aktif (`2026-12-01` = `150000/0`). | **PASS static review** (runtime: `NOT VERIFIED`) |
| 4 | **TC-14** (Storage RLS) | Hanya menguji `INSERT` dan `DELETE` objek sendiri; belum menguji `SELECT` lintas-bengkel maupun `DELETE` terhadap objek bengkel B. | Ditambahkan seed objek milik User B di Blok 4, lalu di Blok 5 (User A) diuji penuh `SELECT` (melihat milik sendiri = 1, milik B = 0), `INSERT` ke folder B (`42501`), `DELETE` milik B (`0` baris), dan `DELETE` milik sendiri (`1` baris). Ditegaskan di komentar SQL & README bahwa ini **hanya level RLS PostgreSQL, bukan HTTP Storage API**. | **PASS static review** (runtime: `NOT VERIFIED`) |
| 5 | **Role switching** (`SET LOCAL ROLE` dalam `DO $$`) | Versi awal memanggil `SET LOCAL ROLE` dan `RESET ROLE` berulang kali di dalam satu blok `DO $$` besar → berisiko plan caching PL/pgSQL lintas-role. | Didesain ulang menjadi 5 blok `DO $$` terpisah di dalam satu transaksi `BEGIN; ... ROLLBACK;`, dengan `SET LOCAL ROLE`, `RESET ROLE`, dan `set_config(...)` dijalankan sebagai statement top-level SQL di antara blok. ID uji diteruskan via transaction-local GUC (`app_test.*`). | **PASS static review** (runtime: `NOT VERIFIED`) |

**Temuan tambahan yang ikut diperbaiki:**
- **TC-11 (Soft delete & undo):** Ditambahkan pengecekan `GET DIAGNOSTICS v_rows = ROW_COUNT` dan pembacaan balik kolom `deleted_at` (`IS NOT NULL` lalu `IS NULL`) agar tidak sekadar mengasumsikan `UPDATE` berhasil.

---

## 2. Status Pemeriksaan Per Test Case (`TC-01` – `TC-14`)

| TC | Deskripsi | Status Review Statis | Status Eksekusi Runtime | Catatan / Risiko yang Baru Bisa Dibuktikan Saat Eksekusi |
|---|---|---|---|---|
| `TC-01` | Signup unverified (`email_confirmed_at IS NULL`) → 0 workshop/kategori | **PASS static review** | **NOT VERIFIED** | Kolom wajib `auth.users` pada instance Supabase GoTrue PG 17 belum diverifikasi via eksekusi. |
| `TC-02` | Verifikasi email → 1 workshop + 9 kategori PRD persis | **PASS static review** | **NOT VERIFIED** | Nama 9 kategori sudah dicocokkan persis dengan migrasi #2. |
| `TC-03` | Idempotensi trigger `D-018` saat re-update `email_confirmed_at` | **PASS static review** | **NOT VERIFIED** | — |
| `TC-04` | Pre-confirmed insert (User B) → 1 workshop + 9 kategori | **PASS static review** | **NOT VERIFIED** | — |
| `TC-05` | User C unverified ditolak baca/tulis (`42501` / `23502`) | **PASS static review** | **NOT VERIFIED** | Telah direvisi (tanpa `WHEN OTHERS`). |
| `TC-06` | Role `anon` ditolak (`42501`) pada 3 tabel, 3 RPC, & `private.my_workshop_id` | **PASS static review** | **NOT VERIFIED** | Telah direvisi (seluruh 3 RPC tercakup). |
| `TC-07` | Isolasi 2 bengkel (`SELECT` & `UPDATE` lintas-bengkel) | **PASS static review** | **NOT VERIFIED** | — |
| `TC-08` | Composite FK tolak kategori bengkel lain & salah tipe (`23503`) | **PASS static review** | **NOT VERIFIED** | — |
| `TC-09` | Column grants tolak spoofing `workshop_id` & hard `DELETE` (`42501`) | **PASS static review** | **NOT VERIFIED** | — |
| `TC-10` | Unique index kategori case-insensitive + trim (`23505`) | **PASS static review** | **NOT VERIFIED** | — |
| `TC-11` | Soft delete & undo oleh pemilik (`row_count` & `deleted_at`) | **PASS static review** | **NOT VERIFIED** | Telah direvisi (assertion `row_count` & `deleted_at`). |
| `TC-12` | 3 RPC laporan (RLS, eksklusi soft-delete, 3 bulan, bulan kosong = 0) | **PASS static review** | **NOT VERIFIED** | Telah direvisi (verifikasi penuh kolom & bulan aktif/kosong). |
| `TC-13` | `CHECK` constraint `receipt_path` (`23514`) | **PASS static review** | **NOT VERIFIED** | — |
| `TC-14` | Policy RLS `storage.objects` (`SELECT`, `INSERT`, `DELETE`) | **PASS static review** | **NOT VERIFIED** | Telah direvisi. Kolom default/trigger internal `storage.objects` pada Supabase PG 17 baru terbukti saat runtime. |

---

## 3. Verifikasi Konsistensi Skema & Batasan Penting

- **Kecocokan nama objek vs migrasi aktual:** Seluruh tabel (`public.workshops`, `public.categories`, `public.transactions`, `storage.objects`), kolom, enum (`transaction_type`, `payment_method`), fungsi (`private.my_workshop_id`, `public.get_summary`, `public.get_category_totals`, `public.get_monthly_totals`), dan bucket (`receipts`) cocok 100% dengan migrasi #1 & #2.
- **Isolasi transaksi:** Skrip diawali `BEGIN;`, diakhiri `ROLLBACK;`, dan memiliki `0` perintah `COMMIT;`.
- **Risiko runtime yang tetap berstatus `NOT VERIFIED` sampai diuji:**
  1. `INSERT` sintetis ke `auth.users` dan `storage.objects` bisa bergantung pada constraint/trigger internal Supabase (`supabase_auth_admin` / `supabase_storage_admin`). Jika ada kolom tambahan yang dibutuhkan saat eksekusi nanti, error akan terlihat jelas (tidak tertelan `WHEN OTHERS`) dan transaksi otomatis rollback.
  2. `TC-14` hanya menguji RLS `storage.objects` di SQL, **bukan** HTTP Storage API (MIME/5 MB/signed URL 60 dtk).
  3. `TC-01`–`TC-04` hanya menguji trigger PostgreSQL, **bukan** HTTP Supabase Auth (OTP 8 digit, masa berlaku 3600 dtk, rate limit).
