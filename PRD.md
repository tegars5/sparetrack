# PRD: SpareTrack

Aplikasi pencatatan pendapatan dan pengeluaran bengkel.

- **Versi dokumen:** 1.2 (1 Januari 2027)
- **Fungsi dokumen:** menentukan APA yang dibangun. Cara membangunnya ada di `CLAUDE.md` dan `.claude/rules/`.
- Fitur yang tidak tertulis di sini berarti **tidak dibangun** sampai PRD ini diubah atas persetujuan pemilik project.

## 1. Latar belakang dan tujuan

Pemilik bengkel perlu tahu uang masuk, uang keluar, dan laba tanpa merekap buku catatan secara manual.

Tujuan versi 1 (MVP):

1. Mencatat satu transaksi dalam waktu kurang dari 30 detik.
2. Melihat pendapatan, pengeluaran, dan laba per periode dengan angka yang akurat.
3. Mengekspor laporan ke PDF dan CSV.

## 2. Pengguna dan asumsi

| Hal | Keputusan versi 1 |
|---|---|
| Pengguna | Pemilik bengkel, satu akun untuk satu bengkel |
| Peran/role | Tidak ada. Belum ada akun kasir atau mekanik |
| Platform | Android. Platform lain belum diuji atau didukung |
| Koneksi | Wajib online |
| Bahasa | Indonesia |
| Mata uang | Rupiah, tanpa desimal |
| Zona waktu | Mengikuti tanggal lokal perangkat |

Semua data memakai `workshop_id` sejak awal, sehingga akun karyawan bisa ditambahkan nanti tanpa merombak tabel transaksi.

## 3. Ruang lingkup

**Termasuk versi 1:** autentikasi, profil bengkel, kategori, transaksi, dashboard, laporan, ekspor PDF/CSV.

**Tidak termasuk versi 1:**

- Stok atau inventaris sparepart
- Data pelanggan, kendaraan, booking, atau antrean servis
- Nota/invoice pelanggan, utang piutang, cicilan, pajak
- Akun karyawan, role, dan multi-cabang
- Mode offline dan sinkronisasi
- Impor CSV
- Payment gateway, notifikasi push, chat, fitur AI
- Login Google atau nomor HP
- Tema gelap dan multi-bahasa

## 4. Kebutuhan fungsional

### 4.1 Autentikasi (`features/auth`)

- **AUTH-1** Daftar dengan nama bengkel, email, dan password (minimal 8 karakter).
- **AUTH-2** Verifikasi email dengan kode OTP yang dikirim lewat email.
- **AUTH-3** Login dengan email dan password. Sesi tetap tersimpan setelah aplikasi ditutup.
- **AUTH-4** Lupa password: minta kode OTP lewat email, lalu buat password baru.
- **AUTH-5** Logout, dengan dialog konfirmasi.
- **AUTH-6** Lihat dan ubah profil bengkel: nama, alamat, telepon.

Kriteria penerimaan:

- Pengguna yang belum login tidak bisa membuka halaman selain halaman autentikasi.
- Pesan login gagal selalu "Email atau password salah", tanpa memberi tahu mana yang salah.
- Pendaftaran berhasil otomatis membuat satu bengkel beserta kategori bawaan.
- Setelah logout, data pengguna sebelumnya tidak terlihat oleh pengguna berikutnya.

### 4.2 Kategori (`features/categories`)

- **CAT-1** Lihat kategori, dipisah antara pendapatan dan pengeluaran.
- **CAT-2** Tambah kategori: nama dan tipe.
- **CAT-3** Ubah nama kategori. Tipe tidak bisa diubah setelah dibuat.
- **CAT-4** Nonaktifkan dan aktifkan kembali kategori. Tidak ada hapus permanen.

Kategori bawaan:

- **Pendapatan:** Jasa Servis, Penjualan Sparepart, Pendapatan Lain
- **Pengeluaran:** Pembelian Sparepart, Gaji Karyawan, Listrik & Air, Sewa Tempat, Peralatan, Pengeluaran Lain

Kriteria penerimaan:

- Nama tidak boleh sama dalam tipe yang sama, tanpa membedakan huruf besar/kecil.
- Kategori nonaktif tidak muncul saat membuat transaksi, tetapi tetap tampil di transaksi lama dan laporan.

### 4.3 Transaksi (`features/transactions`)

- **TRX-1** Tambah transaksi pendapatan atau pengeluaran.
- **TRX-2** Lihat daftar, terbaru di atas, dimuat bertahap 20 data per halaman.
- **TRX-3** Filter berdasarkan tipe, kategori, dan rentang tanggal. Cari berdasarkan catatan.
- **TRX-4** Lihat detail dan ubah transaksi.
- **TRX-5** Hapus transaksi dengan konfirmasi, dan ada tombol "Urungkan" setelahnya.
- **TRX-6** Lampirkan satu foto nota (opsional) dari kamera atau galeri.

| Field | Wajib | Aturan |
|---|---|---|
| Tipe | Ya | Pendapatan atau pengeluaran |
| Nominal | Ya | Bilangan bulat Rp1 sampai Rp999.999.999.999 |
| Kategori | Ya | Aktif, dan tipenya sama dengan tipe transaksi |
| Tanggal | Ya | Bawaan hari ini, tidak boleh lebih dari hari ini |
| Metode bayar | Ya | Tunai (bawaan), Transfer, QRIS, Lainnya |
| Catatan | Tidak | Maksimal 500 karakter |
| Foto nota | Tidak | JPG, PNG, atau WebP, maksimal 5 MB |

Kriteria penerimaan:

- Nominal tampil dengan format `Rp1.500.000`, termasuk saat diketik.
- Mengganti tipe akan mengosongkan kategori yang sudah dipilih.
- Tombol simpan nonaktif selama proses penyimpanan agar transaksi tidak tercatat dua kali.
- Jika koneksi putus saat menyimpan, isian form tidak hilang dan pengguna diminta memeriksa daftar sebelum mencoba lagi.
- Jika upload foto gagal, transaksi tetap tersimpan dan foto bisa diunggah ulang.
- Transaksi terhapus tidak muncul di daftar, dashboard, laporan, atau ekspor.

### 4.4 Dashboard (`features/dashboard`)

- **DSH-1** Ringkasan pendapatan, pengeluaran, dan laba bulan ini.
- **DSH-2** Grafik pendapatan dan pengeluaran 6 bulan terakhir.
- **DSH-3** Lima transaksi terakhir.
- **DSH-4** Tombol cepat tambah pendapatan dan tambah pengeluaran.

Kriteria penerimaan:

- Angka langsung diperbarui setelah transaksi ditambah, diubah, atau dihapus.
- Bulan tanpa transaksi tampil sebagai Rp0, bukan dilewati.

### 4.5 Laporan (`features/reports`)

- **RPT-1** Pilih periode: hari ini, minggu ini (mulai Senin), bulan ini, tahun ini, atau rentang bebas.
- **RPT-2** Lihat total pendapatan, pengeluaran, dan laba.
- **RPT-3** Lihat rincian per kategori.
- **RPT-4** Ekspor PDF: nama bengkel, periode, ringkasan, rincian kategori, dan daftar transaksi.
- **RPT-5** Ekspor CSV: tanggal, tipe, kategori, metode bayar, nominal, catatan.

Kriteria penerimaan:

- **Laba = total pendapatan - total pengeluaran.** Ini laba kas sederhana, bukan laba akuntansi. Nilai negatif ditampilkan sebagai rugi.
- Total di dashboard, laporan, PDF, dan CSV sama untuk periode yang sama.
- Ekspor memuat semua transaksi pada periode itu, bukan hanya halaman pertama.

## 5. Halaman dan navigasi

| Rute | Halaman |
|---|---|
| `/login`, `/register`, `/verify-email`, `/forgot-password` | Autentikasi |
| `/dashboard` | Dashboard |
| `/transactions` | Daftar transaksi |
| `/transactions/new?type=income` atau `expense` | Form tambah |
| `/transactions/:id`, `/transactions/:id/edit` | Detail dan ubah |
| `/reports` | Laporan |
| `/profile` | Profil bengkel dan logout |
| `/profile/categories` | Kelola kategori |

Navigasi bawah: Dashboard, Transaksi, Laporan, Profil.

Setiap halaman yang memuat data wajib punya kondisi **loading, kosong, error (dengan tombol coba lagi), dan berisi data**.

## 6. Kebutuhan nonfungsional

- Halaman utama tampil kurang dari 3 detik pada koneksi 4G normal.
- Tetap lancar dengan 10.000 transaksi per bengkel.
- Area sentuh minimal 48x48 dp dan tampilan tidak rusak pada ukuran font 200%.
- Pendapatan dan pengeluaran tidak dibedakan dengan warna saja; sertakan ikon atau label.
- Pesan error memakai bahasa Indonesia yang mudah dipahami, tanpa detail teknis.

## 7. Desain database (Supabase/PostgreSQL)

Relasi: `auth.users` 1-1 `workshops` 1-N `categories` 1-N `transactions`.

SQL berikut adalah **acuan resmi skema**. Saat implementasi, salin menjadi migrasi pertama di `supabase/migrations/`. Setelah itu, setiap perubahan dibuat sebagai migrasi baru dan bagian ini ikut diperbarui.

```sql
-- ===== Schema dan tipe =====
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create type public.transaction_type as enum ('income', 'expense');
create type public.payment_method as enum ('cash', 'transfer', 'qris', 'other');

-- ===== Bengkel =====
create table public.workshops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 100),
  address text check (char_length(address) <= 300),
  phone text check (char_length(phone) <= 20),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Satu-satunya sumber jawaban "bengkel milik siapa" untuk semua policy.
create function private.my_workshop_id()
returns uuid
language sql stable security invoker set search_path = ''
as $$
  select id from public.workshops where owner_id = (select auth.uid())
$$;
revoke all on function private.my_workshop_id() from public;
grant execute on function private.my_workshop_id() to authenticated;

-- ===== Kategori =====
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  workshop_id uuid not null default private.my_workshop_id()
    references public.workshops (id) on delete cascade,
  type public.transaction_type not null,
  name text not null check (char_length(btrim(name)) between 1 and 50),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workshop_id, type)
);
create unique index categories_unique_name
  on public.categories (workshop_id, type, lower(btrim(name)));

-- ===== Transaksi =====
create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  workshop_id uuid not null default private.my_workshop_id()
    references public.workshops (id) on delete cascade,
  category_id uuid not null,
  type public.transaction_type not null,
  amount bigint not null check (amount between 1 and 999999999999),
  transaction_date date not null,
  payment_method public.payment_method not null default 'cash',
  note text check (char_length(note) <= 500),
  receipt_path text
    check (receipt_path like workshop_id::text || '/' || id::text || '/%'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  -- Menjamin kategori milik bengkel yang sama dan tipenya sama.
  -- Jangan diganti ON DELETE RESTRICT: itu menggagalkan hapus akun.
  foreign key (category_id, workshop_id, type)
    references public.categories (id, workshop_id, type)
);
create index transactions_list_idx
  on public.transactions (workshop_id, transaction_date desc, created_at desc, id desc)
  where deleted_at is null;
create index transactions_category_idx
  on public.transactions (category_id, workshop_id, type);

-- ===== updated_at otomatis =====
create function private.set_updated_at()
returns trigger
language plpgsql set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end
$$;
create trigger workshops_updated_at before update on public.workshops
  for each row execute function private.set_updated_at();
create trigger categories_updated_at before update on public.categories
  for each row execute function private.set_updated_at();
create trigger transactions_updated_at before update on public.transactions
  for each row execute function private.set_updated_at();

-- ===== Bengkel dan kategori bawaan setelah verifikasi email =====
create function private.handle_new_user()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  new_workshop_id uuid;
begin
  if new.email_confirmed_at is null then
    return new;
  end if;

  insert into public.workshops (owner_id, name)
  values (
    new.id,
    coalesce(
      nullif(left(btrim(new.raw_user_meta_data ->> 'workshop_name'), 100), ''),
      'Bengkel Saya'
    )
  )
  on conflict (owner_id) do nothing
  returning id into new_workshop_id;

  if new_workshop_id is null then
    return new;
  end if;

  insert into public.categories (workshop_id, type, name) values
    (new_workshop_id, 'income', 'Jasa Servis'),
    (new_workshop_id, 'income', 'Penjualan Sparepart'),
    (new_workshop_id, 'income', 'Pendapatan Lain'),
    (new_workshop_id, 'expense', 'Pembelian Sparepart'),
    (new_workshop_id, 'expense', 'Gaji Karyawan'),
    (new_workshop_id, 'expense', 'Listrik & Air'),
    (new_workshop_id, 'expense', 'Sewa Tempat'),
    (new_workshop_id, 'expense', 'Peralatan'),
    (new_workshop_id, 'expense', 'Pengeluaran Lain');
  return new;
end
$$;
revoke all on function private.handle_new_user() from public, anon, authenticated;
create trigger on_auth_user_created
  after insert or update of email_confirmed_at on auth.users
  for each row
  when (new.email_confirmed_at is not null)
  execute function private.handle_new_user();

-- ===== Hak akses: tutup semua, lalu buka yang perlu =====
revoke all on public.workshops, public.categories, public.transactions
  from anon, authenticated;

grant select on public.workshops, public.categories, public.transactions
  to authenticated;
grant update (name, address, phone) on public.workshops to authenticated;
grant insert (type, name), update (name, is_active)
  on public.categories to authenticated;
grant insert (category_id, type, amount, transaction_date, payment_method, note)
  on public.transactions to authenticated;
grant update (category_id, type, amount, transaction_date, payment_method, note,
  receipt_path, deleted_at)
  on public.transactions to authenticated;

-- ===== Row Level Security =====
alter table public.workshops enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;

create policy workshops_select on public.workshops for select to authenticated
  using (owner_id = (select auth.uid()));
create policy workshops_update on public.workshops for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

create policy categories_select on public.categories for select to authenticated
  using (workshop_id = (select private.my_workshop_id()));
create policy categories_insert on public.categories for insert to authenticated
  with check (workshop_id = (select private.my_workshop_id()));
create policy categories_update on public.categories for update to authenticated
  using (workshop_id = (select private.my_workshop_id()))
  with check (workshop_id = (select private.my_workshop_id()));

-- Jangan menambah "deleted_at is null" pada policy select: soft delete akan
-- ditolak RLS. Penyaringan data terhapus dilakukan di query.
create policy transactions_select on public.transactions for select to authenticated
  using (workshop_id = (select private.my_workshop_id()));
create policy transactions_insert on public.transactions for insert to authenticated
  with check (workshop_id = (select private.my_workshop_id()));
create policy transactions_update on public.transactions for update to authenticated
  using (workshop_id = (select private.my_workshop_id()))
  with check (workshop_id = (select private.my_workshop_id()));

-- ===== Fungsi laporan (tetap tunduk pada RLS) =====
create function public.get_summary(p_start date, p_end date)
returns table (total_income bigint, total_expense bigint)
language sql stable security invoker set search_path = ''
as $$
  select
    coalesce(sum(amount) filter (where type = 'income'), 0)::bigint,
    coalesce(sum(amount) filter (where type = 'expense'), 0)::bigint
  from public.transactions
  where deleted_at is null and transaction_date between p_start and p_end
$$;

create function public.get_category_totals(p_start date, p_end date)
returns table (
  category_id uuid, category_name text, type public.transaction_type, total bigint
)
language sql stable security invoker set search_path = ''
as $$
  select c.id, c.name, c.type, sum(t.amount)::bigint
  from public.transactions t
  join public.categories c on c.id = t.category_id
  where t.deleted_at is null and t.transaction_date between p_start and p_end
  group by c.id, c.name, c.type
  order by c.type, sum(t.amount) desc
$$;

create function public.get_monthly_totals(p_start date, p_end date)
returns table (month date, total_income bigint, total_expense bigint)
language sql stable security invoker set search_path = ''
as $$
  select
    m.month_start::date,
    coalesce(sum(t.amount) filter (where t.type = 'income'), 0)::bigint,
    coalesce(sum(t.amount) filter (where t.type = 'expense'), 0)::bigint
  from generate_series(
    date_trunc('month', p_start::timestamp),
    date_trunc('month', p_end::timestamp),
    interval '1 month'
  ) as m(month_start)
  left join public.transactions t
    on t.deleted_at is null
    and t.transaction_date between p_start and p_end
    and t.transaction_date >= m.month_start::date
    and t.transaction_date < (m.month_start + interval '1 month')::date
  group by m.month_start
  order by m.month_start
$$;

revoke all on function public.get_summary(date, date),
  public.get_category_totals(date, date),
  public.get_monthly_totals(date, date) from public, anon;
grant execute on function public.get_summary(date, date),
  public.get_category_totals(date, date),
  public.get_monthly_totals(date, date) to authenticated;

-- ===== Storage foto nota =====
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('receipts', 'receipts', false, 5242880,
  array['image/jpeg', 'image/png', 'image/webp']);

create policy receipts_select on storage.objects for select to authenticated
  using (bucket_id = 'receipts'
    and (storage.foldername(name))[1] = (select private.my_workshop_id())::text);
create policy receipts_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'receipts'
    and (storage.foldername(name))[1] = (select private.my_workshop_id())::text);
create policy receipts_delete on storage.objects for delete to authenticated
  using (bucket_id = 'receipts'
    and (storage.foldername(name))[1] = (select private.my_workshop_id())::text);
```

Catatan desain:

- `workshop_id` diisi otomatis oleh database. Aplikasi tidak punya hak mengirimnya saat insert.
- Path foto: `{workshop_id}/{transaction_id}/{timestamp}.{ext}`. Urutannya: simpan transaksi, upload foto, lalu isi `receipt_path`.
- Mengganti foto: upload yang baru, perbarui `receipt_path`, lalu hapus yang lama. Soft delete transaksi tidak menghapus foto agar bisa diurungkan.
- Aturan "tanggal tidak boleh lebih dari hari ini" dan "kategori harus aktif" divalidasi di aplikasi, bukan di database.

## 8. Keamanan

| Risiko | Penanganan |
|---|---|
| Melihat data bengkel lain | RLS di semua tabel, `anon` tanpa akses |
| Memalsukan pemilik data | `workshop_id` dari database, hak akses per kolom |
| Kategori milik bengkel lain dipakai | Foreign key gabungan |
| Data hilang karena salah hapus | Soft delete, aplikasi tidak punya hak `DELETE` |
| Foto nota bocor | Bucket private, signed URL maksimal 60 detik |
| Kunci rahasia bocor | Hanya publishable key di aplikasi |
| Formula berbahaya di CSV | Nilai teks disanitasi saat ekspor |

Risiko yang diterima di versi 1: sesi login disimpan dengan mekanisme bawaan `supabase_flutter`, di penyimpanan privat aplikasi tanpa enkripsi tambahan.

Pengaturan dashboard Supabase: konfirmasi email aktif, password minimal 8 karakter, template email konfirmasi dan reset menampilkan kode `{{ .Token }}`, rate limit aktif.

## 9. Tahapan pengerjaan

Kerjakan berurutan. Satu tahap selesai dan disetujui sebelum lanjut.

- [x] **0.** Struktur folder
- [ ] **1.** Fondasi: tema, router, error, konfigurasi Supabase, formatter
- [ ] **2.** Migrasi database dan pengujian RLS
- [ ] **3.** Autentikasi dan profil bengkel
- [ ] **4.** Kategori
- [ ] **5.** Transaksi, lalu foto nota
- [ ] **6.** Laporan dan ekspor
- [ ] **7.** Dashboard
- [ ] **8.** Persiapan rilis

### Daftar periksa rilis

- [ ] Ganti `com.example.sparetrack` dengan application ID sendiri
- [ ] Tambahkan izin `INTERNET` di `android/app/src/main/AndroidManifest.xml`
- [ ] Buat release signing; saat ini masih memakai debug key
- [ ] Atur `android:allowBackup="false"`
- [ ] Pasang SMTP sendiri di Supabase
- [ ] Siapkan dan uji cara backup database
- [ ] Jika masuk Play Store: kebijakan privasi dan fitur hapus akun (tambahkan ke PRD dulu)

## 10. Ide untuk nanti

Tidak dikerjakan sebelum dipindahkan ke bagian 4: stok sparepart, akun karyawan, nota pelanggan, utang piutang, mode offline.
