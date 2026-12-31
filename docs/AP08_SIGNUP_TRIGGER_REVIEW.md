# SpareTrack — Technical Security Review: AP-08 (Signup Trigger & Email OTP)

- **Tanggal review:** 2027-01-01
- **Status:** Review & rekomendasi (menunggu keputusan pemilik sebelum `T-203`)
- **Sumber bukti yang diperiksa:** `PRD.md` v1.1 (§4.1, §7 baris 170–405, §8 baris 415–429), `supabase/migrations/20270101013000_initial_schema.sql`, `docs/DATABASE.md`, `lib/core/services/supabase_providers.dart`, `lib/core/router/app_router.dart`
- **Batasan:** Belum ada migrasi yang diterapkan ke Supabase; pengaturan Dashboard Auth project dev `sparetrack` (`zyfaedunwiwrlszwezdg`) berstatus `NOT VERIFIED` sampai `T-204`.

---

## 1. Alur signup Supabase Auth dan email OTP

Sesuai `PRD.md` §4.1 (`AUTH-1`, `AUTH-2`) dan §8 (`PRD.md:429`, *Confirm email aktif* + template `{{ .Token }}`):

1. Aplikasi memanggil `supabase.auth.signUp(email, password, data: {'workshop_name': ...})`.
2. Supabase Auth membuat baris baru di `auth.users` dengan `email_confirmed_at = NULL`, mengirim email berisi kode OTP (`{{ .Token }}`), dan mengembalikan respons **`user != null`, `session = null`**.
3. Pengguna memasukkan kode OTP di layar `/verify-email`, lalu aplikasi memanggil `supabase.auth.verifyOTP(type: OtpType.signup, email: email, token: otp)`.
4. Jika OTP valid, Supabase Auth memperbarui `auth.users.email_confirmed_at = now()` dan menerbitkan JWT session (`access_token` + `refresh_token`, role `authenticated`).
5. **Kasus ulang signup (*retry*):** Jika email yang belum terverifikasi dipakai lagi di `signUp()`, Supabase Auth tidak membuat baris kedua di `auth.users` melainkan mengirim ulang OTP (perilaku persis pada project dev `NOT VERIFIED` hingga diuji di `T-204`).

---

## 2. Kapan record masuk ke `auth.users`

Record masuk ke `auth.users` **segera pada langkah `signUp()`** (sebelum OTP dimasukkan/diverifikasi), dengan kolom `email_confirmed_at = NULL`.

---

## 3. Kapan trigger `on_auth_user_created` dijalankan

Berdasarkan SQL baseline (`PRD.md:290-291`, `supabase/migrations/20270101013000_initial_schema.sql:121-122`):

```sql
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();
```

Trigger ini berjalan **langsung saat `INSERT` ke `auth.users`** di dalam transaksi `signUp()` — **sebelum** email diverifikasi. Konsekuensinya, 1 baris `public.workshops` dan 9 baris `public.categories` langsung dibuat begitu seseorang memanggil `signUp()`.

---

## 4. Apakah user yang belum terverifikasi bisa memperoleh session?

- **Saat pengaturan Dashboard "Confirm email" AKTIF (wajib sesuai `PRD.md:429`):**
  - `signUp()` mengembalikan `session = null`.
  - `signInWithPassword()` ditolak oleh Supabase Auth (`email_not_confirmed`) dan tidak menerbitkan session.
  - **Hasil:** User **tidak** memperoleh JWT session `authenticated`.
- **Saat pengaturan Dashboard "Confirm email" MATI (salah konfigurasi / lupa diaktifkan):**
  - `signUp()` dan `signInWithPassword()` **langsung menerbitkan JWT session `authenticated`** meskipun `email_confirmed_at IS NULL`.
  - Karena pengaturan Dashboard project dev belum diverifikasi (`NOT VERIFIED`), risiko salah konfigurasi ini harus diperhitungkan.

---

## 5. Apakah user yang belum terverifikasi bisa mengakses data workshop melalui API?

- **Jika Confirm email AKTIF:** **Tidak bisa.** Tanpa JWT session, request ke PostgREST/Storage menggunakan role `anon`. Skema PRD mencabut seluruh hak `anon` pada `public.workshops`, `public.categories`, `public.transactions` (`PRD.md:295-296`), pada 3 fungsi laporan (`PRD.md:382-384`), dan seluruh policy RLS hanya diberikan `to authenticated`.
- **Jika Confirm email MATI (misconfiguration):** **Ya, bisa.** User langsung mendapat JWT `authenticated` dengan `auth.uid() = user.id`, dan karena `public.workshops` + `public.categories` sudah dibuat oleh trigger `AFTER INSERT`, semua query/mutasi untuk bengkelnya sendiri akan langsung lolos RLS.

---

## 6. Apakah RLS saat ini sudah mencegah akses akun yang belum terverifikasi?

**TIDAK secara mandiri.**

Bukti pada SQL `PRD.md` §7:
- `private.my_workshop_id()` (`PRD.md:191-196`) hanya memeriksa `where owner_id = (select auth.uid())`.
- Policy `workshops_select` dan `workshops_update` (`PRD.md:313-316`) hanya memeriksa `owner_id = (select auth.uid())`.
- Tidak ada pengecekan `email_confirmed_at is not null` di level RLS maupun fungsi helper.

Artinya, pemblokiran akun belum terverifikasi pada desain saat ini bergantung pada:
1. Konfigurasi Dashboard Supabase (**Confirm email = ON**), dan
2. Guard klien Flutter (`AuthStatus.unverified` di `lib/core/services/supabase_providers.dart` & `lib/core/router/app_router.dart`), yang hanya proteksi UX dan **bukan** batas keamanan API (`docs/SECURITY.md:18`).

---

## 7. Dampak jika user tidak pernah menyelesaikan OTP

1. **Data yatim (*orphan rows*):** Setiap percobaan signup yang ditinggalkan menyisakan 1 baris `auth.users` (`email_confirmed_at IS NULL`), 1 baris `public.workshops`, dan 9 baris `public.categories` (total 10 baris di schema `public`). Tidak ada `transactions` atau file `storage.objects` karena user tidak memiliki session.
2. **Isolasi lintas-bengkel:** Tetap aman. Data yatim tidak bisa dibaca atau diubah oleh user lain.
3. **Risiko spam signup:** Bot atau user iseng dapat memicu `signUp()` berulang untuk membuat banyak baris `workshops`/`categories` kosong. Mitigasi utamanya adalah rate limit Auth di Supabase (`PRD.md:429`).
4. **Pembersihan:** Karena `workshops.owner_id` memakai `on delete cascade` ke `auth.users` dan `categories.workshop_id` memakai `on delete cascade` ke `workshops`, menghapus user belum terverifikasi di `auth.users` otomatis membersihkan seluruh baris yatimnya.

---

## 8. Perbandingan opsi dan rekomendasi desain

| Aspek | **Opsi 1: Pertahankan SQL PRD §7 apa adanya** (`AFTER INSERT`) | **Opsi 2 (Direkomendasikan untuk keamanan maksimal): Buat workshop saat email terverifikasi** (`AFTER INSERT OR UPDATE OF email_confirmed_at`, hanya jika `NEW.email_confirmed_at IS NOT NULL`) |
|---|---|---|
| **Orphan rows saat batal OTP** | Ya (1 workshop + 9 kategori per signup batal) | **Tidak ada (0 orphan rows di `public`)** |
| **Defense-in-depth jika Confirm email mati** | Tidak ada (user unverified langsung punya workshop & akses API) | **Ada**: `public.workshops` belum ada sehingga `private.my_workshop_id()` mengembalikan `NULL` dan seluruh akses tabel/storage/RPC terblokir di DB |
| **Dampak ke `PRD.md` & migrasi `T-202`** | Tidak mengubah `PRD.md` maupun `20270101013000_initial_schema.sql` | **Mengubah `PRD.md` §7** (butuh approval) dan memperbarui/menambah migrasi (karena `T-202` belum diterapkan ke DB) |
| **Idempotensi & edge case** | Sederhana (`INSERT` terjadi sekali) | Wajib memakai `ON CONFLICT (owner_id) DO NOTHING` dan cek `IF FOUND` sebelum insert 9 kategori agar aman jika `email_confirmed_at` di-update lebih dari sekali atau user dibuat admin dalam keadaan sudah confirmed |
| **Dampak ke tes `T-205`** | Insert `auth.users` tanpa `email_confirmed_at` langsung memicu pembuatan workshop | Tes `T-205` harus menyertakan `email_confirmed_at = now()` saat membuat user uji terverifikasi, **plus** menambah 1 test case khusus membuktikan user unverified (`email_confirmed_at IS NULL`) tidak mendapat workshop |

### Rekomendasi

- **Rekomendasi utama (paling aman untuk MVP SpareTrack): Opsi 2.**
  - Menutup dua risiko sekaligus (orphan rows **dan** celah defense-in-depth RLS jika Confirm email suatu saat keliru dikonfigurasi), dengan perubahan SQL yang sangat kecil dan terlokalisasi hanya pada fungsi `private.handle_new_user()` dan definisi trigger `on_auth_user_created`.
  - Karena migrasi `T-202` **belum diterapkan** ke database mana pun, perubahan ini masih bersih dan berisiko rendah jika disetujui sekarang sebelum `T-203`.
- **Alternatif yang tetap dapat diterima jika tidak ingin mengubah `PRD.md` §7: Opsi 1.**
  - Dapat dipilih jika Kakak memprioritaskan menjaga SQL `PRD.md` §7 tanpa perubahan apa pun, dengan syarat **wajib memverifikasi `Confirm email = ON` dan rate limit aktif di `T-204`** serta menerima keberadaan orphan rows untuk MVP.

---

## 9. Keputusan yang dibutuhkan dari pemilik

Mohon pilih salah satu sebelum saya menyentuh SQL atau memulai `T-203`:
- **Pilihan A (Opsi 2 — Direkomendasikan):** Ubah trigger `on_auth_user_created` agar hanya membuat workshop + 9 kategori bawaan ketika `email_confirmed_at IS NOT NULL` (idempoten). Saya akan memperbarui `PRD.md` §7, memperbarui migrasi (atau membuat migrasi revisi sesuai arahan), mencatat keputusan `AP-08` di `docs/DECISIONS.md`, lalu meminta review ulang sebelum `T-203`.
- **Pilihan B (Opsi 1):** Pertahankan SQL `PRD.md` §7 apa adanya (`AFTER INSERT`), catat persetujuan `AP-08` sebagai *accepted trade-off* di `docs/DECISIONS.md`, dan lanjut ke `T-203` + wajib verifikasi `Confirm email = ON` di `T-204`.
