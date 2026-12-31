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

-- ===== Bengkel dan kategori bawaan saat daftar =====
create function private.handle_new_user()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  new_workshop_id uuid;
begin
  insert into public.workshops (owner_id, name)
  values (
    new.id,
    coalesce(
      nullif(left(btrim(new.raw_user_meta_data ->> 'workshop_name'), 100), ''),
      'Bengkel Saya'
    )
  )
  returning id into new_workshop_id;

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
revoke all on function private.handle_new_user() from public;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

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
