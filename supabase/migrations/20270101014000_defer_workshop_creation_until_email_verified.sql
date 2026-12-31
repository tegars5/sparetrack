-- Keputusan D-018 (AP-08 Pilihan A / Opsi 2):
-- Bengkel dan 9 kategori bawaan hanya dibuat setelah email pengguna terverifikasi
-- (email_confirmed_at IS NOT NULL). Migrasi ini menggantikan fungsi dan trigger
-- dari 20270101013000_initial_schema.sql tanpa mengubah migrasi awal tersebut.

create or replace function private.handle_new_user()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  new_workshop_id uuid;
begin
  -- Pertahanan berlapis jika fungsi dipanggil saat email belum terverifikasi.
  if new.email_confirmed_at is null then
    return new;
  end if;

  -- Idempoten: jika bengkel untuk owner_id sudah ada, tidak membuat duplikat
  -- dan tidak mengulang insert 9 kategori bawaan.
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

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
  after insert or update of email_confirmed_at on auth.users
  for each row
  when (new.email_confirmed_at is not null)
  execute function private.handle_new_user();
