-- ============================================================================
-- SpareTrack — Database Security, RLS, & Trigger D-018 Test Suite (T-205)
-- ============================================================================
-- TUJUAN:
--   Membuktikan secara otomatis pada PostgreSQL/Supabase bahwa:
--   - Trigger D-018 hanya membuat 1 workshop + 9 kategori bawaan setelah
--     email_confirmed_at IS NOT NULL, dan bersifat idempoten.
--   - Akun belum terverifikasi dan role anon tidak dapat mengakses data.
--   - RLS mengisolasi penuh dua bengkel (User A vs User B) pada workshops,
--     categories, transactions, RPC laporan, dan storage.objects.
--   - Grant per kolom, FK gabungan, unique index kategori, CHECK receipt_path,
--     dan soft delete / undo bekerja sesuai PRD.md v1.2 §7 & §8.
--
-- KEAMANAN EKSEKUSI:
--   Seluruh skrip berjalan di dalam transaksi terisolasi (BEGIN ... ROLLBACK)
--   sehingga TIDAK ADA data uji yang tersimpan permanen di database.
--   HANYA jalankan pada environment development/test atas persetujuan pemilik.
-- ============================================================================

begin;

do $$
declare
  v_user_a uuid := '11111111-1111-4111-8111-111111111111';
  v_user_b uuid := '22222222-2222-4222-8222-222222222222';
  v_user_c uuid := '33333333-3333-4333-8333-333333333333';

  v_workshop_a uuid;
  v_workshop_b uuid;
  v_cat_a_income uuid;
  v_cat_a_expense uuid;
  v_cat_b_income uuid;
  v_trx_a1 uuid;
  v_trx_a2 uuid;
  v_trx_b1 uuid;

  v_count int;
  v_rows int;
  v_income bigint;
  v_expense bigint;
  v_months int;
  v_empty_month_income bigint;
  v_empty_month_expense bigint;
  v_denied boolean;
  v_expected_cats text[] := array[
    'expense:Gaji Karyawan',
    'expense:Listrik & Air',
    'expense:Pembelian Sparepart',
    'expense:Pengeluaran Lain',
    'expense:Peralatan',
    'expense:Sewa Tempat',
    'income:Jasa Servis',
    'income:Pendapatan Lain',
    'income:Penjualan Sparepart'
  ];
  v_actual_cats text[];
begin
  -- ==========================================================================
  -- TC-01: Signup sebelum email terverifikasi (D-018)
  -- ==========================================================================
  insert into auth.users (
    id, instance_id, aud, role, email, raw_user_meta_data,
    created_at, updated_at, email_confirmed_at
  ) values (
    v_user_a, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'rls-user-a@example.invalid', '{"workshop_name": "Bengkel A"}'::jsonb,
    now(), now(), null
  );

  select count(*) into v_count from public.workshops where owner_id = v_user_a;
  if v_count <> 0 then
    raise exception 'FAIL [TC-01]: Expected 0 workshops for unverified User A, got %', v_count;
  end if;

  select count(*) into v_count
  from public.categories c
  join public.workshops w on w.id = c.workshop_id
  where w.owner_id = v_user_a;
  if v_count <> 0 then
    raise exception 'FAIL [TC-01]: Expected 0 categories for unverified User A, got %', v_count;
  end if;
  raise notice 'PASS [TC-01]: Unverified signup creates 0 workshops and 0 categories.';

  -- ==========================================================================
  -- TC-02: Verifikasi email memicu pembuatan tepat 1 workshop + 9 kategori PRD
  -- ==========================================================================
  update auth.users
  set email_confirmed_at = now()
  where id = v_user_a;

  select count(*), min(id::text)::uuid into v_count, v_workshop_a
  from public.workshops
  where owner_id = v_user_a and name = 'Bengkel A';
  if v_count <> 1 or v_workshop_a is null then
    raise exception 'FAIL [TC-02]: Expected 1 workshop for verified User A, got %', v_count;
  end if;

  select array_agg(type::text || ':' || name order by type::text, name)
  into v_actual_cats
  from public.categories
  where workshop_id = v_workshop_a;

  if v_actual_cats is distinct from v_expected_cats then
    raise exception 'FAIL [TC-02]: Default categories mismatch. Actual=%', v_actual_cats;
  end if;
  raise notice 'PASS [TC-02]: Email verification created 1 workshop and 9 exact PRD default categories.';

  -- ==========================================================================
  -- TC-03: Idempotensi trigger D-018 saat email_confirmed_at di-update ulang
  -- ==========================================================================
  update auth.users
  set email_confirmed_at = now() + interval '1 minute'
  where id = v_user_a;

  select count(*) into v_count from public.workshops where owner_id = v_user_a;
  if v_count <> 1 then
    raise exception 'FAIL [TC-03]: Workshop duplicated after re-update, count=%', v_count;
  end if;

  select count(*) into v_count from public.categories where workshop_id = v_workshop_a;
  if v_count <> 9 then
    raise exception 'FAIL [TC-03]: Categories duplicated after re-update, count=%', v_count;
  end if;
  raise notice 'PASS [TC-03]: Trigger D-018 is idempotent on repeated email_confirmed_at update.';

  -- ==========================================================================
  -- TC-04: Insert user yang sudah terverifikasi (pre-confirmed) — User B
  -- ==========================================================================
  insert into auth.users (
    id, instance_id, aud, role, email, raw_user_meta_data,
    created_at, updated_at, email_confirmed_at
  ) values (
    v_user_b, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'rls-user-b@example.invalid', '{"workshop_name": "Bengkel B"}'::jsonb,
    now(), now(), now()
  );

  select count(*), min(id::text)::uuid into v_count, v_workshop_b
  from public.workshops
  where owner_id = v_user_b and name = 'Bengkel B';
  if v_count <> 1 or v_workshop_b is null then
    raise exception 'FAIL [TC-04]: Expected 1 workshop for pre-confirmed User B, got %', v_count;
  end if;

  select count(*) into v_count from public.categories where workshop_id = v_workshop_b;
  if v_count <> 9 then
    raise exception 'FAIL [TC-04]: Expected 9 categories for User B, got %', v_count;
  end if;
  raise notice 'PASS [TC-04]: Pre-confirmed insert created 1 workshop and 9 default categories.';

  -- Ambil ID kategori untuk pengujian berikutnya.
  select id into v_cat_a_income from public.categories
    where workshop_id = v_workshop_a and type = 'income' and name = 'Jasa Servis';
  select id into v_cat_a_expense from public.categories
    where workshop_id = v_workshop_a and type = 'expense' and name = 'Gaji Karyawan';
  select id into v_cat_b_income from public.categories
    where workshop_id = v_workshop_b and type = 'income' and name = 'Jasa Servis';

  -- ==========================================================================
  -- TC-05: Akun belum terverifikasi (User C) tidak bisa akses atau buat workshop
  -- ==========================================================================
  insert into auth.users (
    id, instance_id, aud, role, email, raw_user_meta_data,
    created_at, updated_at, email_confirmed_at
  ) values (
    v_user_c, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'rls-user-c@example.invalid', '{"workshop_name": "Bengkel C"}'::jsonb,
    now(), now(), null
  );

  perform set_config('request.jwt.claim.sub', v_user_c::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_user_c, 'role', 'authenticated')::text, true);
  set local role authenticated;

  if private.my_workshop_id() is not null then
    raise exception 'FAIL [TC-05]: Unverified User C must have NULL my_workshop_id()';
  end if;

  select count(*) into v_count from public.workshops;
  if v_count <> 0 then
    raise exception 'FAIL [TC-05]: Unverified User C saw % workshops', v_count;
  end if;

  v_denied := false;
  begin
    insert into public.workshops (owner_id, name) values (v_user_c, 'Bypass');
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-05]: Unverified User C was allowed to INSERT into workshops';
  end if;

  v_denied := false;
  begin
    insert into public.categories (type, name) values ('income', 'Bypass Cat');
  exception when others then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-05]: Unverified User C was allowed to INSERT into categories';
  end if;

  reset role;
  raise notice 'PASS [TC-05]: Unverified user has NULL workshop and cannot read or insert data.';

  -- ==========================================================================
  -- TC-06: Role anon tidak memiliki akses ke tabel maupun RPC laporan
  -- ==========================================================================
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claim.role', 'anon', true);
  perform set_config('request.jwt.claims', '{"role":"anon"}'::text, true);
  set local role anon;

  v_denied := false;
  begin
    perform * from public.workshops;
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-06]: anon could SELECT public.workshops';
  end if;

  v_denied := false;
  begin
    perform * from public.categories;
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-06]: anon could SELECT public.categories';
  end if;

  v_denied := false;
  begin
    perform * from public.transactions;
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-06]: anon could SELECT public.transactions';
  end if;

  v_denied := false;
  begin
    perform * from public.get_summary('2026-12-01', '2026-12-31');
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-06]: anon could EXECUTE public.get_summary';
  end if;

  reset role;
  raise notice 'PASS [TC-06]: anon has zero access to tables and report RPCs.';

  -- ==========================================================================
  -- Siapkan data transaksi sebagai User A dan User B (melalui role authenticated)
  -- ==========================================================================
  perform set_config('request.jwt.claim.sub', v_user_a::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_user_a, 'role', 'authenticated')::text, true);
  set local role authenticated;

  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_a_income, 'income', 150000, '2026-12-10', 'cash', 'Servis A1')
  returning id into v_trx_a1;

  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_a_expense, 'expense', 50000, '2026-12-12', 'transfer', 'Gaji A2')
  returning id into v_trx_a2;

  reset role;

  perform set_config('request.jwt.claim.sub', v_user_b::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_user_b, 'role', 'authenticated')::text, true);
  set local role authenticated;

  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_b_income, 'income', 999000, '2026-12-15', 'qris', 'Servis B1')
  returning id into v_trx_b1;

  reset role;

  -- ==========================================================================
  -- TC-07: Isolasi dua bengkel (User A tidak bisa SELECT/UPDATE data User B)
  -- ==========================================================================
  perform set_config('request.jwt.claim.sub', v_user_a::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_user_a, 'role', 'authenticated')::text, true);
  set local role authenticated;

  select count(*) into v_count from public.workshops;
  if v_count <> 1 then
    raise exception 'FAIL [TC-07]: User A saw % workshops (expected 1)', v_count;
  end if;

  select count(*) into v_count from public.categories;
  if v_count <> 9 then
    raise exception 'FAIL [TC-07]: User A saw % categories (expected 9)', v_count;
  end if;

  select count(*) into v_count from public.transactions;
  if v_count <> 2 then
    raise exception 'FAIL [TC-07]: User A saw % transactions (expected 2)', v_count;
  end if;

  update public.workshops set name = 'Hacked B' where id = v_workshop_b;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then
    raise exception 'FAIL [TC-07]: User A updated Workshop B (% rows)', v_rows;
  end if;

  update public.categories set name = 'Hacked Cat B' where id = v_cat_b_income;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then
    raise exception 'FAIL [TC-07]: User A updated Category B (% rows)', v_rows;
  end if;

  update public.transactions set amount = 1 where id = v_trx_b1;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then
    raise exception 'FAIL [TC-07]: User A updated Transaction B (% rows)', v_rows;
  end if;
  raise notice 'PASS [TC-07]: Cross-workshop SELECT and UPDATE strictly isolated.';

  -- ==========================================================================
  -- TC-08: FK gabungan menolak kategori bengkel lain & salah tipe kategori
  -- ==========================================================================
  v_denied := false;
  begin
    insert into public.transactions (category_id, type, amount, transaction_date)
    values (v_cat_b_income, 'income', 10000, '2026-12-16');
  exception when foreign_key_violation then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-08]: User A inserted transaction using Workshop B category';
  end if;

  v_denied := false;
  begin
    insert into public.transactions (category_id, type, amount, transaction_date)
    values (v_cat_a_expense, 'income', 10000, '2026-12-16');
  exception when foreign_key_violation then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-08]: Mismatched category type (expense cat on income trx) was allowed';
  end if;
  raise notice 'PASS [TC-08]: Composite FK rejected cross-workshop category and type mismatch.';

  -- ==========================================================================
  -- TC-09: Grant per kolom menolak spoofing workshop_id dan menolak DELETE
  -- ==========================================================================
  v_denied := false;
  begin
    insert into public.transactions (workshop_id, category_id, type, amount, transaction_date)
    values (v_workshop_b, v_cat_a_income, 'income', 10000, '2026-12-16');
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-09]: Client was allowed to supply workshop_id on INSERT';
  end if;

  v_denied := false;
  begin
    delete from public.transactions where id = v_trx_a1;
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-09]: Client was allowed to DELETE from transactions';
  end if;

  v_denied := false;
  begin
    delete from public.categories where id = v_cat_a_income;
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-09]: Client was allowed to DELETE from categories';
  end if;
  raise notice 'PASS [TC-09]: Column-level grants blocked workshop_id spoofing and hard DELETE.';

  -- ==========================================================================
  -- TC-10: Unique index kategori (case-insensitive + trim)
  -- ==========================================================================
  v_denied := false;
  begin
    insert into public.categories (type, name) values ('income', '  jasa servis  ');
  exception when unique_violation then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-10]: Duplicate category name (case-insensitive) was allowed';
  end if;
  raise notice 'PASS [TC-10]: Duplicate case-insensitive category name rejected.';

  -- ==========================================================================
  -- TC-11: Soft delete & undo oleh pemilik
  -- ==========================================================================
  update public.transactions set deleted_at = now() where id = v_trx_a1;
  update public.transactions set deleted_at = null where id = v_trx_a1;
  -- Soft delete trx_a2 untuk menguji pengecualian di RPC laporan (TC-12).
  update public.transactions set deleted_at = now() where id = v_trx_a2;
  raise notice 'PASS [TC-11]: Soft delete and undo succeeded for owner.';

  -- ==========================================================================
  -- TC-12: RPC laporan tunduk RLS, kecualikan soft-delete, bulan kosong = 0
  -- ==========================================================================
  select total_income, total_expense into v_income, v_expense
  from public.get_summary('2026-12-01', '2026-12-31');
  if v_income <> 150000 or v_expense <> 0 then
    raise exception 'FAIL [TC-12]: get_summary mismatch (got income=%, expense=%, expected 150000/0)', v_income, v_expense;
  end if;

  select count(*) into v_count
  from public.get_category_totals('2026-12-01', '2026-12-31');
  if v_count <> 1 then
    raise exception 'FAIL [TC-12]: get_category_totals expected 1 active category row, got %', v_count;
  end if;

  select count(*) into v_months
  from public.get_monthly_totals('2026-11-01', '2026-12-31');
  if v_months <> 2 then
    raise exception 'FAIL [TC-12]: get_monthly_totals expected 2 months, got %', v_months;
  end if;

  select total_income, total_expense into v_empty_month_income, v_empty_month_expense
  from public.get_monthly_totals('2026-11-01', '2026-12-31')
  where month = '2026-11-01';
  if v_empty_month_income <> 0 or v_empty_month_expense <> 0 then
    raise exception 'FAIL [TC-12]: Empty month 2026-11 expected 0/0, got %/%', v_empty_month_income, v_empty_month_expense;
  end if;
  raise notice 'PASS [TC-12]: Report RPCs enforce RLS, exclude soft-deleted rows, and return 0 for empty months.';

  -- ==========================================================================
  -- TC-13: CHECK constraint pada receipt_path
  -- ==========================================================================
  v_denied := false;
  begin
    update public.transactions
    set receipt_path = v_workshop_b::text || '/' || v_trx_a1::text || '/nota.jpg'
    where id = v_trx_a1;
  exception when check_violation then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-13]: Invalid receipt_path prefix was allowed';
  end if;

  update public.transactions
  set receipt_path = v_workshop_a::text || '/' || v_trx_a1::text || '/1700000000.jpg'
  where id = v_trx_a1;
  raise notice 'PASS [TC-13]: receipt_path CHECK enforced workshop/transaction prefix.';

  -- ==========================================================================
  -- TC-14: Storage RLS policies (bucket receipts) — isolasi lintas-bengkel
  -- ==========================================================================
  insert into storage.objects (bucket_id, name)
  values ('receipts', v_workshop_a::text || '/' || v_trx_a1::text || '/1700000000.jpg');

  v_denied := false;
  begin
    insert into storage.objects (bucket_id, name)
    values ('receipts', v_workshop_b::text || '/' || v_trx_b1::text || '/hack.jpg');
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-14]: User A inserted storage object into Workshop B folder';
  end if;

  delete from storage.objects
  where bucket_id = 'receipts'
    and name = v_workshop_a::text || '/' || v_trx_a1::text || '/1700000000.jpg';

  reset role;
  raise notice 'PASS [TC-14]: Storage RLS policies enforced workshop-scoped access.';
  raise notice 'ALL 14 DATABASE SECURITY & RLS TESTS PASSED (ROLLING BACK TRANSACTION).';
end
$$;

rollback;
