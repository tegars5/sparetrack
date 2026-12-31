-- ============================================================================
-- SpareTrack — Database Security, RLS, & Trigger D-018 Test Suite (T-205)
-- ============================================================================
-- TUJUAN:
--   Menguji secara otomatis pada PostgreSQL 17 (Supabase dev) bahwa:
--   - Trigger D-018 hanya membuat 1 workshop + 9 kategori bawaan setelah
--     email_confirmed_at IS NOT NULL, dan bersifat idempoten.
--   - Akun belum terverifikasi dan role anon tidak dapat mengakses data/RPC.
--   - RLS mengisolasi penuh dua bengkel (User A vs User B) pada workshops,
--     categories, transactions, RPC laporan, dan policy RLS storage.objects.
--   - Grant per kolom, composite FK, unique index kategori, CHECK receipt_path,
--     serta soft delete / undo bekerja sesuai PRD.md v1.2 §7–§8.
--
-- DESAIN TRANSAKSI & ROLE SWITCHING:
--   - Seluruh skrip berjalan dalam satu transaksi terisolasi (BEGIN ... ROLLBACK)
--     sehingga TIDAK ADA data uji yang tersimpan permanen.
--   - Perpindahan role (SET LOCAL ROLE / RESET ROLE) dan JWT claims dilakukan
--     pada level top-level SQL di antara blok DO $$ terpisah untuk menghindari
--     risiko plan caching PL/pgSQL lintas-role.
--   - Pengujian penolakan hanya menangkap SQLSTATE spesifik (tanpa WHEN OTHERS)
--     agar error tak terduga selalu menggagalkan seluruh suite.
--
-- BATASAN:
--   Skrip ini hanya menguji lapisan PostgreSQL (trigger, RLS, grant, constraint,
--   RPC, dan policy storage.objects). Skrip ini TIDAK menguji Supabase Auth HTTP
--   API (OTP 8 digit, masa berlaku 3600 detik, rate limit) maupun Supabase
--   Storage HTTP API (MIME, batas 5 MB, signed URL 60 detik).
-- ============================================================================

begin;

-- ============================================================================
-- BLOK 1 (role: postgres) — TC-01, TC-02, TC-03, TC-04 (Trigger D-018)
-- ============================================================================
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
  v_count int;
  v_actual_cats text[];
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
begin
  -- TC-01: Signup sebelum email terverifikasi (email_confirmed_at IS NULL)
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
  raise notice 'PASS [TC-01]: Unverified signup created 0 workshops and 0 categories.';

  -- TC-02: Verifikasi email memicu tepat 1 workshop + 9 kategori default PRD
  update auth.users set email_confirmed_at = now() where id = v_user_a;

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

  -- TC-03: Idempotensi trigger D-018 saat email_confirmed_at di-update ulang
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

  -- TC-04: Pre-confirmed insert (User B)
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

  -- Siapkan User C (unverified) untuk TC-05.
  insert into auth.users (
    id, instance_id, aud, role, email, raw_user_meta_data,
    created_at, updated_at, email_confirmed_at
  ) values (
    v_user_c, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'rls-user-c@example.invalid', '{"workshop_name": "Bengkel C"}'::jsonb,
    now(), now(), null
  );

  -- Simpan ID uji pada transaction-local GUC agar dapat dibaca blok berikutnya.
  select id into v_cat_a_income from public.categories
    where workshop_id = v_workshop_a and type = 'income' and name = 'Jasa Servis';
  select id into v_cat_a_expense from public.categories
    where workshop_id = v_workshop_a and type = 'expense' and name = 'Gaji Karyawan';
  select id into v_cat_b_income from public.categories
    where workshop_id = v_workshop_b and type = 'income' and name = 'Jasa Servis';

  perform set_config('app_test.workshop_a', v_workshop_a::text, true);
  perform set_config('app_test.workshop_b', v_workshop_b::text, true);
  perform set_config('app_test.cat_a_income', v_cat_a_income::text, true);
  perform set_config('app_test.cat_a_expense', v_cat_a_expense::text, true);
  perform set_config('app_test.cat_b_income', v_cat_b_income::text, true);
end
$$;

-- ============================================================================
-- BLOK 2 (role: authenticated sebagai User C unverified) — TC-05
-- ============================================================================
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"33333333-3333-4333-8333-333333333333","role":"authenticated"}', true);
set local role authenticated;

do $$
declare
  v_user_c uuid := '33333333-3333-4333-8333-333333333333';
  v_count int;
  v_denied boolean;
  v_sqlstate text;
begin
  if private.my_workshop_id() is not null then
    raise exception 'FAIL [TC-05]: Unverified User C must have NULL my_workshop_id()';
  end if;

  select count(*) into v_count from public.workshops;
  if v_count <> 0 then
    raise exception 'FAIL [TC-05]: Unverified User C saw % workshops', v_count;
  end if;

  select count(*) into v_count from public.categories;
  if v_count <> 0 then
    raise exception 'FAIL [TC-05]: Unverified User C saw % categories', v_count;
  end if;

  select count(*) into v_count from public.transactions;
  if v_count <> 0 then
    raise exception 'FAIL [TC-05]: Unverified User C saw % transactions', v_count;
  end if;

  -- Tidak boleh INSERT ke workshops (tidak ada GRANT INSERT -> SQLSTATE 42501).
  v_denied := false;
  begin
    insert into public.workshops (owner_id, name) values (v_user_c, 'Bypass');
  exception when insufficient_privilege then
    v_denied := true;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-05]: Unverified User C was allowed to INSERT into workshops';
  end if;

  -- Tidak boleh INSERT ke categories (default workshop_id = NULL -> 23502 atau RLS 42501).
  v_denied := false;
  begin
    insert into public.categories (type, name) values ('income', 'Bypass Cat');
  exception when not_null_violation or insufficient_privilege then
    v_denied := true;
    v_sqlstate := sqlstate;
  end;
  if not v_denied then
    raise exception 'FAIL [TC-05]: Unverified User C was allowed to INSERT into categories';
  end if;

  raise notice 'PASS [TC-05]: Unverified user blocked (my_workshop_id=NULL, categories insert SQLSTATE=%).', v_sqlstate;
end
$$;

reset role;

-- ============================================================================
-- BLOK 3 (role: anon) — TC-06 (Tabel, 3 RPC Laporan, dan Fungsi Private)
-- ============================================================================
select set_config('request.jwt.claim.sub', '', true);
select set_config('request.jwt.claim.role', 'anon', true);
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;

do $$
declare
  v_denied boolean;
begin
  v_denied := false;
  begin
    perform * from public.workshops;
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could SELECT public.workshops'; end if;

  v_denied := false;
  begin
    perform * from public.categories;
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could SELECT public.categories'; end if;

  v_denied := false;
  begin
    perform * from public.transactions;
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could SELECT public.transactions'; end if;

  v_denied := false;
  begin
    perform * from public.get_summary('2026-12-01', '2026-12-31');
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could EXECUTE public.get_summary'; end if;

  v_denied := false;
  begin
    perform * from public.get_category_totals('2026-12-01', '2026-12-31');
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could EXECUTE public.get_category_totals'; end if;

  v_denied := false;
  begin
    perform * from public.get_monthly_totals('2026-11-01', '2026-12-31');
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could EXECUTE public.get_monthly_totals'; end if;

  v_denied := false;
  begin
    perform private.my_workshop_id();
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-06]: anon could EXECUTE private.my_workshop_id'; end if;

  raise notice 'PASS [TC-06]: anon rejected (42501) on all tables, all 3 report RPCs, and private.my_workshop_id.';
end
$$;

reset role;

-- ============================================================================
-- BLOK 4 (role: authenticated sebagai User B) — Seed data User B & Storage B
-- ============================================================================
select set_config('request.jwt.claim.sub', '22222222-2222-4222-8222-222222222222', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;

do $$
declare
  v_workshop_b uuid := current_setting('app_test.workshop_b')::uuid;
  v_cat_b_income uuid := current_setting('app_test.cat_b_income')::uuid;
  v_trx_b1 uuid;
begin
  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_b_income, 'income', 999000, '2026-12-15', 'qris', 'Servis B1')
  returning id into v_trx_b1;

  insert into storage.objects (bucket_id, name)
  values ('receipts', v_workshop_b::text || '/' || v_trx_b1::text || '/nota_b.jpg');

  perform set_config('app_test.trx_b1', v_trx_b1::text, true);
end
$$;

reset role;

-- ============================================================================
-- BLOK 5 (role: authenticated sebagai User A) — TC-07 s.d. TC-14
-- ============================================================================
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;

do $$
declare
  v_workshop_a uuid := current_setting('app_test.workshop_a')::uuid;
  v_workshop_b uuid := current_setting('app_test.workshop_b')::uuid;
  v_cat_a_income uuid := current_setting('app_test.cat_a_income')::uuid;
  v_cat_a_expense uuid := current_setting('app_test.cat_a_expense')::uuid;
  v_cat_b_income uuid := current_setting('app_test.cat_b_income')::uuid;
  v_trx_b1 uuid := current_setting('app_test.trx_b1')::uuid;

  v_trx_a1 uuid;
  v_trx_a2 uuid;
  v_count int;
  v_rows int;
  v_deleted_at timestamptz;
  v_income bigint;
  v_expense bigint;
  v_cat_id uuid;
  v_cat_name text;
  v_cat_type public.transaction_type;
  v_cat_total bigint;
  v_months int;
  v_denied boolean;
  v_obj_a text;
  v_obj_b text;
begin
  -- Seed 2 transaksi milik User A.
  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_a_income, 'income', 150000, '2026-12-10', 'cash', 'Servis A1')
  returning id into v_trx_a1;

  insert into public.transactions (category_id, type, amount, transaction_date, payment_method, note)
  values (v_cat_a_expense, 'expense', 50000, '2026-12-12', 'transfer', 'Gaji A2')
  returning id into v_trx_a2;

  -- TC-07: Isolasi dua bengkel (SELECT & UPDATE lintas-bengkel)
  select count(*) into v_count from public.workshops;
  if v_count <> 1 then raise exception 'FAIL [TC-07]: User A saw % workshops (expected 1)', v_count; end if;

  select count(*) into v_count from public.categories;
  if v_count <> 9 then raise exception 'FAIL [TC-07]: User A saw % categories (expected 9)', v_count; end if;

  select count(*) into v_count from public.transactions;
  if v_count <> 2 then raise exception 'FAIL [TC-07]: User A saw % transactions (expected 2)', v_count; end if;

  update public.workshops set name = 'Hacked B' where id = v_workshop_b;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then raise exception 'FAIL [TC-07]: User A updated Workshop B (% rows)', v_rows; end if;

  update public.categories set name = 'Hacked Cat B' where id = v_cat_b_income;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then raise exception 'FAIL [TC-07]: User A updated Category B (% rows)', v_rows; end if;

  update public.transactions set amount = 1 where id = v_trx_b1;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then raise exception 'FAIL [TC-07]: User A updated Transaction B (% rows)', v_rows; end if;
  raise notice 'PASS [TC-07]: Cross-workshop SELECT and UPDATE strictly isolated.';

  -- TC-08: Composite FK menolak kategori bengkel lain & salah tipe kategori
  v_denied := false;
  begin
    insert into public.transactions (category_id, type, amount, transaction_date)
    values (v_cat_b_income, 'income', 10000, '2026-12-16');
  exception when foreign_key_violation then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-08]: Cross-workshop category allowed'; end if;

  v_denied := false;
  begin
    insert into public.transactions (category_id, type, amount, transaction_date)
    values (v_cat_a_expense, 'income', 10000, '2026-12-16');
  exception when foreign_key_violation then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-08]: Category type mismatch allowed'; end if;
  raise notice 'PASS [TC-08]: Composite FK rejected cross-workshop category and type mismatch.';

  -- TC-09: Grant per kolom menolak spoofing workshop_id dan hard DELETE
  v_denied := false;
  begin
    insert into public.transactions (workshop_id, category_id, type, amount, transaction_date)
    values (v_workshop_b, v_cat_a_income, 'income', 10000, '2026-12-16');
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-09]: Spoofed workshop_id INSERT allowed'; end if;

  v_denied := false;
  begin
    delete from public.transactions where id = v_trx_a1;
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-09]: Hard DELETE on transactions allowed'; end if;

  v_denied := false;
  begin
    delete from public.categories where id = v_cat_a_income;
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-09]: Hard DELETE on categories allowed'; end if;
  raise notice 'PASS [TC-09]: Column-level grants blocked workshop_id spoofing and hard DELETE.';

  -- TC-10: Unique index kategori (case-insensitive + trim)
  v_denied := false;
  begin
    insert into public.categories (type, name) values ('income', '  jasa servis  ');
  exception when unique_violation then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-10]: Duplicate case-insensitive category allowed'; end if;
  raise notice 'PASS [TC-10]: Duplicate case-insensitive category name rejected (23505).';

  -- TC-11: Soft delete & undo oleh pemilik (dengan verifikasi row_count & kolom)
  update public.transactions set deleted_at = now() where id = v_trx_a1;
  get diagnostics v_rows = row_count;
  select deleted_at into v_deleted_at from public.transactions where id = v_trx_a1;
  if v_rows <> 1 or v_deleted_at is null then
    raise exception 'FAIL [TC-11]: Soft delete failed (rows=%, deleted_at=%)', v_rows, v_deleted_at;
  end if;

  update public.transactions set deleted_at = null where id = v_trx_a1;
  get diagnostics v_rows = row_count;
  select deleted_at into v_deleted_at from public.transactions where id = v_trx_a1;
  if v_rows <> 1 or v_deleted_at is not null then
    raise exception 'FAIL [TC-11]: Undo soft delete failed (rows=%, deleted_at=%)', v_rows, v_deleted_at;
  end if;

  -- Soft delete trx_a2 untuk memverifikasi pengecualiannya di TC-12.
  update public.transactions set deleted_at = now() where id = v_trx_a2;
  get diagnostics v_rows = row_count;
  if v_rows <> 1 then raise exception 'FAIL [TC-11]: Soft delete trx_a2 failed'; end if;
  raise notice 'PASS [TC-11]: Soft delete and undo verified for owner.';

  -- TC-12: 3 RPC laporan (RLS, eksklusi soft-delete, bentuk kolom, bulan kosong = 0)
  select total_income, total_expense into v_income, v_expense
  from public.get_summary('2026-12-01', '2026-12-31');
  if v_income <> 150000 or v_expense <> 0 then
    raise exception 'FAIL [TC-12]: get_summary got %/% (expected 150000/0)', v_income, v_expense;
  end if;

  select count(*) into v_count
  from public.get_category_totals('2026-12-01', '2026-12-31');
  if v_count <> 1 then
    raise exception 'FAIL [TC-12]: get_category_totals row count=% (expected 1)', v_count;
  end if;

  select category_id, category_name, type, total
  into v_cat_id, v_cat_name, v_cat_type, v_cat_total
  from public.get_category_totals('2026-12-01', '2026-12-31');
  if v_cat_id <> v_cat_a_income or v_cat_name <> 'Jasa Servis'
     or v_cat_type <> 'income' or v_cat_total <> 150000 then
    raise exception 'FAIL [TC-12]: get_category_totals values mismatch (%, %, %, %)',
      v_cat_id, v_cat_name, v_cat_type, v_cat_total;
  end if;

  -- Rentang 3 bulan (Okt, Nov, Des 2026): Okt & Nov kosong -> 0/0, Des -> 150000/0.
  select count(*) into v_months
  from public.get_monthly_totals('2026-10-01', '2026-12-31');
  if v_months <> 3 then
    raise exception 'FAIL [TC-12]: get_monthly_totals expected 3 months, got %', v_months;
  end if;

  select total_income, total_expense into v_income, v_expense
  from public.get_monthly_totals('2026-10-01', '2026-12-31')
  where month = '2026-11-01';
  if v_income <> 0 or v_expense <> 0 then
    raise exception 'FAIL [TC-12]: Empty month 2026-11 got %/% (expected 0/0)', v_income, v_expense;
  end if;

  select total_income, total_expense into v_income, v_expense
  from public.get_monthly_totals('2026-10-01', '2026-12-31')
  where month = '2026-12-01';
  if v_income <> 150000 or v_expense <> 0 then
    raise exception 'FAIL [TC-12]: Active month 2026-12 got %/% (expected 150000/0)', v_income, v_expense;
  end if;
  raise notice 'PASS [TC-12]: All 3 report RPCs verified (RLS, soft-delete exclusion, empty months=0).';

  -- TC-13: CHECK constraint pada receipt_path
  v_denied := false;
  begin
    update public.transactions
    set receipt_path = v_workshop_b::text || '/' || v_trx_a1::text || '/nota.jpg'
    where id = v_trx_a1;
  exception when check_violation then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-13]: Invalid receipt_path prefix allowed'; end if;

  update public.transactions
  set receipt_path = v_workshop_a::text || '/' || v_trx_a1::text || '/1700000000.jpg'
  where id = v_trx_a1;
  get diagnostics v_rows = row_count;
  if v_rows <> 1 then raise exception 'FAIL [TC-13]: Valid receipt_path update failed'; end if;
  raise notice 'PASS [TC-13]: receipt_path CHECK enforced workshop/transaction prefix.';

  -- TC-14: Storage RLS policies pada storage.objects (SQL level saja, bukan HTTP Storage API)
  v_obj_a := v_workshop_a::text || '/' || v_trx_a1::text || '/1700000000.jpg';
  v_obj_b := v_workshop_b::text || '/' || v_trx_b1::text || '/nota_b.jpg';

  -- INSERT ke folder sendiri diizinkan.
  insert into storage.objects (bucket_id, name) values ('receipts', v_obj_a);

  -- SELECT hanya melihat objek bengkel sendiri (objek User B tidak terlihat).
  select count(*) into v_count
  from storage.objects
  where bucket_id = 'receipts' and name = v_obj_a;
  if v_count <> 1 then raise exception 'FAIL [TC-14]: User A could not SELECT own receipt object'; end if;

  select count(*) into v_count
  from storage.objects
  where bucket_id = 'receipts' and name = v_obj_b;
  if v_count <> 0 then raise exception 'FAIL [TC-14]: User A could SELECT Workshop B receipt object'; end if;

  -- INSERT ke folder bengkel B ditolak RLS (42501).
  v_denied := false;
  begin
    insert into storage.objects (bucket_id, name)
    values ('receipts', v_workshop_b::text || '/' || v_trx_b1::text || '/hack.jpg');
  exception when insufficient_privilege then v_denied := true;
  end;
  if not v_denied then raise exception 'FAIL [TC-14]: User A inserted storage object into Workshop B folder'; end if;

  -- DELETE objek bengkel B berdampak 0 baris.
  delete from storage.objects where bucket_id = 'receipts' and name = v_obj_b;
  get diagnostics v_rows = row_count;
  if v_rows <> 0 then raise exception 'FAIL [TC-14]: User A deleted Workshop B receipt object'; end if;

  -- DELETE objek sendiri berhasil (1 baris).
  delete from storage.objects where bucket_id = 'receipts' and name = v_obj_a;
  get diagnostics v_rows = row_count;
  if v_rows <> 1 then raise exception 'FAIL [TC-14]: User A could not delete own receipt object'; end if;

  raise notice 'PASS [TC-14]: Storage RLS policies (SELECT/INSERT/DELETE) enforced workshop isolation.';
  raise notice 'ALL 14 DATABASE SECURITY & RLS TESTS PASSED — EXECUTING ROLLBACK.';
end
$$;

reset role;

rollback;
