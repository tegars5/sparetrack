# SpareTrack — T-205 Pre-Execution Runtime Safety Review

- **Tanggal review:** 2027-01-01 (waktu lokal `+07:00`)
- **File yang direview:** `supabase/tests/rls_test.sql` (682 baris, SHA-256 `14a7f1d22825679a1d60d4d00a6b61a483c4209afeed656a2e906d75d44576c3`, commit `9590a27`)
- **Target environment:** Supabase **Development** — project `sparetrack`, project ref **`zyfaedunwiwrlszwezdg`** (`ap-southeast-1`, `D-012`)
- **Sifat review:** 100% statis/read-only. Tidak ada SQL yang dijalankan, tidak ada perubahan database/migrasi/Auth/Storage/test suite, dan tidak ada commit/push.

---

## 1. Ringkasan Keamanan

- **Kesimpulan:** **`SAFE WITH CONDITIONS`**
- Skrip `supabase/tests/rls_test.sql` **tidak mengandung** perintah DDL (`CREATE`, `ALTER`, `DROP`), **tidak mengandung** `TRUNCATE`, dan **tidak mengandung** `COMMIT`.
- Seluruh operasi DML (`INSERT`, `UPDATE`, `DELETE`) berjalan di dalam **satu transaksi tunggal `BEGIN; ... ROLLBACK;`** (baris 26 s.d. baris 682) menggunakan **data sintetis murni** (`@example.invalid`, UUID tetap `1111...`/`2222...`/`3333...`).
- Seluruh perubahan role (`SET LOCAL ROLE`) dan konfigurasi sesi (`set_config(..., true)`) bersifat **transaction-local**, sehingga otomatis kembali ke kondisi awal saat `ROLLBACK`.
- Operasi SQL langsung ke `auth.users` dan `storage.objects` **tidak memicu** pengiriman email SMTP/OTP GoTrue dan **tidak mengunggah** file fisik ke object storage.
- Meskipun aman secara desain transaksi, eksekusi tetap memerlukan **syarat operasional wajib** (§5) agar tidak terjadi eksekusi parsial atau salah target project.

---

## 2. Daftar Operasi SQL & Potensi Efek Samping

### 2.1 Kontrol Transaksi & Pengaturan Sesi

| Operasi | Lokasi | Jumlah | Efek Samping & Pembatalan |
|---|---|---|---|
| `begin;` / `rollback;` | Baris 26 & 682 | 1 pasang | Membungkus seluruh suite secara atomik. Semua DML dibatalkan pada `rollback;` maupun jika terjadi exception tak tertangkap. |
| `commit` | — | **0** | Tidak ada commit permanen. |
| `CREATE` / `ALTER` / `DROP` / `TRUNCATE` | — | **0** | Tidak ada perubahan skema/struktur objek database. |
| `set_config(..., true)` (`app_test.*`, `request.jwt.*`) | Blok 1–5 | 18 kali | Parameter ke-3 = `true` (*transaction-local*). Otomatis dibersihkan saat `ROLLBACK`. |
| `set local role authenticated/anon` + `reset role;` | Top-level (antarblok) | 4 pasang | Bersifat *transaction-local* dan ditutup `reset role;`. Tidak mencemari koneksi pool. |

### 2.2 Operasi DML (Seluruhnya di dalam `BEGIN; ... ROLLBACK;`)

| Tabel Target | Operasi | Rincian | Potensi Efek Samping |
|---|---|---|---|
| `auth.users` | 3× `INSERT`, 2× `UPDATE` | User A, B, C sintetis (`rls-user-{a,b,c}@example.invalid`), update `email_confirmed_at` pada User A. | Memicu trigger `on_auth_user_created` (`D-018`). Tidak mengirim email OTP karena tidak lewat GoTrue HTTP API. Dibatalkan penuh oleh `ROLLBACK`. |
| `public.workshops` | 2× `INSERT` (via trigger), 1× `INSERT` ditolak (`42501`), 1× `UPDATE` (`0` baris), 1× `DELETE` ditolak (`42501`) | Workshop A & B dari trigger; percobaan bypass/hapus oleh User C/A. | Memakai `gen_random_uuid()` (tanpa sequence). Dibatalkan penuh oleh `ROLLBACK`. |
| `public.categories` | 18× `INSERT` (via trigger), 3× `INSERT` ditolak, 1× `UPDATE` (`0` baris), 1× `DELETE` ditolak | 9 kategori default × 2 bengkel; uji penolakan unverified, spoofing `workshop_id`, duplikat nama. | Tanpa sequence. Dibatalkan penuh oleh `ROLLBACK`. |
| `public.transactions` | 3× `INSERT` valid, 4× `INSERT` ditolak, 6× `UPDATE` (termasuk 1 ditolak `23514`), 1× `DELETE` ditolak | `trx_b1`, `trx_a1`, `trx_a2`; uji soft delete/undo, `receipt_path`, FK gabungan, column grants. | Memicu `transactions_updated_at` (`BEFORE UPDATE`). Tanpa sequence. Dibatalkan penuh oleh `ROLLBACK`. |
| `storage.objects` | 2× `INSERT` valid, 1× `INSERT` ditolak (`42501`), 2× `DELETE` (`0` baris & `1` baris) | Metadata objek `nota_b.jpg` & `1700000000.jpg` pada bucket `receipts`. | Hanya menyentuh baris metadata PostgreSQL, bukan file fisik Storage backend. Dibatalkan penuh oleh `ROLLBACK`. |

### 2.3 Operasi yang Efeknya Tidak Sepenuhnya Dibatalkan oleh `ROLLBACK`
- **Sequence:** `public.workshops`, `public.categories`, dan `public.transactions` **tidak memakai sequence** (semuanya `uuid` via `gen_random_uuid()`), sehingga tidak ada *gap* sequence pada tabel aplikasi.
- **WAL, statistik `pg_stat_user_tables`, & dead tuples (MVCC):** Transaksi yang di-rollback tetap menulis WAL sementara dan meninggalkan sedikit *dead tuples* (diambil kembali oleh autovacuum). Dampaknya dapat diabaikan pada database dev.
- **Log `RAISE NOTICE` / error log Postgres:** Pesan `PASS [TC-xx]` tercetak di output sesi/log. Tidak mengandung secret, password, maupun PII nyata (hanya email sintetis `@example.invalid`).

---

## 3. Pemeriksaan Data Sintetis vs Data Pengguna Nyata

- **Data sintetis 100%:** Menggunakan UUID tetap (`11111111-...`, `22222222-...`, `33333333-...`) dan domain RFC 2606 `@example.invalid` (`rls-user-a@example.invalid`, `rls-user-b@example.invalid`, `rls-user-c@example.invalid`).
- **Kondisi data dev saat ini:** Berdasarkan `docs/T203_MIGRATION_EXECUTION_REPORT.md`, database dev `zyfaedunwiwrlszwezdg` memiliki **`0` baris** pada `auth.users`, `workshops`, `categories`, `transactions`, dan `storage.objects`.
- **Risiko menyentuh data pengguna nyata:** **Tidak ada** pada kondisi saat ini; seluruh operasi `UPDATE`/`DELETE` menargetkan ID sintetis di dalam transaksi yang di-rollback.

---

## 4. Identifikasi Risiko & Mitigasi

| ID | Risiko | Tingkat | Mitigasi Wajib |
|---|---|---|---|
| **SR-01** | **Salah target project** (dijalankan di selain `zyfaedunwiwrlszwezdg`). | Tinggi | Verifikasi `project_id = "zyfaedunwiwrlszwezdg"` sebelum eksekusi; pastikan `auth.users = 0` sebelum menjalankan skrip. |
| **SR-02** | **Eksekusi terpecah lintas panggilan SQL** (connection pooler Supavisor dapat memutus konteks transaksi `BEGIN`/`ROLLBACK` jika dikirim terpisah). | Tinggi | Kirim **seluruh isi `supabase/tests/rls_test.sql` dalam satu panggilan `execute_sql` atomik** tanpa memecah blok dan tanpa menghapus `BEGIN;`/`ROLLBACK;`. |
| **SR-03** | **Output `RAISE NOTICE` tidak selalu ditampilkan oleh driver HTTP/MCP `execute_sql`.** | Sedang | `execute_sql` tetap akan **gagal dengan `RAISE EXCEPTION 'FAIL [TC-xx]'`** bila ada 1 pun assertion gagal; jika transaksi selesai tanpa error sampai `ROLLBACK`, seluruh 14 blok lolos. Tetap laporkan output aktual apa adanya (jangan mengarang baris `NOTICE` jika tidak muncul di output). |
| **SR-04** | **Constraint/trigger internal `auth.users` atau `storage.objects` pada Supabase PG 17** menolak `INSERT` sintetis (misal kolom wajib tambahan atau ownership `supabase_storage_admin`). | Sedang | Karena tidak ada `WHEN OTHERS`, kegagalan langsung menghentikan transaksi dan memicu `ROLLBACK` otomatis (nol kerusakan data). Laporkan error persis dan minta persetujuan sebelum mengubah skrip. |
| **SR-05** | **Sisa data jika terjadi kesalahan tak terduga pada wrapper eksekusi.** | Rendah | Jalankan kueri verifikasi read-only pasca-eksekusi (`SELECT count(*)` pada `auth.users`, `workshops`, `categories`, `transactions`, `storage.objects`) untuk membuktikan seluruhnya tetap `0`. |
| **SR-06** | **Kesalahpahaman cakupan bukti:** menganggap lulusnya `rls_test.sql` berarti Auth OTP HTTP & Storage HTTP API sudah teruji. | Sedang | Catat eksplisit bahwa `rls_test.sql` hanya membuktikan lapisan PostgreSQL; Auth HTTP (OTP 8 digit, 3600 dtk, rate limit) dan Storage HTTP (MIME, 5 MB, signed URL 60 dtk) tetap diuji pada Fase 3 & Fase 5. |

---

## 5. Kesimpulan & Rekomendasi Sebelum Runtime Test

**Kesimpulan:** **`SAFE WITH CONDITIONS`**

**Syarat & rekomendasi sebelum eksekusi `T-205` runtime pada project dev `zyfaedunwiwrlszwezdg`:**
1. Dapatkan **persetujuan eksplisit pemilik** untuk menjalankan `supabase/tests/rls_test.sql` pada project dev `zyfaedunwiwrlszwezdg`.
2. Lakukan pemeriksaan read-only pra-eksekusi singkat untuk memastikan `auth.users`, `workshops`, `categories`, `transactions`, dan `storage.objects` berjumlah `0`.
3. Jalankan seluruh `supabase/tests/rls_test.sql` dalam **satu panggilan atomik** `execute_sql(project_id: "zyfaedunwiwrlszwezdg")` tanpa modifikasi.
4. Segera jalankan pemeriksaan read-only pasca-eksekusi untuk membuktikan `0` baris tersisa di kelima tabel (bukti `ROLLBACK` berhasil).
5. Jika terjadi error pada `auth.users`/`storage.objects` atau kegagalan test case mana pun, **hentikan**, laporkan pesan error verbatim, dan jangan ubah SQL atau database tanpa persetujuan baru.
