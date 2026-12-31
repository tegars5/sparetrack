# SpareTrack — Panduan Setup & Verifikasi Supabase Auth (`T-204`)

- **Project target (dev):** `sparetrack` (`zyfaedunwiwrlszwezdg`, region `ap-southeast-1`, `D-012`)
- **Sumber kebutuhan:** `PRD.md` v1.2 §4.1 (`AUTH-1`–`AUTH-4`), §8 (`PRD.md:429`), dan `docs/DECISIONS.md` (`D-018`)
- **Sifat dokumen:** Panduan dan checklist pemeriksaan manual di **Supabase Dashboard**. Dokumen ini **tidak** memuat secret, password, SMTP credential, atau API key.

> [!IMPORTANT]
> Pengaturan di bawah ini dikonfigurasi langsung oleh pemilik project di Supabase Dashboard karena tidak dapat diverifikasi secara read-only melalui Supabase MCP.

---

## 1. Konfirmasi Email (`Confirm email = ON`)

- **Lokasi Dashboard:** `Authentication` → `Sign In / Providers` → `Email`
- **Pengaturan wajib:**
  - **Enable Email provider:** `ON`
  - **Confirm email:** **`ON`** (wajib sesuai `PRD.md:429` dan `AUTH-2`)
  - **Provider di luar MVP (Google, Phone, dll.):** pastikan **`OFF`** sesuai batasan `PRD.md` §3.
- **Alasan keamanan:** Mencegah akun belum terverifikasi memperoleh JWT session `authenticated`. Bekerja berlapis bersama keputusan `D-018` (trigger `on_auth_user_created` hanya membuat workshop + 9 kategori setelah `email_confirmed_at IS NOT NULL`).

---

## 2. Panjang Minimum Password (`Minimum password length = 8`)

- **Lokasi Dashboard:** `Authentication` → `Sign In / Providers` → `Email` (bagian *Password Settings*)
- **Pengaturan wajib:**
  - **Minimum password length:** **`8`** (sesuai `AUTH-1` `PRD.md:53` dan `PRD.md:429`).
- **Catatan:** Validasi 8 karakter tetap diterapkan di aplikasi Flutter untuk UX, namun batas server di Supabase Auth wajib aktif sebagai penegakan di sisi backend.

---

## 3. Template Email OTP (`{{ .Token }}`)

- **Lokasi Dashboard:** `Authentication` → `Emails` → `Templates`
- **Pengaturan wajib:** Dua template berikut **wajib menampilkan `{{ .Token }}`** (kode OTP numerik), bukan hanya magic link (`{{ .ConfirmationURL }}`), karena `AUTH-2` dan `AUTH-4` memakai input kode OTP di dalam aplikasi Android.

### 3.1 Template `Confirm signup` (`AUTH-2`)
- **Subject (contoh):** `Kode Verifikasi Email SpareTrack`
- **Body (contoh minimal):**
  ```html
  <h2>Verifikasi Email SpareTrack</h2>
  <p>Masukkan kode verifikasi berikut di aplikasi SpareTrack untuk mengaktifkan akun bengkel Anda:</p>
  <p style="font-size: 24px; font-weight: bold; letter-spacing: 4px;">{{ .Token }}</p>
  <p>Jika Anda tidak merasa mendaftar di SpareTrack, abaikan email ini.</p>
  ```

### 3.2 Template `Reset password` (`AUTH-4`)
- **Subject (contoh):** `Kode Reset Password SpareTrack`
- **Body (contoh minimal):**
  ```html
  <h2>Reset Password SpareTrack</h2>
  <p>Masukkan kode berikut di aplikasi SpareTrack untuk membuat password baru:</p>
  <p style="font-size: 24px; font-weight: bold; letter-spacing: 4px;">{{ .Token }}</p>
  <p>Jika Anda tidak meminta reset password, abaikan email ini.</p>
  ```

- **Catatan nilai aktual (dikonfirmasi pemilik, 2027-01-01, acuan `PRD-Q01` & Fase 3 `T-304`):**
  - **OTP Length:** **`8` digit**
  - **Email OTP Expiration:** **`3600` detik (1 jam)**

---

## 4. Rate Limit & Pengaturan Keamanan Auth

- **Lokasi Dashboard:** `Authentication` → `Rate Limits` dan `Authentication` → `Settings`
- **Pengaturan yang diperiksa:**
  - **Rate limits aktif** (jangan dinonaktifkan / jangan diisi `0`):
    - Rate limit pengiriman email (*Rate limit for sending emails*).
    - Rate limit verifikasi token/OTP (*Token verifications*).
    - Rate limit signup / sign-in.
  - **SMTP pada tahap dev:** SMTP bawaan Supabase cukup untuk development, namun memiliki batas kirim rendah (hemat pengujian OTP). Pengaturan **SMTP sendiri** dilakukan pada Fase 8 (`T-804`, `OQ-11`).
  - **Jangan aktifkan** fitur di luar MVP (anonymous sign-ins, phone auth, OAuth Google).

---

## 5. Langkah Verifikasi Setiap Pengaturan

Lakukan pemeriksaan berurutan berikut di Dashboard Supabase project `sparetrack` (`zyfaedunwiwrlszwezdg`):

1. **Cek Email Provider & Confirm email:**
   - Buka `Authentication` → `Sign In / Providers` → `Email`.
   - Pastikan *Enable Email provider* = `ON`, *Confirm email* = `ON`, dan *Minimum password length* = `8`.
2. **Cek Provider lain:**
   - Pastikan Google, Phone, dan Anonymous sign-in berstatus `OFF`.
3. **Cek Template Email:**
   - Buka `Authentication` → `Emails` → `Templates`.
   - Buka `Confirm signup` → pastikan memuat `{{ .Token }}`, klik **Save**.
   - Buka `Reset password` → pastikan memuat `{{ .Token }}`, klik **Save**.
4. **Cek Rate Limit:**
   - Buka `Authentication` → `Rate Limits`.
   - Pastikan seluruh batas pengiriman email, verifikasi OTP, dan autentikasi dalam kondisi aktif (nilai positif).
5. **Uji Pengiriman OTP (dilakukan oleh pemilik saat siap):**
   - Lakukan 1 uji pendaftaran memakai alamat email milik pemilik (pada tahap uji Auth / `T-304` atau uji manual terkendali).
   - Pastikan email masuk menampilkan **kode OTP (`{{ .Token }}`)** dengan jelas, bukan hanya tautan.
   - Pastikan sebelum OTP dimasukkan, user **tidak** dapat login (`email_not_confirmed`) dan belum ada baris baru di `public.workshops` (`D-018`).

---

## 6. Bukti / Screenshot yang Perlu Disiapkan

Simpan bukti verifikasi secara lokal (atau laporkan hasil konfirmasi per item di chat):
1. Screenshot halaman `Authentication` → `Sign In / Providers` → `Email` (menampilkan `Confirm email = ON` dan `Minimum password length = 8`).
2. Screenshot template `Confirm signup` yang memperlihatkan `{{ .Token }}`.
3. Screenshot template `Reset password` yang memperlihatkan `{{ .Token }}`.
4. Screenshot halaman `Authentication` → `Rate Limits` yang memperlihatkan batas aktif.
5. (Saat uji OTP dilakukan) Screenshot email OTP yang diterima dengan alamat email & kode OTP **disensor**.

> [!CAUTION]
> **Jangan pernah commit screenshot** yang memuat alamat email pribadi, kode OTP, token, API key, atau kredensial ke repository Git (`CLAUDE.md` §6, `.claude/rules/04-security.md`).

---

## 7. Status Konfirmasi & Kriteria Penerimaan `T-204`

### 7.1 Konfigurasi Dashboard — Dikonfirmasi Pemilik (`2027-01-01`)

| # | Kriteria Penerimaan | Status | Nilai Aktual (Konfirmasi Pemilik) |
|---|---|---|---|
| 1 | Email Provider aktif & `Confirm email` = `ON` pada project dev `zyfaedunwiwrlszwezdg` | `[x]` Dikonfirmasi pemilik | Email Provider: `ON`, Confirm Email: `ON` |
| 2 | `Minimum password length` = `8` karakter | `[x]` Dikonfirmasi pemilik | `8` karakter |
| 3 | Template `Confirm signup` menampilkan `{{ .Token }}` | `[x]` Dikonfirmasi pemilik | Menggunakan `{{ .Token }}` |
| 4 | Template `Reset password` menampilkan `{{ .Token }}` | `[x]` Dikonfirmasi pemilik | Menggunakan `{{ .Token }}` |
| 5 | Rate limit Auth aktif | `[x]` Dikonfirmasi pemilik | Aktif |
| 6 | Provider di luar MVP (Google, Phone, Anonymous) berstatus `OFF` | `[x]` Dikonfirmasi pemilik | `OFF` |
| 7 | Panjang & masa berlaku OTP dicatat untuk acuan Fase 3 (`PRD-Q01`) | `[x]` Dikonfirmasi pemilik | OTP Length: **`8` digit**, Expiration: **`3600` detik (1 jam)** |

### 7.2 Verifikasi Runtime yang Belum Dijalankan (Dipisahkan dari Konfirmasi Konfigurasi)

- **Uji pengiriman email OTP nyata (signup & reset password):** **Belum dijalankan (`NOT VERIFIED`)** — belum ada akun uji yang dibuat di `auth.users`. Pengujian pengiriman & verifikasi OTP end-to-end akan dijalankan pada Fase 3 (`T-304`, `T-306`, `T-308`).
- **Bukti screenshot Dashboard / email OTP:** Tidak disimpan di repository Git (sesuai kebijakan keamanan §6).
