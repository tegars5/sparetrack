# SpareTrack — T-205 SQL Test Suite Re-Audit & Reconstruction Review

- **Tanggal review:** 2027-01-01 (waktu lokal `+07:00`)
- **Objek review:** `supabase/tests/rls_test.sql` (rekonstruksi bersih) dan `supabase/tests/README.md`
- **Acuan kebenaran:**
  - `supabase/migrations/20270101013000_initial_schema.sql` (`20261231191635`)
  - `supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql` (`20261231191804`)
  - `docs/DECISIONS.md` (`D-018`), `PRD.md` v1.2, `docs/DATABASE.md`, `docs/TESTING.md`
- **Batasan dipatuhi:** Tidak ada SQL yang dijalankan ke Supabase dev; tidak ada perubahan migrasi, Auth Dashboard, maupun kode Flutter.

---

## 1. Masalah yang Ditemukan pada Re-Audit & Perbaikan pada Rekonstruksi

| # | Area | Masalah yang ditemukan sebelum rekonstruksi | Perbaikan pada `rls_test.sql` final |
|---|---|---|---|
| 1 | `TC-04` | Hanya memeriksa `count(*) = 9` untuk kategori User B, belum mencocokkan nama 9 kategori persis PRD. | Ditambahkan pencocokan array exact 9 kategori PRD (`v_actual_cats is distinct from v_expected_cats`) sama seperti `TC-02`. |
| 2 | `TC-05` | User C unverified belum diuji penolakan `INSERT` ke `public.transactions` (hanya `workshops` & `categories`). | Ditambahkan uji `INSERT` ke `public.transactions` dengan SQLSTATE spesifik `not_null_violation or insufficient_privilege` (`23502`/`42501`). |
| 3 | `TC-09` | Belum menguji spoofing `workshop_id` pada `public.categories` dan belum menguji hard `DELETE` pada `public.workshops`. | Ditambahkan uji spoofing `workshop_id` di `public.categories` (`42501`) serta hard `DELETE` pada seluruh 3 tabel (`workshops`, `categories`, `transactions`). |
| 4 | `TC-12` | Pada rentang 3 bulan (`2026-10`–`2026-12`), baru memeriksa `2026-11-01` dan `2026-12-01` (belum memeriksa `2026-10-01`). | Diperiksa ketiga bulan secara eksplisit (`2026-10-01` = `0/0`, `2026-11-01` = `0/0`, `2026-12-01` = `150000/0`) menggunakan `INTO STRICT`. |
| 5 | Single-row lookup | Beberapa `SELECT ... INTO` memakai `min(id::text)::uuid` atau tanpa `STRICT`. | Diganti `SELECT ... INTO STRICT` pada seluruh query yang wajib mengembalikan tepat 1 baris (mencegah silent null / multi-row). |
| 6 | Konsistensi komentar | Komentar baris 20 menyebut teks `WHEN OTHERS` yang memicu false positive pada grep statis. | Rekonstruksi bersih tanpa kemunculan `WHEN OTHERS` sama sekali di seluruh file. |

---

## 2. Hasil Pemeriksaan Sintaks & Statis (Parser PostgreSQL 18.7 Lokal + Skrip Python — Tanpa Koneksi Supabase)

> Catatan: Seluruh pemeriksaan di bawah berjalan 100% lokal (terisolasi dari Supabase dev) dan merupakan **validasi sintaks/statis**, **bukan** bukti eksekusi runtime terhadap Supabase dev.

### 2.1 Validasi Parser PostgreSQL 18.7 Lokal (Asli)
- **Mesin:** `PostgreSQL stand-alone backend 18.7` (`postgres.exe --single` pada cluster sementara terisolasi di folder scratch, lalu langsung dihapus; `SET check_function_bodies = on`).
- **Objek yang dikompilasi oleh `gram.y` & `pl_gram.y`:** Seluruh 5 blok `DO $$` (dikompilasi sebagai `pg_temp.validate_do_block_1..5()` tanpa eksekusi body) + seluruh statement SQL top-level (`BEGIN;`, `SELECT set_config(...)`, `SET LOCAL ROLE`, `RESET ROLE`, `ROLLBACK;`) — total `32` command.
- **Hasil:** **`TOTAL_ERRORS = 0`** (`PASS` validasi sintaks SQL & PL/pgSQL PostgreSQL 18.7).
- **Identitas artefak terverifikasi terhadap commit `9590a27` (SHA-256 identik byte-for-byte):**
  - `supabase/tests/rls_test.sql`: `14a7f1d22825679a1d60d4d00a6b61a483c4209afeed656a2e906d75d44576c3`
  - `supabase/tests/README.md`: `099e7856334c10a63b31d7e7e7215b034e5bb39a81cbb071ee846261654c34c6`

### 2.2 Pemeriksaan Struktural Python (Offline)

| Pemeriksaan | Hasil |
|---|---|
| `BEGIN;` di awal & `ROLLBACK;` di akhir | **PASS** (`has_begin = True`, `has_rollback = True`, `has_commit = False`) |
| Kemunculan `WHEN OTHERS` (executable maupun komentar) | **PASS** (`0` ditemukan) |
| Deklarasi variabel duplikat di tiap blok `DECLARE` | **PASS** (`0` duplikat) |
| Variabel `v_*` digunakan tanpa deklarasi | **PASS** (`0` undeclared) |
| Exception handler duplikat dalam satu subblok | **PASS** (`0` duplikat) |
| `PERFORM` di luar blok `DO $$ ... $$` | **PASS** (`0` ditemukan) |
| `SET LOCAL ROLE` / `RESET ROLE` di dalam blok `DO $$` | **PASS** (`0` di dalam `DO`; `4` pasangan top-level) |
| Keseimbangan `IF` / `END IF` dan `BEGIN` / `END` | **PASS** (100% seimbang) |
| Setiap `TC-01`–`TC-14` punya assertion `FAIL` dan `PASS` | **PASS** (`14/14` lengkap) |
| Secret scan (`rls_test.sql`, `README.md`, `T205_SQL_REVIEW.md`) | **PASS** (`0` temuan) |

---

## 3. Status Per Test Case (`TC-01` – `TC-14`)

| TC | Cakupan | Status Statis | Status Runtime |
|---|---|---|---|
| `TC-01` | Signup unverified (`email_confirmed_at IS NULL`) → 0 workshop/kategori | **PASS** | **NOT VERIFIED** |
| `TC-02` | Verifikasi email → 1 workshop + 9 kategori exact PRD | **PASS** | **NOT VERIFIED** |
| `TC-03` | Idempotensi trigger `D-018` saat re-update `email_confirmed_at` | **PASS** | **NOT VERIFIED** |
| `TC-04` | Pre-confirmed insert (User B) → 1 workshop + 9 kategori exact PRD | **PASS** | **NOT VERIFIED** |
| `TC-05` | User C unverified diblokir baca/tulis pada seluruh 3 tabel (`42501`/`23502`) | **PASS** | **NOT VERIFIED** |
| `TC-06` | Role `anon` diblokir (`42501`) pada 3 tabel, 3 RPC laporan, & `private.my_workshop_id` | **PASS** | **NOT VERIFIED** |
| `TC-07` | Isolasi 2 bengkel (`SELECT` & `UPDATE` lintas-bengkel) | **PASS** | **NOT VERIFIED** |
| `TC-08` | Composite FK tolak kategori bengkel lain & salah tipe (`23503`) | **PASS** | **NOT VERIFIED** |
| `TC-09` | Column grants tolak spoofing `workshop_id` (categories & transactions) & hard `DELETE` (3 tabel) | **PASS** | **NOT VERIFIED** |
| `TC-10` | Unique index kategori case-insensitive + trim (`23505`) | **PASS** | **NOT VERIFIED** |
| `TC-11` | Soft delete & undo oleh pemilik (`row_count` & `deleted_at`) | **PASS** | **NOT VERIFIED** |
| `TC-12` | 3 RPC laporan (RLS, eksklusi soft-delete, 4 kolom kategori, 3 bulan lengkap) | **PASS** | **NOT VERIFIED** |
| `TC-13` | `CHECK` constraint `receipt_path` (`23514`) | **PASS** | **NOT VERIFIED** |
| `TC-14` | Policy RLS `storage.objects` (`SELECT`, `INSERT` lintas-bengkel; `DELETE` dipindahkan ke Storage HTTP API Fase 5 `T-505`/`T-507` sesuai Opsi B) | **PASS** | **NOT VERIFIED** |

---

## 4. Hal-Hal yang Masih `NOT VERIFIED`

1. **Eksekusi runtime PostgreSQL 17 pada Supabase dev (`zyfaedunwiwrlszwezdg`):** Seluruh `TC-01`–`TC-14` belum dijalankan.
2. **Constraint internal `auth.users` & `storage.objects` pada Supabase PG 17:** Apakah `INSERT` sintetis ke `auth.users` dan `storage.objects` membutuhkan kolom tambahan pada versi GoTrue/Storage saat ini baru dapat dibuktikan saat eksekusi.
3. **Lapisan HTTP Supabase Auth & Storage API:** Pengiriman email OTP 8 digit, masa berlaku 3600 detik, rate limit (Fase 3 `T-308`), serta validasi MIME/5 MB, signed URL 60 detik, dan pengujian `DELETE` receipt via Storage HTTP API sesuai Opsi B (Fase 5 `T-505`/`T-507`).
