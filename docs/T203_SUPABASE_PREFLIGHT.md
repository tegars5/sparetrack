# SpareTrack — T-203 Supabase Preflight Report (READ-ONLY)

- **Tanggal preflight:** 2027-01-01 (waktu lokal `+07:00`)
- **Sifat pemeriksaan:** 100% READ-ONLY via Supabase MCP (`get_project`, `list_tables`, `list_migrations`, `execute_sql` hanya `SELECT`, `get_advisors`). Tidak ada migrasi, DDL, DML, atau perubahan konfigurasi yang dijalankan.

---

## 1. Identitas & Status Project Terverifikasi

| Item | Nilai aktual | Sumber bukti |
|---|---|---|
| Nama project | `sparetrack` | `get_project` |
| Project Ref / ID | `zyfaedunwiwrlszwezdg` | `get_project` |
| Organisasi | `onvakrmaffpjfhvjsetr` | `get_project` |
| Region | `ap-southeast-1` | `get_project` |
| Status | `ACTIVE_HEALTHY` | `get_project` |
| Environment | `dev` (disetujui di `docs/DECISIONS.md` `D-012`) | `docs/DECISIONS.md` |
| Engine PostgreSQL | `17.12` (`17.12.0.012`, GA) | `get_project`, `execute_sql` |
| SQL role koneksi MCP | `postgres` | `execute_sql` (`current_user`) |

---

## 2. Kondisi Database Aktual

| Objek / Pemeriksaan | Kondisi aktual | Sumber bukti |
|---|---|---|
| Migration history | Kosong (`0` migrasi) | `list_migrations` → `{"migrations":[]}` |
| Schema `private` | Belum ada (`0`) | `execute_sql` (`pg_namespace`) |
| Tabel di `public` dan `private` | Kosong (`0` tabel; `workshops`, `categories`, `transactions` belum ada) | `list_tables` → `{"tables":[]}` & `pg_tables` |
| Enum `public.transaction_type`, `public.payment_method` | Belum ada (`{}`) | `execute_sql` (`pg_type`) |
| Fungsi di `public` dan `private` | Kosong (`0` fungsi) | `execute_sql` (`pg_proc`) |
| Trigger (`on_auth_user_created`, `*_updated_at`) | Belum ada (`{}`) | `execute_sql` (`pg_trigger`) |
| Bucket `storage.buckets` (`receipts`) | Kosong (`0` bucket) | `execute_sql` (`storage.buckets`) |
| Policy `receipts_*` pada `storage.objects` | Belum ada (`{}`); RLS `storage.objects` sudah aktif (`true`) | `execute_sql` (`pg_policies`, `pg_tables`) |
| Jumlah user di `auth.users` | `0` baris (tidak ada data eksisting yang terdampak) | `execute_sql` (`auth.users`) |
| Security advisor | Bersih (`0` lints) | `get_advisors(security)` |
| Owner `auth.users` / `storage.objects` | `supabase_auth_admin` / `supabase_storage_admin` | `execute_sql` (`pg_tables`) |

---

## 3. Daftar Migrasi yang Akan Dijalankan (Berurutan)

1. **`supabase/migrations/20270101013000_initial_schema.sql`** (`T-202`, commit `70faf97`):
   - Membuat schema `private`, enum `transaction_type` & `payment_method`, tabel `workshops`, `categories`, `transactions`, index, trigger `updated_at`, fungsi & trigger awal `handle_new_user()`/`on_auth_user_created`, grant per kolom (`anon` dicabut), RLS 3 tabel, 3 fungsi laporan `SECURITY INVOKER`, serta bucket private `receipts` + 3 policy `storage.objects`.
2. **`supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql`** (`T-AP08-03`, commit `2207e58`):
   - Mengganti `private.handle_new_user()` (idempoten dengan `ON CONFLICT (owner_id) DO NOTHING`, guard `email_confirmed_at IS NOT NULL`, `REVOKE ALL FROM public, anon, authenticated`) dan mengganti trigger `on_auth_user_created` menjadi `AFTER INSERT OR UPDATE OF email_confirmed_at ... WHEN (new.email_confirmed_at IS NOT NULL)`.

---

## 4. Potensi Konflik & Risiko

| # | Risiko / Potensi Konflik | Penilaian | Mitigasi |
|---|---|---|---|
| 1 | Konflik nama objek (`schema`, `enum`, `table`, `function`, `trigger`, `bucket`, `policy`) | **Tidak ada.** Seluruh objek target terbukti belum ada di database. | Terapkan berurutan 1 → 2. |
| 2 | Kehilangan atau kerusakan data eksisting | **Tidak ada.** `auth.users` memiliki `0` baris, tabel aplikasi `0`, bucket `0`. | — |
| 3 | Hak akses pembuatan trigger pada `auth.users` (owner `supabase_auth_admin`) dan policy pada `storage.objects` (owner `supabase_storage_admin`) | **Perlu diverifikasi saat eksekusi.** Role MCP adalah `postgres`. Jika Supabase menolak salah satu DDL karena ownership, migrasi akan gagal atomik di transaksi yang bersangkutan. | Jika gagal, hentikan `T-203` dan laporkan error apa adanya tanpa memodifikasi SQL secara sepihak. |
| 4 | Perbedaan pencatatan versi migrasi antara MCP `apply_migration` dan nama file lokal | **Risiko minor.** `apply_migration` mencatat timestamp versi di `supabase_migrations.schema_migrations`. | Gunakan nama migrasi yang konsisten (`initial_schema` lalu `defer_workshop_creation_until_email_verified`) dan catat versi aktual hasil `list_migrations` di `docs/DATABASE.md` & `docs/IMPLEMENTATION_STATUS.md`. |

---

## 5. Rekomendasi Urutan Penerapan pada `T-203`

1. Terapkan migrasi #1 (`20270101013000_initial_schema.sql`) via `apply_migration(name: "initial_schema")`.
2. Terapkan migrasi #2 (`20270101014000_defer_workshop_creation_until_email_verified.sql`) via `apply_migration(name: "defer_workshop_creation_until_email_verified")`.
3. Jalankan verifikasi katalog pasca-migrasi (read-only): `list_migrations`, `list_tables(verbose: true)`, cek `pg_policies`, `pg_trigger` (pastikan definisi `on_auth_user_created` sesuai `D-018`), `storage.buckets`, dan `get_advisors(security)` + `get_advisors(performance)`.
4. Lanjut ke `T-204` (verifikasi Dashboard Auth: Confirm email ON, password min 8, template `{{ .Token }}`, rate limit) dan `T-205` (tes RLS 2 bengkel + verifikasi `D-018` dalam transaksi rollback) setelah disetujui.

---

## 6. Putusan Kesiapan `T-203`

**SIAP DIJALANKAN (`READY FOR T-203`).**

Database project dev `sparetrack` (`zyfaedunwiwrlszwezdg`) berstatus `ACTIVE_HEALTHY`, bersih dari objek/data yang berkonflik, dan kedua migrasi kompatibel secara berurutan. Menunggu persetujuan eksplisit pemilik untuk mengeksekusi **`T-203`**.
