# SpareTrack — Laporan Audit Proyek

- **Tanggal audit:** 2027-01-01 (waktu lokal +07:00)
- **Lokasi yang diaudit:** `c:\development\Flutter\sparetrack` (working tree lokal)
- **Backend yang diaudit:** project Supabase `sparetrack` (ref `zyfaedunwiwrlszwezdg`, region `ap-southeast-1`), diperiksa read-only lewat Supabase MCP
- **Sifat audit:** read-only. Tidak ada kode aplikasi, dependency, konfigurasi, database, atau Git yang diubah. Satu-satunya file yang dibuat adalah laporan ini.
- **Istilah status:** `NOT FOUND` = dicari dan tidak ditemukan. `NOT VERIFIED` = tidak bisa dibuktikan dengan alat/akses yang tersedia.

> [!IMPORTANT]
> Project Supabase `sparetrack` **dibuat oleh agent pada sesi yang sama sebelum audit ini** (atas persetujuan "boleh lakukan" dari pemilik). Region `ap-southeast-1` dipilih oleh agent, bukan berdasarkan dokumen. Keputusan ini belum tercatat di `docs/DECISIONS.md` (lihat AP-05).

---

## 1. Executive summary

1. **Aplikasi belum diimplementasikan.** `lib/main.dart` masih berisi demo counter bawaan Flutter. Semua folder fitur di `lib/` hanya berisi `.gitkeep`. Tidak ada satu pun requirement PRD (AUTH, CAT, TRX, DSH, RPT) yang terbukti diimplementasikan.
2. **Folder lokal ini bukan repository Git.** `git` menjawab `fatal: not a git repository` di folder ini dan folder induknya. Karena itu aturan wajib di `CLAUDE.md` §6 dan `.claude/rules/09-git-workflow.md` (memeriksa `git status`, menjaga riwayat) **tidak bisa dipenuhi**. Hubungannya dengan repo publik `tegars5/sparetrack` yang disebut di `docs/REPOSITORY_AUDIT.md` berstatus NOT VERIFIED.
3. **Kondisi repository bertentangan dengan dokumentasi.** `pubspec.yaml` sudah memuat `flutter_riverpod`, `go_router`, `supabase_flutter`, dan 7 package lain, dan struktur folder Clean Architecture sudah dibuat. Padahal `docs/DECISIONS.md` (OQ-01–OQ-04), `docs/ARCHITECTURE.md`, `README.md`, dan `.claude/rules/01-architecture.md` menyatakan keputusan tersebut **belum disetujui**.
4. **Ada dokumen rujukan yang hilang.** `PRD.md` baris 6 merujuk `Rules.md`, tetapi file itu NOT FOUND.
5. **Backend Supabase masih kosong.** Tidak ada tabel, migrasi, schema `private`, enum, fungsi, trigger signup, atau bucket storage. Folder `supabase/` dan file migrasi lokal NOT FOUND. Supabase CLI tidak terpasang.
6. **Hasil pemeriksaan kualitas pada kode starter:** `dart format` lolos, `flutter analyze` "No issues found!", `flutter test` 1/1 lolos (tes counter). Hasil ini **bukan** bukti kebenaran fitur, karena kodenya masih starter.
7. **Skema SQL di PRD sudah matang dan konsisten** (RLS, hak akses per kolom, FK gabungan, soft delete, fungsi `SECURITY INVOKER`). Tetapi skema ini belum pernah diterapkan atau diuji, jadi semua klaim keamanannya berstatus *didefinisikan, belum diverifikasi*.

**Kesimpulan:** proyek ada di akhir Tahap 0 PRD. Tahap 1 (Fondasi) belum bisa dimulai dengan aman sebelum pemilik memutuskan konflik dokumen vs repository (§6) dan keputusan di §7, terutama AP-01 (Git), AP-02 (dependency/arsitektur), dan AP-03 (`Rules.md`).

---

## 2. Kondisi repository

### 2.1 Lokasi, Git, dan tooling

| Item | Kondisi aktual | Bukti |
|---|---|---|
| Lokasi | `c:\development\Flutter\sparetrack` | perintah `Get-Location` / workspace |
| Repository Git | **NOT FOUND**: bukan repo Git, tidak ada `.git` | `git rev-parse --show-toplevel` → `fatal: not a git repository (or any of the parent directories)` |
| Branch aktif | NOT FOUND (tidak ada Git) | sama |
| `git status` | Tidak bisa dijalankan | sama |
| Riwayat commit | NOT FOUND secara lokal. `docs/REPOSITORY_AUDIT.md:10` menyebut "2 commits" di GitHub `main`, tetapi ini NOT VERIFIED | `git log` gagal |
| Remote | NOT FOUND | `git remote -v` gagal |
| Git client | Terpasang (`git version 2.55.0.windows.5`) | `git --version` |
| Flutter / Dart | Flutter 3.47.4 stable, Dart 3.13.3 | `flutter --version --machine` |
| Supabase CLI | NOT FOUND (perintah `supabase` tidak dikenali) | output PowerShell `CommandNotFoundException` |

### 2.2 Struktur

- Platform yang ada: `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` (template `flutter create`).
- `lib/main.dart` (4.927 byte) adalah **satu-satunya file Dart di `lib/`**.
- `lib/core/{constants,errors,router,services,theme,utils,widgets}/`: hanya `.gitkeep`.
- `lib/features/{auth,categories,transactions,reports}/{data/{datasources,models,repositories},domain/{entities,repositories,usecases},presentation/{providers,screens,widgets}}/`: hanya `.gitkeep`.
- `lib/features/dashboard/presentation/{providers,screens,widgets}/`: hanya `.gitkeep`.
- `test/widget_test.dart` (tes counter) dan `test/features/{auth,categories,reports,transactions}/.gitkeep`.
- `supabase/`: **NOT FOUND**. File `*.sql`: **NOT FOUND**.
- `.claude/`: hanya `rules/` (12 file). `.claude/settings*.json` / commands: NOT FOUND.

### 2.3 `pubspec.yaml` dan `pubspec.lock`

| Package | Constraint (`pubspec.yaml`) | Versi terkunci (`pubspec.lock`) | Disebut di dokumen sebagai disetujui? |
|---|---|---|---|
| supabase_flutter | ^2.18.6 (baris 37) | 2.18.6 | Supabase disetujui (D-003). Package klien tidak disebut secara eksplisit |
| flutter_riverpod | ^3.5.0 (baris 38) | 3.5.0 | **Tidak**, OQ-01 Open |
| go_router | ^18.2.1 (baris 39) | 18.2.1 | **Tidak**, OQ-02 Open |
| fl_chart | ^1.3.2 (baris 40) | 1.3.2 | Tidak tercatat |
| intl | ^0.20.3 (baris 41) | 0.20.3 | Tidak tercatat |
| image_picker | ^1.2.4 (baris 42) | 1.2.4 | Tidak tercatat (relevan untuk TRX-6) |
| file_picker | ^13.6.3 (baris 43) | 13.6.3 | Tidak tercatat. **Tidak ada requirement PRD yang jelas membutuhkannya** (impor CSV di luar scope, PRD:44) |
| csv | ^9.0.0 (baris 44) | 9.0.0 | Tidak tercatat (relevan untuk RPT-5) |
| pdf | ^3.14.0 (baris 45) | 3.14.0 | Tidak tercatat (relevan untuk RPT-4) |
| printing | ^6.0.0 (baris 46) | 6.0.0 | Tidak tercatat |
| cupertino_icons | ^1.0.8 | (direct main) | Template |
| flutter_lints (dev) | ^6.0.0 | (direct dev) | Template |

- SDK: `sdk: ^3.13.3` (`pubspec.yaml:22`). Lock: `dart >=3.13.3 <4.0.0`, `flutter >=3.47.0`. Ini sesuai dengan SDK yang terpasang.
- `description: "A new Flutter project."` (`pubspec.yaml:2`) masih teks template.
- **Belum ada satu pun package di atas yang di-import di kode** (satu-satunya import di `lib/main.dart` adalah `package:flutter/material.dart`).

### 2.4 Konfigurasi environment dan secret

| Item | Kondisi | Bukti |
|---|---|---|
| `.env` / file secret aplikasi | NOT FOUND | pencarian rekursif `*.env`, `.env*` |
| File `.env` yang ada | Hanya `ios/Flutter/ephemeral/flutter_native_integration.env` dan `macos/.../flutter_native_integration.env` (file generate Flutter, bukan secret aplikasi; isinya tidak dibuka) | sama |
| Pola `.env` di `.gitignore` | **NOT FOUND**. `.gitignore` tidak memuat `.env*`, `*.keystore`, `*.jks`, `key.properties`, `supabase/.temp` | `.gitignore` baris 1–48 |
| `android/local.properties` | Berisi key `sdk.dir`, `flutter.sdk` (path lokal, nilainya tidak ditampilkan) | dibaca nama key-nya saja |
| URL/Key Supabase di kode | NOT FOUND | `lib/main.dart` |
| Mekanisme config (`--dart-define`, dsb.) | NOT FOUND | — |

### 2.5 Konfigurasi Android

| Item | Kondisi aktual | Bukti | Status PRD |
|---|---|---|---|
| `applicationId` / `namespace` | `com.example.sparetrack` | `android/app/build.gradle.kts:8,19` | Checklist rilis PRD:447 (belum) |
| minSdk | `flutter.minSdkVersion` (default Flutter, nilai numerik NOT VERIFIED) | `build.gradle.kts:22` | OQ-05 Open |
| Release signing | Memakai debug key | `build.gradle.kts:36` | PRD:449 (belum) |
| Izin `INTERNET` di manifest main | **NOT FOUND** (hanya ada di `src/debug/AndroidManifest.xml:6`) | `src/main/AndroidManifest.xml` | PRD:448 (belum). **Build release tidak akan bisa mengakses Supabase** |
| `android:allowBackup` | Tidak diatur (default Android: true) | `src/main/AndroidManifest.xml:2-5` | PRD:450 (belum) |
| Izin kamera/galeri | NOT FOUND (belum dibutuhkan karena fitur belum ada) | — | — |
| Label aplikasi | `sparetrack` | `AndroidManifest.xml:3` | — |

### 2.6 Backend Supabase (read-only)

| Pemeriksaan | Hasil | Sumber |
|---|---|---|
| Status project | `ACTIVE_HEALTHY` saat dibuat | output `create_project` |
| Tabel di `public` dan `private` | 0 | `list_tables` → `{"tables":[]}` |
| Migrasi | 0 | `list_migrations` → `{"migrations":[]}` |
| Schema `private`, enum, fungsi public/private, trigger `on_auth_user_created`, bucket | semuanya 0 | `execute_sql` (SELECT hitungan dari katalog) |
| `auth.users` | 0 | sama |
| Security advisor | tidak ada lint (database kosong) | `get_advisors(security)` |
| Pengaturan Auth (konfirmasi email, password min 8, template `{{ .Token }}`, rate limit, SMTP) | **NOT VERIFIED** (tidak ada tool MCP read-only untuk konfigurasi Auth) | — |

---

## 3. Kondisi dokumentasi

### 3.1 Inventaris

| File | Peran | Catatan |
|---|---|---|
| `PRD.md` (457 baris, v1.0, 30 Des 2026) | Sumber utama kebutuhan dan skema SQL | Merujuk `Rules.md` yang NOT FOUND |
| `CLAUDE.md` | Instruksi agent, urutan otoritas, kebijakan approval | Tidak lagi merujuk `Rules.md`. Merujuk `.claude/rules/` dan `docs/` |
| `README.md` | Ringkasan proyek | Sudah spesifik proyek (bukan template lagi) |
| `.claude/rules/00`–`11` | Aturan engineering modular | Konsisten satu sama lain |
| `docs/ARCHITECTURE.md` | Arsitektur target | Menyatakan pilihan teknis belum disetujui |
| `docs/DATABASE.md` | Ringkasan skema dan aturan migrasi | Mengacu ke SQL PRD |
| `docs/DECISIONS.md` | D-001–D-007 disetujui, OQ-01–OQ-10 Open | Tidak sesuai dengan `pubspec.yaml` |
| `docs/SECURITY.md`, `docs/TESTING.md` | Persyaratan keamanan dan QA | Konsisten dengan PRD |
| `docs/IMPLEMENTATION_STATUS.md` | Status implementasi | **Usang**, berbasis GitHub publik, bukan working tree lokal |
| `docs/REPOSITORY_AUDIT.md` | Audit sebelumnya | **Usang**, berbasis GitHub publik |
| `docs/PRD_REVIEW.md` | 12 pertanyaan klarifikasi PRD (PRD-Q01–Q12) | Semua masih terbuka |
| `docs/DOCUMENTATION_CHANGELOG.md` | Riwayat paket dokumentasi | Klaimnya tidak bisa diverifikasi tanpa Git |

### 3.2 Aturan duplikat

Aturan yang sama ditulis ulang di beberapa tempat, tetapi **tidak saling bertentangan**: larangan service-role key (`CLAUDE.md` §6, `rules/04`, `docs/SECURITY.md`, `docs/ARCHITECTURE.md` §6), uji RLS dengan dua pengguna (`rules/03`, `rules/08`, `docs/SECURITY.md`, `docs/TESTING.md`, `docs/DATABASE.md`), dan empat kondisi UI (PRD §5, `rules/05`, `rules/06`, `docs/TESTING.md`). Risikonya rendah, tetapi ada potensi *drift* kalau salah satu nanti diubah. Ini juga bertentangan dengan `rules/11-documentation.md:10` ("Do not duplicate ... link to the source of truth").

### 3.3 Requirement yang belum jelas atau belum punya kriteria penerimaan terukur

| Requirement | Masalah | Lokasi |
|---|---|---|
| AUTH-2, AUTH-4 | Panjang OTP, masa berlaku, jeda kirim ulang, dan batas percobaan tidak ditentukan | PRD:56,58; PRD_REVIEW Q01 |
| AUTH-6 | Tidak ada kriteria penerimaan khusus (validasi format telepon, alamat opsional?) | PRD:60 |
| Signup | Kapan bengkel dibuat ketika konfirmasi email aktif (trigger berjalan saat signup, sebelum verifikasi) | PRD:57,66; PRD_REVIEW Q02 |
| CAT-1–CAT-4 | Urutan tampilan kategori dan kondisi kategori bawaan (bisa diubah namanya / dinonaktifkan?) tidak ditentukan | PRD:72-79 |
| TRX-2/TRX-3 | Tipe pencarian catatan (contains? case-insensitive?) dan kombinasi filter tidak ditentukan | PRD:87-88 |
| TRX-5 | Lama tombol "Urungkan" tersedia tidak ditentukan | PRD:90; PRD_REVIEW Q04 |
| TRX-6 | Kompresi/resize foto, dan perilaku saat foto diganti atau dihapus dari form, tidak dijelaskan | PRD:91,410-412 |
| DSH-2 | "6 bulan terakhir": apakah termasuk bulan berjalan? | PRD:115 |
| DSH-1 | "Bulan ini" mengikuti zona waktu perangkat; batasnya tidak diuraikan | PRD:28,114 |
| RPT-1 | Batas maksimum "rentang bebas" tidak ditentukan | PRD:126 |
| RPT-4/RPT-5 | Format PDF (ukuran kertas, nama file) dan CSV (delimiter, encoding/BOM, format tanggal dan angka) tidak ditentukan | PRD:129-130; PRD_REVIEW Q07–Q08 |
| Keamanan CSV | "Nilai teks disanitasi" tanpa aturan sanitasi yang spesifik | PRD:425 |
| Nonfungsional | "< 3 detik", "10.000 transaksi" belum punya metode pengukuran | PRD:156-157 |

---

## 4. Kondisi implementasi

### 4.1 Matriks status

**A. Sudah terbukti diimplementasikan**

| Item | Bukti |
|---|---|
| Skeleton proyek Flutter (multi-platform) | Struktur folder dan `.metadata` |
| Struktur folder fitur kosong (Tahap 0 PRD) | `.gitkeep` di `lib/core/*`, `lib/features/*` |
| Dependency dideklarasikan dan di-resolve | `pubspec.yaml:37-46`, `pubspec.lock` |
| Lint `flutter_lints` aktif | `analysis_options.yaml:10` |
| Project Supabase kosong sudah ada | `create_project`, `list_tables` |

**B. Baru didefinisikan di dokumentasi (belum ada kode atau database)**

Semua requirement fungsional AUTH-1–6, CAT-1–4, TRX-1–6, DSH-1–4, RPT-1–5. Rute PRD §5. Navigasi bawah. Empat kondisi UI. Skema SQL, RLS, grant, trigger, fungsi laporan, bucket `receipts` (PRD §7). Kontrol keamanan PRD §8. Strategi pengujian (`docs/TESTING.md`). Kebutuhan nonfungsional PRD §6.

**C. Belum diimplementasikan (sudah dicek tidak ada)**

| Area | Bukti ketiadaan |
|---|---|
| Inisialisasi Supabase (`Supabase.initialize`) | `lib/main.dart` tidak meng-import `supabase_flutter` |
| `ProviderScope` / state management | tidak ada import Riverpod |
| Router / auth guard | tidak ada import go_router. `home: MyHomePage` (`main.dart:33`) |
| Tema aplikasi, bahasa Indonesia, locale `id_ID` | tema demo `deepPurple` (`main.dart:31`), judul "Flutter Demo" |
| Error model / mapping pesan | `lib/core/errors/` hanya `.gitkeep` |
| Formatter Rupiah / validator | `lib/core/utils/` hanya `.gitkeep` |
| Migrasi database | `supabase/` NOT FOUND. `list_migrations` kosong |
| Tabel, RLS, policy, bucket di backend | `list_tables` kosong, hitungan katalog = 0 |
| Tes produk dan tes RLS | hanya `test/widget_test.dart` (counter) |
| CI | tidak ada `.github/` atau konfigurasi CI |
| Izin `INTERNET` release, application ID, signing, `allowBackup` | §2.5 |

**D. Belum dapat diverifikasi:** lihat §9.

### 4.2 Evaluasi teknis per area

| Area | Kondisi aktual | Penilaian |
|---|---|---|
| Arsitektur Flutter | Folder `data/domain/presentation` per fitur sudah dibuat tanpa kode | Struktur ini belum disetujui (OQ-04). Fitur `profile` (ARCHITECTURE.md:40) tidak punya folder. PRD menaruh profil di `features/auth` (PRD:60) |
| Struktur fitur | `dashboard` hanya punya `presentation/` | Masuk akal (dashboard memakai data transaksi/laporan), tetapi belum didokumentasikan |
| State management | `flutter_riverpod` 3.5.0 dideklarasikan, tidak dipakai | Konflik dengan OQ-01 |
| Routing | `go_router` 18.2.1 dideklarasikan, tidak dipakai | Konflik dengan OQ-02 |
| Supabase Auth | Tidak ada kode. Pengaturan dashboard NOT VERIFIED | Belum diimplementasikan |
| PostgreSQL | Skema hanya ada di PRD §7. DB kosong | Belum diimplementasikan |
| RLS | Didefinisikan untuk semua tabel dan storage di PRD | Belum diterapkan dan belum diuji |
| Storage | Bucket `receipts` private, 5 MB, MIME dibatasi (PRD) | Belum ada |
| Error handling | Tidak ada | Belum diimplementasikan |
| Validasi input | Constraint DB didefinisikan. Validasi klien belum ada | Belum diimplementasikan |
| Testing | 1 tes counter | Tidak mencakup requirement apa pun |
| Keamanan | Tidak ada secret di repo (sesuai pencarian). `.gitignore` belum melindungi `.env`/keystore | Risiko saat konfigurasi ditambahkan (R-06) |
| Performa | Index `transactions_list_idx` didefinisikan di PRD. Belum diukur | NOT VERIFIED |

### 4.3 Tinjauan statis skema SQL PRD (belum dieksekusi)

Ini hasil membaca SQL, **bukan** hasil eksekusi. Semua butir harus dibuktikan di Tahap 2.

| # | Temuan | Lokasi | Dampak | Rekomendasi |
|---|---|---|---|---|
| S-1 | Trigger `on_auth_user_created` berjalan saat baris `auth.users` dibuat, yaitu saat signup, **sebelum** email diverifikasi. Bengkel dan kategori dibuat juga untuk akun yang tidak pernah diverifikasi | PRD:247-277 | Data yatim untuk akun yang tidak terverifikasi. Selaras dengan PRD-Q02 | Putuskan apakah ini bisa diterima (AP-08) |
| S-2 | Validasi "kategori harus aktif" dan "tanggal ≤ hari ini" hanya ada di aplikasi. Pemanggilan API langsung bisa melewatinya | PRD:413 | Integritas bisnis (bukan kebocoran antar-tenant) | Keputusan PRD-Q05 / AP-09 |
| S-3 | Tidak ada grant `DELETE` dan tidak ada policy update di storage | PRD:286-296,388-397 | Sesuai desain soft delete. Mengganti foto harus memakai path baru (sesuai PRD:412) | Uji alur ganti foto |
| S-4 | Tidak ada mekanisme hapus akun dari klien | PRD:451 | Wajib jika rilis di Play Store | Sudah tercatat di checklist. Perlu keputusan sebelum rilis |
| S-5 | Pencarian catatan (TRX-3) tidak punya index pendukung | PRD:88,209-213 | Mungkin cukup pada 10.000 baris per bengkel. NOT VERIFIED | Ukur dulu sebelum menambah index |
| S-6 | Objek storage tidak terhapus saat akun dihapus (cascade hanya untuk tabel) | PRD:186-187; PRD_REVIEW Q09 | File yatim | Putuskan kebijakan pembersihan |

### 4.4 Hasil perintah verifikasi

| Perintah | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | `Formatted 2 files (0 changed)`, exit 0 |
| `flutter analyze --no-pub` | `No issues found! (ran in 43.3s)`, exit 0 |
| `flutter test --no-pub` | `Counter increments smoke test` → `+1: All tests passed!`, exit 0 (hanya tes counter template) |
| `flutter pub get` | **Tidak dijalankan** (bisa mengubah `pubspec.lock`) |
| `flutter build apk` / `flutter run` | **Tidak dijalankan** (di luar scope audit read-only, tidak ada perangkat yang diverifikasi) |

> [!NOTE]
> Hasil analyzer dan tes di atas hanya berlaku untuk kode starter. Hasil ini bukan bukti fitur, keamanan, atau RLS (`CLAUDE.md:91`).

---

## 5. Masalah dan risiko

| ID | Prioritas | Temuan | Bukti | Kondisi aktual | Dampak | Rekomendasi |
|---|---|---|---|---|---|---|
| R-01 | **P0** | Folder bukan repository Git | `git rev-parse` gagal | Tidak ada riwayat, branch, atau remote | Tidak ada rollback. Aturan Git di `CLAUDE.md` §6 tidak bisa diikuti. Perubahan tidak bisa ditinjau sebagai diff | AP-01: hubungkan ke repo `tegars5/sparetrack` atau `git init`, sebelum ada perubahan kode |
| R-02 | **P0** | Dependency dan arsitektur sudah dipilih tanpa approval yang tercatat | `pubspec.yaml:37-46` vs `DECISIONS.md:21-24`, `rules/01-architecture.md:4` | Riverpod, go_router, dll. dideklarasikan. OQ masih Open | Agent yang patuh aturan akan terblokir, atau malah melanggar aturan | AP-02: setujui (dan catat di DECISIONS) atau hapus |
| R-03 | **P0** | `Rules.md` dirujuk PRD tetapi tidak ada | `PRD.md:6` | NOT FOUND | Sumber "cara membangun" tidak jelas | AP-03 |
| R-04 | P1 | Dokumen status dan audit lama sudah usang | `IMPLEMENTATION_STATUS.md:4,13-15`, `REPOSITORY_AUDIT.md:3,11,13` | Menyebut pubspec hanya berisi `cupertino_icons` dan README masih template | Keputusan bisa diambil berdasarkan data yang salah | Perbarui setelah approval (jangan ditimpa saat audit) |
| R-05 | P1 | Build release tidak punya izin `INTERNET` | `android/app/src/main/AndroidManifest.xml` | Hanya ada di manifest debug | Aplikasi release gagal terhubung ke Supabase | Kerjakan di Tahap 1 atau 8 sesuai checklist PRD:448 |
| R-06 | P1 | `.gitignore` tidak melindungi file secret | `.gitignore:1-48` | Tidak ada pola `.env*`, `key.properties`, `*.jks`, `*.keystore` | Risiko secret ikut ter-commit begitu konfigurasi ditambahkan | Tambahkan pola tersebut sebelum membuat file config (AP-06) |
| R-07 | P1 | Backend kosong. Pengaturan Auth tidak diketahui | §2.6 | 0 objek | AUTH-2/AUTH-4 (OTP) bergantung pada template email `{{ .Token }}` dan SMTP | Konfigurasi dan verifikasi manual di Dashboard. SMTP bawaan Supabase punya batas kirim yang rendah (NOT VERIFIED untuk project ini) |
| R-08 | P1 | Tidak ada migrasi lokal dan Supabase CLI | `supabase/` NOT FOUND | — | Skema tidak bisa direproduksi atau diuji secara lokal | AP-07 |
| R-09 | P2 | Release signing memakai debug key, ID `com.example` | `build.gradle.kts:19,36` | — | Tidak bisa rilis ke Play Store | Tahap 8 |
| R-10 | P2 | `allowBackup` default aktif | `AndroidManifest.xml:2-5` | — | Token sesi bisa ikut backup perangkat (sesi disimpan tanpa enkripsi tambahan, PRD:429) | Tahap 8 sesuai PRD:450 |
| R-11 | P2 | `file_picker` tanpa requirement | `pubspec.yaml:43` | Tidak dipakai | Ukuran app bertambah, izin tambahan, potensi scope creep | Konfirmasi tujuannya atau hapus (AP-02) |
| R-12 | P2 | Folder platform non-Android masih ada | `ios/`, `web/`, dll. | PRD:25 hanya Android | Kebingungan, maintenance | Biarkan atau hapus (AP-10). Tidak mendesak |
| R-13 | P2 | Tes counter akan rusak begitu `main.dart` diganti | `test/widget_test.dart:16-28` | — | Gate `flutter test` akan gagal | Ganti saat Tahap 1 |
| R-14 | P3 | `pubspec.yaml` description masih template | `pubspec.yaml:2` | — | Kosmetik | Perbaiki saat Tahap 1 |
| R-15 | P3 | Aturan duplikat di banyak dokumen | §3.2 | — | Potensi drift | Konsolidasi bertahap |

---

## 6. Konflik antar dokumen (dan dokumen vs repository)

> [!WARNING]
> Konflik di bawah ini **tidak diselesaikan** oleh agent. Setiap konflik butuh keputusan pemilik.

| ID | Konflik | Sumber A | Sumber B | Pertanyaan untuk pemilik |
|---|---|---|---|---|
| K-01 | Rujukan `Rules.md` | `PRD.md:6` merujuk `Rules.md` | `CLAUDE.md`, `.claude/rules/`. File `Rules.md` NOT FOUND. `DOCUMENTATION_CHANGELOG.md:11` | Apakah `.claude/rules/` + `CLAUDE.md` menggantikan `Rules.md`? (mengubah PRD baris 6 butuh persetujuan) |
| K-02 | State management | `DECISIONS.md:21` OQ-01 Open, `ARCHITECTURE.md:20`, `README.md:28`, `rules/01:4`, `rules/06:3` | `pubspec.yaml:38` `flutter_riverpod` | Riverpod disetujui? |
| K-03 | Routing | `DECISIONS.md:22` OQ-02 Open | `pubspec.yaml:39` `go_router` | go_router disetujui? |
| K-04 | Struktur folder | `DECISIONS.md:24` OQ-04 Open, `ARCHITECTURE.md:46` "must be agreed" | `PRD.md:435` Tahap 0 "[x] Struktur folder". Folder Clean Architecture sudah ada | Struktur saat ini disetujui sebagai jawaban OQ-04? |
| K-05 | Modul profil | `ARCHITECTURE.md:40` `profile` sebagai fitur terpisah | `PRD.md:49,60` profil di `features/auth` (AUTH-6). Repo tidak punya `features/profile` | Profil di `auth` atau modul sendiri? |
| K-06 | Status implementasi | `IMPLEMENTATION_STATUS.md:13-15`, `REPOSITORY_AUDIT.md:11,13`: pubspec hanya `cupertino_icons`, README template | Repo lokal: 10 dependency tambahan, README spesifik proyek | Boleh perbarui kedua dokumen itu setelah audit disetujui? |
| K-07 | Basis audit lama | `REPOSITORY_AUDIT.md:3,10`: repo GitHub publik, branch `main`, 2 commit | Folder lokal tanpa Git | Folder ini salinan dari repo mana? Mana yang menjadi sumber kebenaran? |
| K-08 | Aturan anti-duplikasi | `rules/11-documentation.md:10` | Duplikasi di §3.2 | Perlu konsolidasi sekarang atau nanti? |

---

## 7. Keputusan yang membutuhkan approval

| ID | Keputusan | Opsi | Rekomendasi agent (bukan keputusan) | Blocking untuk |
|---|---|---|---|---|
| AP-01 | Version control | (a) clone/hubungkan ke `tegars5/sparetrack` lalu bandingkan isinya, (b) `git init` baru, (c) biarkan | (a) jika repo GitHub memang milik proyek ini, (b) jika tidak. Lakukan sebelum ada perubahan kode | Semua tahap |
| AP-02 | Dependency set (OQ-01, OQ-02, OQ-03) | Setujui semuanya / setujui sebagian / hapus | Putuskan per package dan catat di `DECISIONS.md`. Pertanyakan `file_picker` dan `printing` | Tahap 1 |
| AP-03 | Nasib `Rules.md` (K-01) | Ubah PRD:6 menjadi `CLAUDE.md` + `.claude/rules/` / sediakan `Rules.md` | Ubah rujukan PRD (perlu persetujuan karena PRD adalah baseline) | Kejelasan otoritas |
| AP-04 | Struktur folder dan modul profil (OQ-04, K-04, K-05) | Pertahankan struktur sekarang / sederhanakan | Pertahankan, profil masuk `auth` sesuai PRD, catat di DECISIONS | Tahap 1 |
| AP-05 | Project Supabase `sparetrack` (`ap-southeast-1`) sebagai environment apa? | Dev saja / dev + prod / ganti region | Catat di DECISIONS. Pisahkan dev dan prod sebelum rilis (OQ-09) | Tahap 2 |
| AP-06 | Mekanisme config URL/publishable key | `--dart-define(-from-file)` / file `.env` + package / hardcode publishable key | `--dart-define-from-file` dengan file yang di-ignore. Tidak perlu dependency baru | Tahap 1 |
| AP-07 | Tooling migrasi | Pasang Supabase CLI + folder `supabase/migrations/` / hanya MCP `apply_migration` | CLI + file migrasi lokal (sesuai PRD:162 dan `docs/DATABASE.md`) | Tahap 2 |
| AP-08 | Perilaku trigger signup sebelum verifikasi (S-1, PRD-Q02) | Terima / ubah | Terima untuk MVP dan dokumentasikan | Tahap 2–3 |
| AP-09 | Penegakan kategori aktif dan tanggal di DB (S-2, PRD-Q05) | App-only (sesuai PRD) / tambah trigger DB | Ikuti PRD (app-only) kecuali pemilik ingin lebih ketat | Tahap 2 |
| AP-10 | Folder platform non-Android | Biarkan / hapus | Biarkan (tidak berisiko, bisa diputuskan nanti) | Tidak blocking |
| AP-11 | Klarifikasi PRD-Q01–Q12 | Jawab per item | Jawab sebelum tahap fitur terkait | Tahap 3–7 |
| AP-12 | Perbarui `IMPLEMENTATION_STATUS.md` dan `REPOSITORY_AUDIT.md` | Perbarui / biarkan | Perbarui dengan data dari laporan ini | Tidak blocking |

---

## 8. Rekomendasi urutan pengerjaan

1. **Pemilik meninjau laporan ini** dan menjawab AP-01–AP-05.
2. **Amankan repository:** Git (AP-01), lalu tambah pola secret di `.gitignore` (R-06).
3. **Sinkronkan dokumentasi** dengan keputusan: `DECISIONS.md`, `IMPLEMENTATION_STATUS.md`, `REPOSITORY_AUDIT.md`, rujukan `Rules.md` (setelah approval).
4. **Tahap 1 – Fondasi** (PRD:436): config Supabase (AP-06), tema, router + guard, error model, formatter Rupiah/tanggal, izin `INTERNET`, ganti tes counter. Gate: format, analyze, test.
5. **Tahap 2 – Database:** salin SQL PRD §7 tanpa diubah menjadi migrasi pertama (AP-07), terapkan ke project dev, jalankan security advisor, uji RLS dengan 2 akun sesuai `docs/TESTING.md:48-56`. Konfigurasi Auth Dashboard (konfirmasi email, password min 8, template OTP, rate limit).
6. **Tahap 3–7** sesuai urutan PRD §9, masing-masing dengan bukti kriteria penerimaan.
7. **Tahap 8 – Rilis:** application ID, signing, `allowBackup`, SMTP, backup, dan hapus akun jika masuk Play Store.

---

## 9. Daftar hal yang belum dapat diverifikasi

| Item | Alasan |
|---|---|
| Riwayat commit, branch, perubahan yang belum di-commit | Folder bukan repo Git |
| Hubungan folder lokal dengan GitHub `tegars5/sparetrack` | Tidak ada remote. Repo GitHub tidak diperiksa dalam audit ini |
| Isi `Rules.md` | File NOT FOUND |
| Siapa yang menambahkan dependency dan struktur folder, dan apakah sudah disetujui | Tidak ada Git atau catatan keputusan |
| Kebenaran klaim `DOCUMENTATION_CHANGELOG.md` | Tidak ada riwayat Git |
| Pengaturan Supabase Auth (konfirmasi email, panjang password, template OTP, rate limit, SMTP) | Tidak ada tool MCP read-only untuk konfigurasi Auth |
| Apakah SQL PRD bisa dijalankan tanpa error di Supabase | Belum dieksekusi (dilarang pada fase audit) |
| Efektivitas RLS dan policy storage | Belum diterapkan dan belum diuji |
| Nilai numerik `minSdk`/`targetSdk` | Mengikuti default Flutter, build tidak dijalankan |
| Build release dan runtime di perangkat Android | Tidak dijalankan |
| Target performa (< 3 detik, 10.000 transaksi) | Belum ada implementasi yang bisa diukur |
| Kompatibilitas runtime antar dependency (selain resolusi versi) | Package belum dipakai di kode |
