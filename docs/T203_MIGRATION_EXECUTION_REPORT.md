# SpareTrack — T-203 Migration Execution & Verification Report

- **Tanggal eksekusi:** 2027-01-01 (waktu lokal `+07:00`)
- **Project target:** `sparetrack` (`zyfaedunwiwrlszwezdg`, region `ap-southeast-1`, environment `dev` per `D-012`)
- **Metode eksekusi:** Supabase MCP `apply_migration` (berurutan 1 → 2, tanpa modifikasi SQL)
- **Batasan dipatuhi:** `T-204` dan `T-205` tidak dijalankan, konfigurasi Auth Dashboard tidak diubah, tidak ada data uji yang dibuat.

---

## 1. Status Eksekusi Migrasi

| Urutan | File lokal (Git) | Supabase Version | Supabase Name | Status |
|---|---|---|---|---|
| 1 | `supabase/migrations/20270101013000_initial_schema.sql` (`70faf97`) | `20261231191635` | `initial_schema` | **SUCCESS** |
| 2 | `supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql` (`2207e58`) | `20261231191804` | `defer_workshop_creation_until_email_verified` | **SUCCESS** |

Verifikasi pra-eksekusi: Git working tree bersih, `70faf97` dan `2207e58` ada di `origin/main`, dan file lokal 100% identik dengan `origin/main`. Migrasi #1 diverifikasi terlebih dahulu (`list_migrations` & `list_tables`) sebelum migrasi #2 dijalankan.

---

## 2. Bukti Verifikasi Pascamigrasi (READ-ONLY)

### 2.1 Migration History (`list_migrations`)
- `20261231191635` — `initial_schema`
- `20261231191804` — `defer_workshop_creation_until_email_verified`

### 2.2 Schema, Tabel, & Constraint (`list_tables(verbose: true)` & `pg_namespace`)
- Schema `private`: **ada** (`has_private_schema = true`).
- `public.workshops`: `rls_enabled = true`, `rows = 0`, PK `id`, unique `owner_id`, FK `owner_id -> auth.users(id)`, CHECK `name` (1–100), `address` (≤ 300), `phone` (≤ 20).
- `public.categories`: `rls_enabled = true`, `rows = 0`, PK `id`, default `workshop_id = private.my_workshop_id()`, FK `workshop_id -> public.workshops(id)`, CHECK `name` (1–50).
- `public.transactions`: `rls_enabled = true`, `rows = 0`, PK `id`, default `workshop_id = private.my_workshop_id()`, composite FK `(category_id, workshop_id, type) -> public.categories(id, workshop_id, type)`, CHECK `amount` (`1..999999999999`), `note` (≤ 500).

### 2.3 Enum & Fungsi (`pg_type`, `pg_proc`)
- Enum:
  - `public.transaction_type`: `['income', 'expense']`
  - `public.payment_method`: `['cash', 'transfer', 'qris', 'other']`
- Fungsi (seluruh 6 fungsi memakai `search_path=""`):
  - `private.handle_new_user` — `SECURITY DEFINER`
  - `private.my_workshop_id` — `SECURITY INVOKER`
  - `private.set_updated_at` — `SECURITY INVOKER`
  - `public.get_summary` — `SECURITY INVOKER`
  - `public.get_category_totals` — `SECURITY INVOKER`
  - `public.get_monthly_totals` — `SECURITY INVOKER`

### 2.4 Trigger (`pg_trigger` / `pg_get_triggerdef`)
- **`on_auth_user_created` (verifikasi D-018 / AP-08 Pilihan A):**
  ```sql
  CREATE TRIGGER on_auth_user_created
  AFTER INSERT OR UPDATE OF email_confirmed_at ON auth.users
  FOR EACH ROW
  WHEN ((new.email_confirmed_at IS NOT NULL))
  EXECUTE FUNCTION private.handle_new_user()
  ```
- **Trigger `updated_at`:**
  - `workshops_updated_at` (`BEFORE UPDATE ON public.workshops`)
  - `categories_updated_at` (`BEFORE UPDATE ON public.categories`)
  - `transactions_updated_at` (`BEFORE UPDATE ON public.transactions`)

### 2.5 RLS & Storage Policies (`pg_policies`, `storage.buckets`)
- `public.workshops` (`authenticated`): `workshops_select` (`SELECT`), `workshops_update` (`UPDATE`) — **tanpa `INSERT` dan tanpa `DELETE`**.
- `public.categories` (`authenticated`): `categories_select`, `categories_insert`, `categories_update` — **tanpa `DELETE`**.
- `public.transactions` (`authenticated`): `transactions_select`, `transactions_insert`, `transactions_update` — **tanpa `DELETE`**.
- `storage.objects` (`authenticated`): `receipts_select`, `receipts_insert`, `receipts_delete`.
- Bucket `receipts`: `public = false`, `file_size_limit = 5242880` (5 MB), `allowed_mime_types = ['image/jpeg', 'image/png', 'image/webp']`.

---

## 3. Hasil Security & Performance Advisor

- **Security Advisor (`get_advisors(security)`):** **`0` lints (bersih).**
- **Performance Advisor (`get_advisors(performance)`):** **`0` WARN, `0` ERROR**; terdapat `2` temuan level `INFO` (`unused_index` pada `transactions_list_idx` dan `transactions_category_idx`) — wajar karena tabel baru dibuat dan masih `0` baris. Referensi: [Supabase Database Linter `0005_unused_index`](https://supabase.com/docs/guides/database/database-linter?lint=0005_unused_index).

---

## 4. Langkah Selanjutnya (Menunggu Persetujuan)

1. `T-204`: Konfigurasi & verifikasi pengaturan Supabase Auth Dashboard (Confirm email ON, password min 8, template email `{{ .Token }}`, rate limit).
2. `T-205`: Uji keamanan RLS 2 bengkel + uji trigger `D-018` (unverified vs verified & idempotensi) dalam transaksi rollback.
