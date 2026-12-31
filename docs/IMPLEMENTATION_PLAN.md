# SpareTrack — Implementation Plan

- **Versi rencana:** 0.2 (diperbarui berdasarkan `docs/IMPLEMENTATION_PLAN_REVIEW.md` dan keputusan 2027-01-01)
- **Tanggal:** 2027-01-01
- **Sumber kebutuhan:** `PRD.md` v1.0 (baseline), `CLAUDE.md`, `.claude/rules/*`, `docs/*`, dan temuan `docs/PROJECT_AUDIT_REPORT.md`
- **Status:** rencana saja. **Belum ada task yang dikerjakan.**

> [!IMPORTANT]
> Keputusan AP-01–AP-12 di audit **belum dijawab satu per satu** oleh pemilik. Rencana ini memakai **usulan default** yang ditandai `⟨usulan: AP-xx⟩`. Usulan itu **bukan keputusan**. Task yang bergantung pada keputusan terbuka berstatus **BLOCKED** sampai keputusannya disetujui dan dicatat di `docs/DECISIONS.md`.

---

## 0. Prinsip rencana

1. **Urutan mengikuti dependency** dan tahapan PRD §9 (PRD:431-443). Tidak ada tahap yang dimulai sebelum tahap sebelumnya disetujui (`CLAUDE.md` §5).
2. **Tidak ada fitur di luar PRD §4.** Semua task merujuk ID requirement PRD.
3. **Skema database disalin persis dari PRD §7.** Perubahan skema apa pun butuh approval dan migrasi baru.
4. **Tidak ada dependency baru tanpa approval.** Rencana ini dibuat agar **tidak menambah package pub.dev baru** selain yang sudah ada di `pubspec.yaml`. Pengecualian (SDK `flutter_localizations`, `integration_test`) dicatat sebagai AP-13 dan AP-17.
5. **Bukti sebelum klaim.** Setiap task baru selesai jika acceptance criteria-nya punya bukti (output perintah, hasil tes, screenshot/rekaman uji manual).
6. **Gate wajib setiap task kode** (`docs/TESTING.md:12-15`):
   `dart format --output=none --set-exit-if-changed .` → `flutter analyze` → `flutter test`.

### 0.1 Konvensi

| Hal | Konvensi |
|---|---|
| ID task | `T-<fase><nomor>`, contoh `T-104` |
| Branch Git ⟨usulan: AP-01⟩ | `main` (stabil) + satu branch per fase: `phase/<n>-<nama>` |
| Commit | Conventional Commits + ID task: `feat(auth): login screen [T-305]`. Satu task = satu commit fokus, kecuali dinyatakan lain. Commit **hanya** setelah gate lolos dan atas persetujuan pemilik (`CLAUDE.md` §6) |
| Merge / push | Tidak pernah tanpa izin eksplisit |
| Lokasi tes | Mengikuti struktur `lib/` di bawah `test/`, contoh `lib/core/utils/x.dart` → `test/core/utils/x_test.dart` |
| Fake vs mock | Tanpa library mock (tidak ada `mocktail`/`mockito` di deps). Pakai **fake buatan tangan** yang mengimplementasikan kontrak di `domain/repositories/` |
| Bahasa UI | Indonesia (PRD:27). Kode dan identifier dalam bahasa Inggris |

### 0.2 Usulan arsitektur (menunggu AP-02 dan AP-04)

| Lapisan | Isi | Folder (sudah ada) |
|---|---|---|
| Presentation | Screen, widget, provider Riverpod (`Notifier`/`AsyncNotifier`) | `features/*/presentation/` |
| Domain | Entity immutable + **kontrak repository (abstract class)** untuk fake di tes | `features/*/domain/{entities,repositories}` |
| Data | Datasource Supabase, model/DTO (mapping JSON), implementasi repository | `features/*/data/` |
| Core | Config, tema, router, error, formatter, widget bersama | `core/*` |

- **Use case dilewati** di MVP (rules/01: "Avoid premature abstraction"). Folder `domain/usecases/` dibiarkan kosong atau dihapus ⟨usulan: AP-04⟩.
- Profil bengkel (AUTH-6) ada di `features/auth` sesuai PRD:51,58 ⟨usulan: AP-04⟩.
- Tanpa code generation (tanpa `riverpod_generator`/`freezed`/`build_runner`) supaya tidak ada dependency baru ⟨usulan: AP-19⟩.
- State per pengguna diturunkan dari provider `currentUserId`, jadi otomatis dibuang saat logout atau ganti akun (PRD:65, rules/06:8).

---

## 1. Roadmap

```mermaid
flowchart LR
  P0["Fase 0: Tata kelola dan keputusan"] --> P1["Fase 1: Fondasi"]
  P1 --> P2["Fase 2: Database dan RLS"]
  P2 --> P3["Fase 3: Auth dan profil"]
  P3 --> P4["Fase 4: Kategori"]
  P4 --> P5["Fase 5: Transaksi dan foto nota"]
  P5 --> P6["Fase 6: Laporan dan ekspor"]
  P6 --> P7["Fase 7: Dashboard"]
  P7 --> P8["Fase 8: Persiapan rilis"]
```

| Fase | Tahap PRD | Tujuan | Task | Gate keluar |
|---|---|---|---|---|
| 0 | — (prasyarat audit) | Git, keputusan, dokumen sinkron | T-001 – T-004 | AP blocking disetujui, Git aktif |
| 1 | Tahap 1 | Fondasi aplikasi | T-101 – T-110 | Aplikasi jalan dengan router + guard + config, semua tes core lolos |
| 2 | Tahap 2 | Skema, RLS, storage terbukti aman | T-201 – T-206 | Tes RLS 2 akun lolos, advisor bersih |
| 3 | Tahap 3 | AUTH-1 – AUTH-6 | T-301 – T-308 | Kriteria PRD 4.1 terbukti |
| 4 | Tahap 4 | CAT-1 – CAT-4 | T-401 – T-403 | Kriteria PRD 4.2 terbukti |
| 5 | Tahap 5 | TRX-1 – TRX-6 | T-501 – T-507 | Kriteria PRD 4.3 terbukti |
| 6 | Tahap 6 | RPT-1 – RPT-5 | T-601 – T-606 | Kriteria PRD 4.5 terbukti |
| 7 | Tahap 7 | DSH-1 – DSH-4 | T-701 – T-703 | Kriteria PRD 4.4 terbukti |
| 8 | Tahap 8 | Checklist rilis + NFR | T-801 – T-808 | Checklist PRD:445-453 + NFR PRD §6 terbukti |

> [!NOTE]
> PRD §9 menaruh Laporan (6) **sebelum** Dashboard (7). Urutan ini dipertahankan karena dashboard memakai ulang RPC dan utilitas periode dari Fase 6.

### 1.1 Jalur kritis

`T-001 → T-002 → T-101 → T-102 → T-108 → T-202 → T-203 → T-205 → T-301 → T-302 → T-401 → T-501 → T-502 → T-505 → T-601 → T-604/T-605 → T-701 → T-702 → T-806`

---

## 2. Fase 0 — Tata kelola dan keputusan

### T-001 — Aktifkan version control
- **Tujuan:** menyelesaikan R-01 (folder bukan repo Git) sebelum ada perubahan kode apa pun.
- **Requirement:** `CLAUDE.md` §6, rules/09. Audit R-01, K-07.
- **File:** `.git/` (baru). Tidak ada file proyek yang diubah.
- **Dependency:** AP-01 disetujui.
- **Acceptance criteria:**
  - `git status` berjalan dan menampilkan branch aktif.
  - Jika opsi (a): perbedaan antara repo `tegars5/sparetrack` dan folder lokal **dilaporkan dulu** sebelum ada yang ditimpa. Tidak ada file lokal yang hilang.
  - Commit awal berisi kondisi saat ini apa adanya (baseline audit).
- **Tes:** tidak ada (bukan kode).
- **Risiko / mitigasi:** menimpa file lokal saat clone/pull → backup folder (zip) dulu, lalu clone ke folder terpisah dan bandingkan dengan `git diff --no-index`.
- **Verifikasi:** `git status`, `git log --oneline`, `git remote -v`.
- **Commit:** `chore: baseline repository snapshot [T-001]` (perlu izin. Push hanya jika diizinkan).

### T-002 — Catat keputusan dan perbarui rujukan
- **Tujuan:** menyelesaikan konflik K-01 – K-05 secara resmi.
- **Requirement:** `CLAUDE.md` §2-3, rules/11. Audit AP-02 – AP-05, AP-13 – AP-24.
- **File:** `docs/DECISIONS.md` (ubah: pindahkan OQ yang disetujui ke "Approved", beri tanggal), `PRD.md:6` (ubah rujukan `Rules.md`, **hanya jika AP-03 disetujui**, naikkan versi/tanggal PRD), `docs/ARCHITECTURE.md` §3-4.
- **Dependency:** T-001, jawaban pemilik.
- **Acceptance criteria:** setiap keputusan punya tanggal, opsi, dan hasil. Tidak ada OQ yang dipromosikan tanpa persetujuan tertulis. Isi PRD selain baris yang disetujui tidak berubah (dibuktikan dengan `git diff PRD.md`).
- **Tes:** tidak ada.
- **Risiko / mitigasi:** PRD berubah tanpa sengaja → diff ditinjau pemilik sebelum commit.
- **Verifikasi:** `git diff docs/ PRD.md`.
- **Commit:** `docs: record approved decisions [T-002]`.

### T-003 — Kuatkan `.gitignore`
- **Tujuan:** mencegah secret ter-commit (R-06).
- **Requirement:** PRD:424, `docs/SECURITY.md:24-29`, rules/04:3.
- **File:** `.gitignore` (tambah: `.env`, `.env.*`, `!*.example*`, `config/*.json` kecuali `*.example.json`, `android/key.properties`, `*.jks`, `*.keystore`, `supabase/.temp/`, `supabase/.branches/`).
- **Dependency:** T-001.
- **Acceptance criteria:** `git check-ignore` mengonfirmasi file uji `config/dev.json` dan `android/key.properties` di-ignore, sementara `config/dev.example.json` tidak.
- **Tes:** tidak ada.
- **Risiko / mitigasi:** pola terlalu luas ikut mengabaikan file penting → cek dengan `git status --ignored`.
- **Verifikasi:** `git check-ignore -v <path>`.
- **Commit:** `chore: ignore local secrets and signing files [T-003]`.

### T-004 — Sinkronkan dokumen status
- **Tujuan:** memperbaiki dokumen usang (R-04, K-06).
- **Requirement:** rules/11:8, rules/09:9.
- **File:** `docs/IMPLEMENTATION_STATUS.md` (ubah), `docs/REPOSITORY_AUDIT.md` (tambahkan catatan "superseded by PROJECT_AUDIT_REPORT", **jangan hapus isi lama**), `docs/DOCUMENTATION_CHANGELOG.md` (tambah entri).
- **Dependency:** T-002.
- **Acceptance criteria:** semua status mengutip bukti dari laporan audit. Tidak ada klaim "implemented".
- **Tes:** tidak ada.
- **Risiko / mitigasi:** tidak ada yang signifikan.
- **Verifikasi:** tinjauan diff.
- **Commit:** `docs: sync implementation status with audit [T-004]`.

---

## 3. Fase 1 — Fondasi (PRD Tahap 1: tema, router, error, konfigurasi Supabase, formatter)

### T-101 — Konfigurasi environment
- **Tujuan:** membaca URL Supabase + publishable key tanpa hardcode dan tanpa dependency baru.
- **Requirement:** PRD:424 (hanya publishable key), `docs/SECURITY.md:26-28`. ⟨usulan: AP-06 `--dart-define-from-file`⟩
- **File:** `lib/core/constants/app_config.dart` (baru, membaca `String.fromEnvironment('SUPABASE_URL')` dan `SUPABASE_PUBLISHABLE_KEY`), `config/dev.example.json` (baru, berisi placeholder), `README.md` (bagian "Menjalankan project").
- **Dependency:** T-002, T-003, D-013 (`AP-06` disetujui).
- **Acceptance criteria:**
  - Jika variabel kosong, aplikasi menampilkan layar error konfigurasi yang jelas (debug) dan **tidak crash diam-diam**.
  - Tidak ada URL atau key asli di file yang di-track Git.
  - Menolak key berawalan `sb_secret_` atau JWT dengan `role=service_role` (assert di debug).
- **Tes (unit):** `test/core/constants/app_config_test.dart`: validasi kosong, format URL, deteksi secret key.
- **Risiko / mitigasi:** developer lupa `--dart-define-from-file` → dokumentasikan di README dan `.vscode/launch.json` ⟨opsional⟩. Secret bocor → T-003 + pengecekan prefix.
- **Verifikasi:** `flutter run --dart-define-from-file=config/dev.json`. `git grep -n "supabase.co"` hanya menemukan file example/docs.
- **Commit:** `feat(core): environment configuration via dart-define [T-101]`.

### T-102 — Bootstrap aplikasi (Supabase + ProviderScope)
- **Tujuan:** mengganti demo counter dengan entry point SpareTrack.
- **Requirement:** PRD Tahap 1. AUTH-3 (sesi tetap tersimpan, ditangani penyimpanan bawaan `supabase_flutter`, PRD:427).
- **File:** `lib/main.dart` (tulis ulang), `lib/app.dart` (baru, `SpareTrackApp` dengan `MaterialApp.router`), `lib/core/services/supabase_providers.dart` (baru: provider `supabaseClientProvider`, `authStateProvider`, `currentUserIdProvider`), hapus `test/widget_test.dart` dan ganti dengan `test/app_test.dart` (fix V-01 agar gate `flutter analyze`/`flutter test` langsung lolos di T-102).
- **Dependency:** T-101, D-009 (`AP-02` disetujui).
- **Acceptance criteria:** `Supabase.initialize` dipanggil sekali sebelum `runApp`. `ProviderScope` membungkus aplikasi. Judul aplikasi "SpareTrack". Tidak ada sisa kode counter.
- **Tes (widget):** `test/app_test.dart` menggantikan `widget_test.dart`: aplikasi ter-render dengan override provider (tanpa jaringan).
- **Risiko / mitigasi:** tes widget memanggil Supabase sungguhan → semua akses Supabase lewat provider yang di-override di tes.
- **Verifikasi:** gate wajib + `flutter run` di emulator Android (manual, dicatat).
- **Commit:** `feat(core): bootstrap app with Supabase and Riverpod [T-102]`.

### T-103 — Tema dan aksesibilitas dasar
- **Tujuan:** tema terang Material 3 yang memenuhi NFR aksesibilitas.
- **Requirement:** PRD:159-160 (48x48 dp, font 200%, bukan hanya warna), PRD:47 (tanpa tema gelap), rules/05.
- **File:** `lib/core/theme/app_theme.dart`, `lib/core/theme/app_colors.dart` (baru).
- **Dependency:** T-102.
- **Acceptance criteria:** `materialTapTargetSize: padded`, ukuran minimum tombol ≥ 48 dp, **hanya** `theme` (tanpa `darkTheme`). Ada konstanta ikon + label untuk pendapatan dan pengeluaran (contoh: `Icons.arrow_downward` + "Pendapatan").
- **Tes (widget):** `test/core/theme/app_theme_test.dart`: tombol utama ≥ 48x48 (`tester.getSize`).
- **Risiko / mitigasi:** kontras warna kurang → cek manual dengan Accessibility Scanner (Fase 8).
- **Verifikasi:** gate wajib.
- **Commit:** `feat(core): light theme with accessible defaults [T-103]`.

### T-104 — Lokalisasi Indonesia
- **Tujuan:** format tanggal dan angka `id_ID`. Widget Material (date picker, dialog) dalam bahasa Indonesia.
- **Requirement:** PRD:27 (Bahasa Indonesia), PRD:47 (tanpa multi-bahasa).
- **File:** `lib/app.dart` (locale `id_ID`, `localizationsDelegates`), `lib/main.dart` (`initializeDateFormatting('id_ID')`), `pubspec.yaml` (tambah `flutter_localizations: sdk: flutter`) ⟨**BLOCKED: AP-13**⟩.
- **Dependency:** T-102, AP-13.
- **Acceptance criteria:** `showDatePicker` menampilkan nama bulan Indonesia. Minggu di picker dimulai Senin. `supportedLocales` hanya `id_ID`.
- **Tes (widget):** `test/core/l10n/locale_test.dart`: date picker menampilkan "Januari".
- **Risiko / mitigasi:** tanpa AP-13, date picker tetap berbahasa Inggris → fallback: label buatan sendiri.
- **Verifikasi:** gate wajib + cek manual.
- **Commit:** `feat(core): Indonesian locale [T-104]`.

### T-105 — Formatter dan utilitas tanggal
- **Tujuan:** logika murni yang dipakai banyak fitur, diuji tuntas.
- **Requirement:** PRD:28 (Rupiah tanpa desimal), PRD:96 (Rp1–Rp999.999.999.999), PRD:105 (format `Rp1.500.000` saat diketik), PRD:126 (periode: minggu mulai Senin), PRD:29 (tanggal lokal), PRD:98 (tanggal ≤ hari ini).
- **File (baru):** `lib/core/utils/currency_formatter.dart` (`formatRupiah(int)`, `parseRupiah(String) → int?`), `lib/core/utils/rupiah_input_formatter.dart` (`TextInputFormatter`), `lib/core/utils/date_utils.dart` (`DateOnly`, `today()`), `lib/core/utils/report_period.dart` (enum `today/thisWeek/thisMonth/thisYear/custom` → `(start, end)` inklusif), `lib/core/utils/clock.dart` (abstraksi waktu untuk tes).
- **Dependency:** T-102 (intl sudah ada).
- **Acceptance criteria:**
  - `formatRupiah(1500000) == 'Rp1.500.000'`, `formatRupiah(0) == 'Rp0'`, nilai negatif tampil dengan tanda minus (dipakai untuk rugi).
  - Input formatter menolak karakter non-digit, menolak > 999.999.999.999, dan menjaga posisi kursor.
  - `thisWeek` untuk hari Minggu 2027-01-03 → 2026-12-28 s.d. 2027-01-03.
  - Pergantian tahun dan bulan kabisat benar.
- **Tes (unit):** `test/core/utils/currency_formatter_test.dart`, `rupiah_input_formatter_test.dart`, `report_period_test.dart`, `date_utils_test.dart`. Batas: 0, 1, 999.999.999.999, 1.000.000.000.000, string kosong, "Rp", 29 Feb, 31 Des → 1 Jan, setiap hari dalam seminggu.
- **Risiko / mitigasi:** perbedaan `int` web vs native → target hanya Android (PRD:25). Nilai maksimum < 2^53 tetap aman.
- **Verifikasi:** gate wajib. Cakupan tes ≥ 90% untuk file ini (`flutter test --coverage`).
- **Commit:** `feat(core): rupiah and period utilities [T-105]`.

### T-106 — Model error dan pemetaan pesan
- **Tujuan:** semua error teknis dipetakan ke pesan Indonesia tanpa detail teknis.
- **Requirement:** PRD:161, PRD:63 (login gagal = "Email atau password salah"), rules/07, `docs/SECURITY.md:45`.
- **File (baru):** `lib/core/errors/failure.dart` (sealed class: `NetworkFailure`, `AuthFailure`, `ValidationFailure`, `ConflictFailure` (23505), `PermissionFailure` (42501/RLS), `StorageFailure`, `UnknownFailure`, ditambah flag `isUncertainWrite`), `lib/core/errors/error_mapper.dart` (`Failure mapError(Object e)` untuk `AuthException`, `PostgrestException`, `StorageException`, `SocketException`, `TimeoutException`), `lib/core/errors/app_logger.dart` (log debug saja, menyaring token/OTP).
- **Dependency:** T-102.
- **Acceptance criteria:** tidak ada `e.toString()` yang sampai ke UI. Kode Postgres `23505` → `ConflictFailure`. Timeout saat menulis → `isUncertainWrite = true`.
- **Tes (unit):** `test/core/errors/error_mapper_test.dart`: setiap tipe exception, termasuk input tak dikenal → `UnknownFailure`. Logger tidak mencetak string yang mirip JWT.
- **Risiko / mitigasi:** format pesan error Supabase berubah → pemetaan memakai `code`/`statusCode`, bukan teks pesan, sebisa mungkin.
- **Verifikasi:** gate wajib.
- **Commit:** `feat(core): failure model and Indonesian error mapping [T-106]`.

### T-107 — Widget kondisi async bersama
- **Tujuan:** empat kondisi wajib di setiap halaman data.
- **Requirement:** PRD:153, rules/05:5, rules/06:4.
- **File (baru):** `lib/core/widgets/async_value_view.dart` (loading / kosong / error + "Coba lagi" / data), `lib/core/widgets/empty_state.dart`, `lib/core/widgets/error_state.dart`, `lib/core/widgets/confirm_dialog.dart`.
- **Dependency:** T-103, T-106.
- **Acceptance criteria:** tombol "Coba lagi" memanggil callback. Pesan berasal dari `Failure`. Tidak overflow pada `textScaler` 2.0.
- **Tes (widget):** `test/core/widgets/async_value_view_test.dart` (4 kondisi + retry + skala teks 200%), `confirm_dialog_test.dart`.
- **Risiko / mitigasi:** tidak signifikan.
- **Verifikasi:** gate wajib.
- **Commit:** `feat(core): shared async state widgets [T-107]`.

### T-108 — Router, guard autentikasi, dan shell navigasi
- **Tujuan:** semua rute PRD §5 terdaftar (dengan placeholder) dan guard aktif.
- **Requirement:** PRD:140-151 (rute dan navigasi bawah), PRD:62 (belum login → hanya halaman auth).
- **File (baru):** `lib/core/router/app_router.dart` (`GoRouter` + `redirect` berbasis enum `AuthStatus { unauthenticated, unverified, authenticated }` dari `authStateProvider`, `refreshListenable`, fix V-04 agar `T-302` tidak perlu mengubah logika redirect), `lib/core/router/routes.dart` (konstanta path), `lib/core/widgets/main_shell.dart` (`StatefulShellRoute` 4 tab: Dashboard, Transaksi, Laporan, Profil), placeholder screen per rute di `features/*/presentation/screens/`.
- **Dependency:** T-102, T-107.
- **Acceptance criteria:**
  - Belum login + buka `/dashboard` → diarahkan ke `/login`.
  - Sudah login + buka `/login` → diarahkan ke `/dashboard`.
  - `/transactions/new?type=income|expense` membaca parameter. Nilai lain → default ditolak ke daftar.
  - Navigasi bawah punya ikon + label.
- **Tes (widget):** `test/core/router/app_router_test.dart` dengan fake auth state (logged out, logged in, unverified).
- **Risiko / mitigasi:** redirect loop → tes untuk setiap kombinasi state. Deep link tidak valid → `errorBuilder`.
- **Verifikasi:** gate wajib.
- **Commit:** `feat(core): router with auth guard and bottom navigation [T-108]`.

### T-109 — Izin INTERNET untuk build release
- **Tujuan:** build release bisa terhubung ke Supabase (R-05).
- **Requirement:** PRD:448.
- **File:** `android/app/src/main/AndroidManifest.xml` (tambah `<uses-permission android:name="android.permission.INTERNET"/>`).
- **Dependency:** T-001.
- **Acceptance criteria:** permission ada di manifest main. `flutter build apk --release` sukses (masih memakai debug signing, itu urusan T-802).
- **Tes:** manual: APK release di emulator bisa memanggil Supabase (diverifikasi di Fase 3).
- **Risiko / mitigasi:** tidak ada.
- **Verifikasi:** `flutter build apk --release`, lalu cek manifest hasil merge.
- **Commit:** `fix(android): add INTERNET permission for release [T-109]`.

### T-110 — Rapikan metadata dan gate fase
- **Tujuan:** menutup Fase 1.
- **Requirement:** Audit R-13, R-14.
- **File:** `pubspec.yaml:2` (description), `docs/IMPLEMENTATION_STATUS.md`. (`test/widget_test.dart` sudah diganti di T-102, fix V-01.)
- **Dependency:** T-101 – T-109.
- **Acceptance criteria:** gate wajib lolos. Aplikasi jalan di emulator: tanpa login tampil placeholder `/login`.
- **Tes:** semua tes Fase 1.
- **Risiko / mitigasi:** —
- **Verifikasi:** gate wajib + rekaman/screenshot manual.
- **Commit:** `chore: finalize foundation phase [T-110]`.

---

## 4. Fase 2 — Database dan RLS (PRD Tahap 2)

> [!CAUTION]
> Semua operasi di fase ini mengubah database project Supabase. Setiap apply butuh approval eksplisit saat itu juga, walaupun rencana ini sudah disetujui.

### T-201 — Tooling Supabase lokal
- **Tujuan:** migrasi tersimpan sebagai file dan bisa direproduksi.
- **Requirement:** PRD:167 (`supabase/migrations/`), `docs/DATABASE.md:27-34`. ⟨**BLOCKED: AP-07**⟩
- **File:** `supabase/config.toml` (dari `supabase init`), `supabase/.gitignore`.
- **Dependency:** T-001, T-003, AP-07.
- **Acceptance criteria:** `supabase --version` berjalan. `supabase init` sukses. Tidak ada secret di `config.toml`.
- **Tes:** tidak ada.
- **Risiko / mitigasi:** stack lokal butuh Docker → opsi tanpa Docker: hanya file migrasi + apply ke project dev (lihat AP-07).
- **Verifikasi:** `supabase --version`, `git status`.
- **Commit:** `chore(db): initialize supabase project structure [T-201]`.

### T-202 — Migrasi pertama dari PRD §7
- **Tujuan:** menyalin SQL acuan resmi **tanpa modifikasi**.
- **Requirement:** PRD:167-406, `docs/DATABASE.md:29-30`, rules/03:3.
- **File:** `supabase/migrations/<timestamp>_initial_schema.sql` (baru).
- **Dependency:** T-201 (atau keputusan AP-07 opsi MCP).
- **Acceptance criteria:** isi file identik dengan blok SQL PRD:169-406, dibuktikan dengan skrip pembanding (normalisasi line ending saja). Komentar keamanan ikut disalin.
- **Tes:** pembandingan teks otomatis (skrip PowerShell di laporan task).
- **Risiko / mitigasi:** salah salin → pembandingan otomatis, bukan visual.
- **Verifikasi:** output pembanding = identik.
- **Commit:** `feat(db): initial schema from PRD section 7 [T-202]`.

### T-203 — Terapkan migrasi ke project dev
- **Tujuan:** skema aktif di `sparetrack` (`zyfaedunwiwrlszwezdg`) ⟨usulan: AP-05 = dev⟩.
- **Requirement:** PRD Tahap 2.
- **File:** tidak ada file lokal. Perubahan di database remote.
- **Dependency:** T-202, AP-05, approval apply.
- **Acceptance criteria:** `list_migrations` memuat migrasi ini. `list_tables` menampilkan `workshops`, `categories`, `transactions` dengan RLS aktif. Bucket `receipts` private dengan batas 5 MB dan 3 MIME. Fungsi `private.my_workshop_id`, `private.handle_new_user`, `private.set_updated_at`, `public.get_summary`, `get_category_totals`, `get_monthly_totals` ada.
- **Tes:** kueri katalog (read-only) setelah apply.
- **Risiko / mitigasi:** SQL gagal di tengah jalan (contoh: izin pada `storage.objects` atau trigger di `auth.users`) → migrasi berjalan dalam satu transaksi. Jika gagal, laporkan error apa adanya dan **jangan ubah SQL tanpa approval** (perubahan = AP baru).
- **Verifikasi:** `list_migrations`, `list_tables(verbose)`, kueri `pg_policies`, `storage.buckets`.
- **Commit:** tidak ada (perubahan remote). Catat hasilnya di `docs/IMPLEMENTATION_STATUS.md` pada T-206.

### T-204 — Konfigurasi Supabase Auth (manual, Dashboard)
- **Tujuan:** pengaturan auth sesuai PRD:429.
- **Requirement:** PRD:429 (konfirmasi email aktif, password minimal 8, template konfirmasi dan reset memakai `{{ .Token }}`, rate limit aktif). AUTH-2, AUTH-4.
- **File:** `docs/SUPABASE_SETUP.md` (baru: checklist langkah Dashboard, **tanpa secret**).
- **Dependency:** T-203.
- **Acceptance criteria:** pemilik mengonfirmasi setiap item (screenshot disimpan lokal, tidak di-commit jika memuat data sensitif). Uji signup menerima email berisi kode OTP, bukan link.
- **Tes:** manual (signup uji dengan email milik pemilik).
- **Risiko / mitigasi:** SMTP bawaan Supabase punya batas kirim rendah → cukup untuk dev. SMTP sendiri di T-804.
- **Verifikasi:** checklist ditandatangani pemilik.
- **Commit:** `docs: supabase auth setup checklist [T-204]`.

### T-205 — Tes keamanan database (2 bengkel)
- **Tujuan:** membuktikan RLS, grant, FK gabungan, dan policy storage.
- **Requirement:** PRD §8 (PRD:417-425), `docs/TESTING.md:48-56`, `docs/DATABASE.md:36-45`, rules/03:9, rules/08:7. ⟨**BLOCKED: AP-17**⟩
- **File (baru):** `supabase/tests/rls_test.sql` (pgTAP **atau** skrip SQL yang berjalan di dalam transaksi yang di-rollback, dengan `set local role authenticated` + `set local request.jwt.claims`), `supabase/tests/README.md`.
- **Dependency:** T-203.
- **Acceptance criteria (setiap butir = 1 test case):**
  1. User belum terverifikasi (`email_confirmed_at IS NULL`) **tidak** mendapat workshop/kategori; saat `email_confirmed_at` diisi (atau insert terverifikasi), tepat 1 workshop + 9 kategori bawaan dibuat sesuai PRD:76-77, dan update ulang `email_confirmed_at` bersifat idempoten (tidak menduplikasi workshop/kategori, D-018).
  2. User A tidak bisa SELECT/UPDATE workshop, kategori, atau transaksi milik B.
  3. User A tidak bisa INSERT transaksi dengan `category_id` milik B (FK gabungan).
  4. Transaksi `income` dengan kategori `expense` ditolak.
  5. Klien tidak bisa mengirim `workshop_id` saat insert (grant kolom) dan tidak bisa DELETE.
  6. `anon` tidak bisa membaca tabel apa pun atau menjalankan RPC laporan.
  7. Soft delete (`deleted_at`) dan undo (`deleted_at = null`) berhasil untuk pemilik.
  8. RPC laporan mengabaikan baris yang sudah di-soft-delete dan baris bengkel lain.
  9. `get_monthly_totals` mengembalikan bulan kosong sebagai 0.
  10. Storage: A tidak bisa membaca/mengunggah/menghapus di folder `{workshop_B}/`.
  11. `receipt_path` yang tidak berawalan `{workshop_id}/{id}/` ditolak oleh CHECK.
  12. Nama kategori duplikat (beda huruf besar/kecil, spasi) dalam tipe yang sama ditolak.
- **Tes:** skrip di atas.
- **Risiko / mitigasi:** menguji di DB bersama mengotori data → semuanya di dalam `begin … rollback`, atau pakai branch/stack lokal. Tes storage butuh API → bisa jadi bagian dari integration test Fase 5 (catat sebagai gap jika belum).
- **Verifikasi:** output setiap case PASS/FAIL dilampirkan apa adanya.
- **Commit:** `test(db): RLS and ownership tests [T-205]`.

### T-206 — Advisor dan dokumentasi database
- **Tujuan:** menutup Fase 2.
- **Requirement:** rules/03, `docs/DATABASE.md`.
- **File:** `docs/DATABASE.md` (status penerapan), `docs/IMPLEMENTATION_STATUS.md`.
- **Dependency:** T-203 – T-205.
- **Acceptance criteria:** `get_advisors(security)` dan `get_advisors(performance)` tanpa temuan kritis, atau setiap temuan dijelaskan dan diputuskan pemilik.
- **Tes:** —
- **Verifikasi:** output advisor dilampirkan.
- **Commit:** `docs(db): record applied schema and advisor results [T-206]`.

---

## 5. Fase 3 — Autentikasi dan profil bengkel (PRD 4.1)

### T-301 — Data layer auth dan profil
- **Tujuan:** akses Supabase Auth dan tabel `workshops` dibungkus repository.
- **Requirement:** AUTH-1 – AUTH-6.
- **File (baru):** `features/auth/domain/entities/workshop.dart`, `features/auth/domain/repositories/auth_repository.dart` (abstract), `workshop_repository.dart` (abstract), `features/auth/data/datasources/auth_remote_datasource.dart`, `workshop_remote_datasource.dart`, `features/auth/data/models/workshop_model.dart`, `features/auth/data/repositories/*_impl.dart`.
- **Operasi:** `signUp(email, password, workshopName)` (metadata `workshop_name`, PRD:270), `verifySignupOtp(email, token)`, `resendSignupOtp`, `signIn`, `sendPasswordResetOtp`, `verifyRecoveryOtp`, `updatePassword`, `signOut`, `getMyWorkshop`, `updateWorkshop(name, address, phone)`. Update hanya mengirim 3 kolom sesuai grant (PRD:299).
- **Dependency:** Fase 2 selesai, T-106.
- **Acceptance criteria:** semua exception dipetakan lewat `mapError`. Tidak ada log password/OTP/token.
- **Tes (unit):** `test/features/auth/data/workshop_model_test.dart` (fromJson/toJson, kolom null). Fake repository untuk tes presentasi.
- **Risiko / mitigasi:** perbedaan `OtpType` signup vs email di versi SDK → verifikasi API di source `supabase_flutter` 2.18.6 / `gotrue` yang terkunci sebelum menulis kode.
- **Verifikasi:** gate wajib.
- **Commit:** `feat(auth): auth and workshop repositories [T-301]`.

### T-302 — State sesi, guard final, pembersihan saat logout
- **Tujuan:** state auth reaktif dan data pengguna sebelumnya tidak tersisa.
- **Requirement:** AUTH-3 (sesi tersimpan), PRD:62, PRD:65, rules/06:8.
- **File:** `lib/core/services/supabase_providers.dart` (ubah: hubungkan stream Supabase nyata ke `AuthStatus`), `features/auth/presentation/providers/session_provider.dart` (baru). Logika redirect `app_router.dart` sudah ditetapkan sejak T-108 (fix V-04).
- **Dependency:** T-301, T-108.
- **Acceptance criteria:** setelah logout, semua provider per pengguna (diturunkan dari `currentUserIdProvider`) dibuang. Login akun B tidak menampilkan data A sedetik pun. Restart aplikasi tetap login.
- **Tes (widget/unit):** `test/features/auth/presentation/session_provider_test.dart` (memakai `ProviderContainer`: ganti user → provider turunan dibangun ulang).
- **Risiko / mitigasi:** cache `AsyncValue` lama tampil sesaat → provider bergantung (`ref.watch`) pada user id.
- **Verifikasi:** gate wajib + uji manual 2 akun (dicatat).
- **Commit:** `feat(auth): session state and user-scoped cleanup [T-302]`.

### T-303 — Halaman daftar (`/register`)
- **Requirement:** AUTH-1, PRD:64 (otomatis membuat bengkel + kategori, dilakukan oleh trigger DB).
- **File:** `features/auth/presentation/screens/register_screen.dart`, `features/auth/presentation/providers/register_controller.dart`, `lib/core/utils/validators.dart` (email, password ≥ 8, nama bengkel 1–100 setelah trim, sesuai CHECK PRD:182).
- **Dependency:** T-302.
- **Acceptance criteria:** validasi klien sesuai aturan di atas. Tombol nonaktif saat proses. Sukses → `/verify-email` membawa email.
- **Tes:** unit `test/core/utils/validators_test.dart`. Widget `test/features/auth/presentation/register_screen_test.dart` (validasi, tombol nonaktif, navigasi).
- **Risiko / mitigasi:** email yang sudah terdaftar → Supabase bisa mengembalikan sukses palsu (anti-enumerasi) → arahkan tetap ke verifikasi dan tampilkan pesan netral.
- **Verifikasi:** gate wajib + uji manual.
- **Commit:** `feat(auth): registration screen [T-303]`.

### T-304 — Verifikasi email OTP (`/verify-email`)
- **Requirement:** AUTH-2. ⟨PRD-Q01: panjang OTP, kirim ulang, dan percobaan mengikuti pengaturan Supabase. **Perlu konfirmasi AP-11**⟩
- **File:** `features/auth/presentation/screens/verify_email_screen.dart`, `verify_email_controller.dart`.
- **Dependency:** T-303, T-204.
- **Acceptance criteria:** OTP benar → masuk `/dashboard`. OTP salah/kedaluwarsa → pesan Indonesia. Tombol "Kirim ulang" dengan jeda waktu (nilai jeda ⟨AP-11⟩).
- **Tes (widget):** `verify_email_screen_test.dart` (fake repo: sukses, salah, kirim ulang).
- **Risiko / mitigasi:** rate limit email → tampilkan pesan "coba lagi nanti".
- **Verifikasi:** gate wajib + uji manual end-to-end.
- **Commit:** `feat(auth): email OTP verification [T-304]`.

### T-305 — Login (`/login`)
- **Requirement:** AUTH-3, PRD:63.
- **File:** `features/auth/presentation/screens/login_screen.dart`, `login_controller.dart`.
- **Dependency:** T-302.
- **Acceptance criteria:** kredensial salah → **selalu** "Email atau password salah". Penanganan email belum terverifikasi ⟨**BLOCKED: AP-23**⟩. Error jaringan → pesan jaringan (bukan pesan kredensial).
- **Tes (widget):** `login_screen_test.dart` (salah password vs email tak dikenal menghasilkan pesan identik, tombol nonaktif saat loading).
- **Risiko / mitigasi:** enumerasi akun → pesan generik.
- **Verifikasi:** gate wajib + manual.
- **Commit:** `feat(auth): login screen [T-305]`.

### T-306 — Lupa password (`/forgot-password`)
- **Requirement:** AUTH-4.
- **File:** `features/auth/presentation/screens/forgot_password_screen.dart` (3 langkah: email → OTP → password baru), `forgot_password_controller.dart`.
- **Dependency:** T-305, T-204.
- **Acceptance criteria:** pesan setelah langkah email bersifat netral (tidak membocorkan apakah email terdaftar). Password baru ≥ 8. Sukses → masuk aplikasi atau kembali ke login (⟨AP-11⟩).
- **Tes (widget):** `forgot_password_screen_test.dart`.
- **Risiko / mitigasi:** sesi recovery tertinggal jika langkah terakhir dibatalkan → `signOut` saat keluar dari alur.
- **Verifikasi:** gate wajib + manual end-to-end.
- **Commit:** `feat(auth): password reset via OTP [T-306]`.

### T-307 — Profil bengkel dan logout (`/profile`)
- **Requirement:** AUTH-5, AUTH-6.
- **File:** `features/auth/presentation/screens/profile_screen.dart`, `edit_profile_screen.dart` (atau mode edit inline), `profile_controller.dart`.
- **Dependency:** T-301, T-302, T-107.
- **Acceptance criteria:** menampilkan nama, alamat, telepon (4 kondisi UI). Validasi panjang: nama 1–100, alamat ≤ 300, telepon ≤ 20 (PRD:182-184). Logout dengan dialog konfirmasi. Ada tautan ke `/profile/categories`.
- **Tes (widget):** `profile_screen_test.dart` (4 kondisi, validasi, batal logout vs logout).
- **Risiko / mitigasi:** format telepon tidak ditentukan PRD → hanya validasi panjang ⟨AP-11⟩.
- **Verifikasi:** gate wajib.
- **Commit:** `feat(auth): workshop profile and logout [T-307]`.

### T-308 — Verifikasi end-to-end Fase 3
- **Tujuan:** bukti kriteria PRD 4.1 di backend sungguhan.
- **Requirement:** PRD:62-65.
- **File:** `integration_test/auth_flow_test.dart` ⟨jika AP-17 menyetujui `integration_test`⟩ **atau** `docs/qa/phase3_manual_test.md` (skenario + hasil).
- **Dependency:** T-303 – T-307.
- **Acceptance criteria:** 4 kriteria PRD 4.1 terbukti. OTP email nyata diuji manual karena tidak bisa diotomasi tanpa akses kotak masuk.
- **Verifikasi:** laporan hasil apa adanya.
- **Commit:** `test(auth): phase 3 acceptance evidence [T-308]`.

---

## 6. Fase 4 — Kategori (PRD 4.2)

### T-401 — Data layer kategori
- **Requirement:** CAT-1 – CAT-4.
- **File (baru):** `features/categories/domain/entities/category.dart` (+ enum `TransactionType` di `lib/core/constants/` jika dipakai bersama), `domain/repositories/category_repository.dart`, `data/models/category_model.dart`, `data/datasources/category_remote_datasource.dart`, `data/repositories/category_repository_impl.dart`.
- **Operasi:** `list()` (semua, termasuk nonaktif), `create(type, name)` (hanya 2 kolom, PRD:300), `rename(id, name)`, `setActive(id, bool)`. **Tidak ada** update tipe (CAT-3) dan **tidak ada** delete (CAT-4).
- **Dependency:** Fase 3.
- **Acceptance criteria:** duplikat (23505) → `ConflictFailure` "Nama kategori sudah ada". Nama di-trim, 1–50 karakter.
- **Tes (unit):** `test/features/categories/data/category_model_test.dart`, validator nama.
- **Commit:** `feat(categories): category repository [T-401]`.

### T-402 — Halaman kelola kategori (`/profile/categories`)
- **Requirement:** CAT-1 – CAT-4, PRD:81-82.
- **File:** `features/categories/presentation/screens/categories_screen.dart` (tab Pendapatan/Pengeluaran), `widgets/category_form_dialog.dart`, `providers/categories_provider.dart` (+ provider `activeCategoriesByType` untuk form transaksi).
- **Dependency:** T-401, T-107.
- **Acceptance criteria:** 4 kondisi UI. Tipe tidak bisa diubah saat edit. Toggle aktif/nonaktif dengan label yang jelas (bukan warna saja). Pengecekan duplikat case-insensitive di klien + penegakan DB.
- **Tes (widget):** `categories_screen_test.dart` (tab, tambah, ganti nama, toggle, duplikat, 4 kondisi).
- **Commit:** `feat(categories): manage categories screen [T-402]`.

### T-403 — Verifikasi Fase 4
- **Tujuan:** membuktikan seluruh fitur kategori (`CAT-1`–`CAT-4`) berjalan di backend dev.
- **Requirement:** `CAT-1`–`CAT-4`, `PRD:81-82`.
- **Dependency:** T-401, T-402.
- **File:** `docs/qa/phase4_manual_test.md` atau `integration_test/categories_test.dart`.
- **Acceptance criteria:** (1) daftar kategori terpisah pendapatan/pengeluaran dan memuat 9 kategori bawaan, (2) tambah kategori berhasil & duplikat case-insensitive ditolak, (3) ubah nama berhasil & tipe tidak bisa diubah, (4) nonaktifkan/aktifkan kembali berhasil; kriteria `PRD:82` (tampil di transaksi lama & laporan) ditandai pending sampai Fase 5–6 dan dicek ulang di T-507/T-606.
- **Commit:** `test(categories): phase 4 acceptance evidence [T-403]`.

---

## 7. Fase 5 — Transaksi dan foto nota (PRD 4.3)

### T-501 — Data layer transaksi
- **Requirement:** TRX-1 – TRX-5, PRD:93-101.
- **File (baru):** `features/transactions/domain/entities/transaction.dart` (+ enum `PaymentMethod`), `domain/entities/transaction_filter.dart`, `domain/repositories/transaction_repository.dart`, `data/models/transaction_model.dart`, `data/datasources/transaction_remote_datasource.dart`, `data/repositories/transaction_repository_impl.dart`, `lib/core/services/transaction_mutation_provider.dart` (sinyal mutasi bersama agar Fase 5 tidak perlu mengedit ulang kode saat Fase 6–7 ditambahkan, fix V-02).
- **Operasi:**
  - `create(...)` hanya mengirim kolom yang di-grant (PRD:302-303). Mengembalikan baris (`select()`) untuk mendapat `id`.
  - `update(...)` hanya kolom yang di-grant.
  - `fetchPage(filter, cursor)`: 20 per halaman, `deleted_at is null`, urutan `transaction_date desc, created_at desc, id desc` (sesuai index PRD:235-237) ⟨usulan: AP-15 keyset⟩.
  - Filter tipe, kategori, rentang tanggal. Pencarian catatan `ilike '%q%'` ⟨AP-22⟩ dengan escape `%`/`_`.
  - `getById` (join nama kategori, termasuk kategori nonaktif).
  - `softDelete(id)` (set `deleted_at = now()`), `restore(id)` (set `deleted_at = null`).
- **Dependency:** Fase 4.
- **Acceptance criteria:** tidak pernah mengirim `workshop_id`. Semua query daftar memfilter `deleted_at is null`.
- **Tes (unit):** `transaction_model_test.dart` (bigint → int, enum, tanggal `date` tanpa zona waktu), `transaction_filter_test.dart` (escape pencarian).
- **Risiko / mitigasi:** kolom `date` terbaca sebagai UTC lalu bergeser hari → parse sebagai tanggal lokal murni (T-105 `DateOnly`).
- **Commit:** `feat(transactions): transaction repository [T-501]`.

### T-502 — Form tambah/ubah transaksi
- **Requirement:** TRX-1, TRX-4, tabel field PRD:93-101, kriteria PRD:105-110, `/transactions/new?type=`, `/transactions/:id/edit`.
- **File:** `features/transactions/presentation/screens/transaction_form_screen.dart`, `providers/transaction_form_controller.dart`, `widgets/amount_field.dart`, `widgets/category_picker.dart`, `widgets/payment_method_selector.dart`.
- **Dependency:** T-501, T-105, T-402.
- **Acceptance criteria:**
  - Nominal Rp1–Rp999.999.999.999 dengan format saat diketik. Tanggal default hari ini, maksimum hari ini. Metode default Tunai. Catatan ≤ 500.
  - Hanya kategori **aktif** dengan tipe yang sama. Saat edit, kategori nonaktif yang sudah tersimpan tetap terlihat ⟨perilaku saat edit kategori nonaktif → AP-11⟩.
  - Mengganti tipe mengosongkan kategori.
  - Tombol simpan nonaktif selama proses (tidak bisa tercatat dua kali).
  - Error dengan `isUncertainWrite` → isian tetap ada + pesan "periksa daftar transaksi sebelum mencoba lagi" (PRD:108).
  - Sukses → naikkan sinyal `transactionMutationProvider` (otomatis memperbarui daftar, laporan, dan dashboard tanpa coupling terbalik, fix V-02).
- **Tes (widget):** `transaction_form_screen_test.dart`: setiap aturan di atas. Ketuk simpan dua kali cepat = 1 panggilan repo. Timeout menjaga isian.
- **Risiko / mitigasi:** duplikasi karena retry otomatis → **tidak ada retry otomatis** untuk penulisan (rules/07:5-6).
- **Commit:** `feat(transactions): create and edit form [T-502]`.

### T-503 — Daftar transaksi, filter, pencarian (`/transactions`)
- **Requirement:** TRX-2, TRX-3, PRD:153.
- **File:** `features/transactions/presentation/screens/transactions_screen.dart`, `providers/transactions_list_controller.dart` (paginated `AsyncNotifier`), `widgets/transaction_tile.dart` (ikon + label tipe, bukan warna saja), `widgets/transaction_filter_sheet.dart`.
- **Dependency:** T-501.
- **Acceptance criteria:** terbaru di atas. Muat 20 berikutnya saat scroll mendekati bawah. Filter dan pencarian (debounce) mereset paging. Hasil async lama tidak menimpa yang baru (rules/06:7). 4 kondisi UI + error saat memuat halaman berikutnya.
- **Tes:** unit `transactions_list_controller_test.dart` (paging, reset filter, race condition dengan fake yang tertunda). Widget `transactions_screen_test.dart`.
- **Risiko / mitigasi:** performa 10.000 baris → keyset + index (diukur di T-806).
- **Commit:** `feat(transactions): paginated list with filters and search [T-503]`.

### T-504 — Detail, hapus, dan urungkan (`/transactions/:id`)
- **Requirement:** TRX-4, TRX-5, PRD:110. ⟨**Durasi urungkan: BLOCKED AP-16**⟩
- **File:** `features/transactions/presentation/screens/transaction_detail_screen.dart`, `providers/transaction_detail_provider.dart`.
- **Dependency:** T-501, T-503.
- **Acceptance criteria:** dialog konfirmasi hapus. Setelah soft delete → kembali ke daftar + SnackBar "Urungkan". Urungkan → `restore`. Transaksi terhapus hilang dari daftar, dashboard, dan laporan (melalui `transactionMutationProvider`, fix V-02).
- **Tes (widget):** `transaction_detail_screen_test.dart` (batal hapus, hapus, urungkan, gagal restore).
- **Risiko / mitigasi:** pengguna meninggalkan halaman sebelum urungkan → di luar MVP kecuali AP-16 menentukan lain.
- **Commit:** `feat(transactions): detail, soft delete and undo [T-504]`.

### T-505 — Foto nota: pilih, validasi, unggah, ulangi
- **Requirement:** TRX-6, PRD:101, PRD:109, PRD:411-412, PRD:423 (signed URL ≤ 60 detik).
- **File (baru):** `features/transactions/data/datasources/receipt_storage_datasource.dart`, `features/transactions/domain/repositories/receipt_repository.dart`, `data/repositories/receipt_repository_impl.dart`, `lib/core/utils/image_validation.dart` (deteksi MIME dari magic bytes JPG/PNG/WebP, ukuran ≤ 5.242.880 byte), `presentation/widgets/receipt_picker.dart`, `presentation/widgets/receipt_viewer.dart`.
- **Alur:** simpan transaksi → unggah ke `{workshop_id}/{transaction_id}/{timestamp}.{ext}` → update `receipt_path`. Ganti foto: unggah yang baru → update path → hapus yang lama. Soft delete **tidak** menghapus foto.
- **Dependency:** T-502, T-504, Fase 2 (bucket + policy).
- **Acceptance criteria:**
  - Kamera dan galeri via `image_picker` ⟨kompresi `imageQuality`/`maxWidth`: AP-20⟩.
  - File > 5 MB atau MIME lain ditolak dengan pesan Indonesia sebelum diunggah.
  - Unggah gagal → transaksi tetap tersimpan, tombol "Unggah ulang" muncul di detail.
  - Tampilan foto memakai `createSignedUrl(path, 60)`. URL tidak dicatat di log.
  - `workshop_id` diambil dari `getMyWorkshop` (bukan input pengguna).
- **Tes:** unit `image_validation_test.dart` (magic bytes, batas ukuran tepat 5 MB dan 5 MB + 1), unit `receipt_repository_impl_test.dart` (alur ganti foto: upload baru → update path → hapus lama; soft delete tidak memanggil delete storage). Widget `receipt_picker_test.dart` (fake repo: gagal → tombol ulang).
- **Risiko / mitigasi:** `XFile.mimeType` null di Android → pakai magic bytes. Foto yatim jika update path gagal → catat sebagai known limitation (PRD-Q09, AP-11). Izin kamera Android → `image_picker` memakai intent sistem. Verifikasi kebutuhan izin di dokumentasi package versi terkunci sebelum mengubah manifest.
- **Commit:** `feat(transactions): receipt photo upload and viewing [T-505]`.

### T-506 — Verifikasi kategori nonaktif di transaksi lama *(digabungkan ke AC T-502/T-503, fix V-05)*
- **Requirement:** PRD:82.
- **Dependency:** T-502, T-503.
- **Acceptance criteria:** kategori nonaktif tidak muncul di picker transaksi baru, tetapi namanya tetap tampil di daftar, detail, dan mode edit transaksi lama. (Jika sudah terverifikasi penuh di T-502/T-503, task ini dicatat sebagai verifikasi tanpa rework terpisah.)
- **Tes (widget):** tercakup di `transaction_form_screen_test.dart` dan `transactions_screen_test.dart`.
- **Commit:** (digabung dengan T-502/T-503 atau `test(transactions): inactive category coverage [T-506]`).

### T-507 — Verifikasi Fase 5
- **File:** `integration_test/transactions_test.dart` ⟨AP-17⟩ atau `docs/qa/phase5_manual_test.md`. Tambahan tes storage lintas-bengkel jika belum tercakup T-205.
- **Acceptance criteria:** semua kriteria PRD:105-110 terbukti, termasuk simulasi koneksi putus (mode pesawat saat simpan) dan unggah gagal.
- **Commit:** `test(transactions): phase 5 acceptance evidence [T-507]`.

---

## 8. Fase 6 — Laporan dan ekspor (PRD 4.5)

### T-601 — Data layer laporan
- **Requirement:** RPT-2, RPT-3, RPT-4/5 (semua transaksi pada periode), PRD:136.
- **File (baru):** `features/reports/domain/entities/report_summary.dart`, `category_total.dart`, `monthly_total.dart`, `domain/repositories/report_repository.dart`, `data/datasources/report_remote_datasource.dart` (RPC `get_summary`, `get_category_totals`, `get_monthly_totals` sejak awal [fix V-03], `fetchAllTransactions(start, end)` dengan loop halaman 1.000 sampai habis), `data/repositories/report_repository_impl.dart`.
- **Dependency:** Fase 5.
- **Acceptance criteria:** laba = pendapatan − pengeluaran, dihitung dari hasil RPC (tidak dijumlah ulang di widget). Ekspor tidak terpotong oleh batas baris PostgREST (default `max_rows` diverifikasi di pengaturan project).
- **Tes (unit):** `report_summary_test.dart` (laba positif, nol, negatif = rugi), `report_repository_impl_test.dart` (fake datasource paging: 0, 1, 1.000, 2.500 baris).
- **Commit:** `feat(reports): report repository [T-601]`.

### T-602 — Halaman laporan (`/reports`)
- **Requirement:** RPT-1 – RPT-3, PRD:134.
- **File:** `features/reports/presentation/screens/reports_screen.dart`, `providers/report_controller.dart`, `widgets/period_selector.dart`, `widgets/category_breakdown.dart`.
- **Dependency:** T-601, T-105.
- **Acceptance criteria:** 5 pilihan periode (rentang bebas lewat `showDateRangePicker`, maksimum hari ini). Nilai negatif tampil sebagai **"Rugi Rp…"**. Rincian dipisah pendapatan/pengeluaran, termasuk kategori nonaktif. 4 kondisi UI.
- **Tes (widget):** `reports_screen_test.dart` (setiap periode memanggil repo dengan tanggal yang benar memakai fake clock, rugi, kosong).
- **Commit:** `feat(reports): reports screen [T-602]`.

### T-603 — Generator CSV
- **Requirement:** RPT-5, PRD:425 (sanitasi formula). ⟨Format detail: **BLOCKED AP-11 (PRD-Q07)**. Usulan: UTF-8 + BOM, delimiter `,`, tanggal `yyyy-MM-dd`, nominal integer tanpa pemisah, label tipe/metode dalam bahasa Indonesia⟩
- **File (baru):** `features/reports/data/exporters/csv_exporter.dart`, `lib/core/utils/csv_sanitizer.dart`.
- **Dependency:** T-601.
- **Acceptance criteria:** kolom berurutan: tanggal, tipe, kategori, metode bayar, nominal, catatan. Sel teks yang diawali `=`, `+`, `-`, `@`, tab, atau CR diberi awalan `'`. Koma, kutip, dan baris baru di-escape oleh package `csv`.
- **Tes (unit):** `csv_sanitizer_test.dart`, `csv_exporter_test.dart` (golden string, karakter khusus, catatan multi-baris, 0 baris).
- **Commit:** `feat(reports): CSV export with formula sanitization [T-603]`.

### T-604 — Generator PDF
- **Requirement:** RPT-4. ⟨Template: **AP-11 (PRD-Q08)**. Usulan: A4 portrait, tabel multi-halaman⟩
- **File (baru):** `features/reports/data/exporters/pdf_exporter.dart`.
- **Dependency:** T-601.
- **Acceptance criteria:** memuat nama bengkel, periode, ringkasan (pendapatan, pengeluaran, laba/rugi), rincian kategori, dan daftar semua transaksi. Paginasi otomatis (`pw.MultiPage`). Catatan panjang tidak terpotong diam-diam.
- **Tes (unit):** `pdf_exporter_test.dart`: dokumen ter-generate untuk 0, 1, dan 500 transaksi tanpa exception. Teks kunci bisa diekstrak atau diverifikasi lewat struktur widget sebelum render.
- **Risiko / mitigasi:** font bawaan PDF tanpa glyph tertentu → semua teks ASCII/Latin. Uji karakter "&" pada "Listrik & Air".
- **Commit:** `feat(reports): PDF export [T-604]`.

### T-605 — Simpan/bagikan berkas ekspor
- **Requirement:** RPT-4, RPT-5. ⟨**BLOCKED AP-14**. Usulan: `FilePicker.saveFile(bytes:)` untuk CSV dan PDF (API terverifikasi di `file_picker` 13.6.3 `lib/src/file_picker.dart:239`). `Printing.sharePdf` sebagai opsi bagikan PDF⟩
- **File:** `features/reports/presentation/widgets/export_buttons.dart`, `features/reports/data/exporters/export_service.dart`.
- **Dependency:** T-602 – T-604.
- **Acceptance criteria:** nama file `SpareTrack_<periode>.csv/.pdf`. Pengguna yang membatalkan dialog tidak dianggap error. Tombol nonaktif saat ekspor berjalan.
- **Tes (widget):** `export_buttons_test.dart` (fake service: sukses, batal, gagal).
- **Commit:** `feat(reports): save and share exports [T-605]`.

### T-606 — Verifikasi konsistensi Fase 6
- **Requirement:** PRD:134-136.
- **File:** `test/features/reports/consistency_test.dart` (unit: total di ringkasan = jumlah baris CSV = total PDF untuk dataset fake yang sama) + `docs/qa/phase6_manual_test.md` (dataset di project dev: bandingkan layar, PDF, CSV).
- **Acceptance criteria:** angka identik di ketiganya. Transaksi terhapus tidak ikut. Kategori nonaktif ikut.
- **Commit:** `test(reports): phase 6 consistency evidence [T-606]`.

---

## 9. Fase 7 — Dashboard (PRD 4.4)

### T-701 — Provider dashboard
- **Requirement:** DSH-1 – DSH-3, PRD:121-122. ⟨DSH-2 "6 bulan terakhir" termasuk bulan berjalan? **AP-21**. Usulan: ya, 5 bulan lalu + bulan ini⟩
- **File (baru):** `features/dashboard/presentation/providers/dashboard_providers.dart` (memakai `ReportRepository.getSummary` bulan ini, RPC `get_monthly_totals`, dan `TransactionRepository.fetchPage(limit 5)`).
- **Dependency:** T-601, T-501.
- **Acceptance criteria:** bulan tanpa transaksi = Rp0 (dari RPC `get_monthly_totals` yang sudah tersedia di `ReportRepository` sejak T-601, fix V-03). Provider otomatis diperbarui saat `transactionMutationProvider` berubah (fix V-02).
- **Tes (unit):** `dashboard_providers_test.dart` (fake repo, pembaruan setelah mutasi, 6 bulan dengan bulan kosong).
- **Risiko / mitigasi:** kontrak `ReportRepository` tidak perlu diubah lagi di Fase 7 karena `getMonthlyTotals` sudah ada di T-601.
- **Commit:** `feat(dashboard): dashboard data providers [T-701]`.

### T-702 — Halaman dashboard (`/dashboard`)
- **Requirement:** DSH-1 – DSH-4, PRD:160 (bukan warna saja).
- **File:** `features/dashboard/presentation/screens/dashboard_screen.dart`, `widgets/summary_cards.dart`, `widgets/monthly_chart.dart` (`fl_chart` BarChart dengan legenda teks + pola/label), `widgets/recent_transactions.dart`, `widgets/quick_actions.dart` (→ `/transactions/new?type=income|expense`).
- **Dependency:** T-701.
- **Acceptance criteria:** 4 kondisi UI. Laba negatif tampil sebagai rugi. Grafik punya label sumbu bulan berbahasa Indonesia. Tombol cepat ≥ 48 dp. Tidak rusak pada font 200% (grafik boleh discroll).
- **Tes (widget):** `dashboard_screen_test.dart` (4 kondisi, navigasi tombol cepat, skala teks 2.0).
- **Commit:** `feat(dashboard): dashboard screen [T-702]`.

### T-703 — Verifikasi Fase 7
- **File:** `docs/qa/phase7_manual_test.md`.
- **Acceptance criteria:** tambah/ubah/hapus transaksi → angka dashboard berubah tanpa restart. Total bulan ini = laporan "bulan ini" (PRD:135).
- **Commit:** `test(dashboard): phase 7 acceptance evidence [T-703]`.

---

## 10. Fase 8 — Persiapan rilis (PRD:445-453 dan NFR PRD §6)

| ID | Tujuan | Requirement | File | Dependency | Acceptance criteria | Verifikasi | Commit |
|---|---|---|---|---|---|---|---|
| T-801 | Application ID sendiri ⟨**AP-24**: nilai ID⟩ | PRD:447 | `android/app/build.gradle.kts:8,19`, pindahkan `MainActivity.kt` ke package baru | Fase 7 | Build sukses, ID baru terlihat di APK | `flutter build apk`, `aapt dump badging` | `chore(android): set application id [T-801]` |
| T-802 | Release signing | PRD:449 | `android/app/build.gradle.kts` (baca `key.properties`), `android/key.properties` (**di-ignore**), keystore di luar repo | T-801, T-003 | Release tidak lagi memakai debug key. Keystore + password tidak ada di Git | `git check-ignore`, `apksigner verify --print-certs` | `chore(android): release signing config [T-802]` |
| T-803 | `allowBackup="false"` | PRD:450 | `android/app/src/main/AndroidManifest.xml` | T-801 | Atribut ada di manifest hasil merge | cek manifest hasil merge | `chore(android): disable backup [T-803]` |
| T-804 | SMTP sendiri ⟨**OQ: penyedia SMTP, bisa berbayar**⟩ | PRD:451 | `docs/SUPABASE_SETUP.md` (tanpa kredensial) | T-204 | Email OTP terkirim lewat SMTP sendiri | uji manual | `docs: SMTP setup [T-804]` |
| T-805 | Prosedur backup DB ⟨**OQ-08**⟩ | PRD:452 | `docs/BACKUP.md` | T-203 | Backup dibuat **dan** restore diuji ke project terpisah | catatan uji restore | `docs: backup and restore procedure [T-805]` |
| T-806 | Uji NFR | PRD:157-161 | `docs/qa/nfr_report.md`, skrip seed 10.000 transaksi sintetis (dev saja, untuk satu akun uji) | Fase 7 | Halaman utama < 3 detik (4G normal, perangkat dicatat). Scroll daftar lancar dengan 10.000 baris. Font 200% tanpa overflow. Area sentuh ≥ 48 dp (Accessibility Scanner) | pengukuran + screenshot | `test: NFR evidence [T-806]` |
| T-807 | Regresi keamanan | PRD §8 | `docs/qa/security_review.md` | T-806 | Ulangi T-205. `get_advisors` bersih. `git grep` tanpa secret. Log tanpa token/OTP/URL bertanda tangan | output dilampirkan | `test: security regression [T-807]` |
| T-808 | Kebijakan privasi + hapus akun **hanya jika Play Store** ⟨**OQ-10, PRD harus diubah dulu**⟩ | PRD:453 | ditentukan setelah PRD diubah | OQ-10 | — | — | — |

Tes Fase 8 umumnya manual atau berbasis perangkat. Risiko utama: kehilangan keystore. Mitigasinya: backup keystore di dua lokasi aman di luar repo.

---

## 11. Keputusan yang masih membutuhkan approval

### 11.1 Dari audit (belum dijawab)

| ID | Keputusan | Usulan agent | Memblokir |
|---|---|---|---|
| AP-01 | Git: hubungkan ke `tegars5/sparetrack` | **Disetujui (D-008, 2027-01-01)** — selesai di `T-001` (`769ce1b`) | — |
| AP-02 | Setujui seluruh dependency di `pubspec.yaml` | **Disetujui (D-009, 2027-01-01)** | — |
| AP-03 | Ganti rujukan `Rules.md` di PRD:6 | **Disetujui (D-010, 2027-01-01)** | — |
| AP-04 | Struktur folder, profil di `auth`, use case dilewati | **Disetujui (D-011, 2027-01-01)** | — |
| AP-05 | Project `sparetrack` = environment dev | **Disetujui (D-012, 2027-01-01)** | — |
| AP-06 | Mekanisme config `--dart-define-from-file` | **Disetujui (D-013, 2027-01-01)** | — |
| AP-07 | Migrasi di `supabase/migrations/` | **Disetujui (D-014, 2027-01-01)** | — |
| AP-08 | Trigger signup sebelum verifikasi (S-1) | **Disetujui (D-018, 2027-01-01)**: Pilihan A (Opsi 2) — workshop & 9 kategori hanya dibuat saat `email_confirmed_at IS NOT NULL` (idempoten, migrasi terpisah `T-AP08-03`) | — |
| AP-09 | Kategori aktif dan tanggal hanya divalidasi di app (S-2) | Ikuti PRD (app-only) | T-502 |
| AP-10 | Folder platform non-Android | Biarkan | — |
| AP-11 | Klarifikasi PRD-Q01 – Q12 | Jawab sebelum fase terkait | T-304, T-306, T-502, T-603, T-604 |
| AP-12 | Perbarui dokumen status | Ya | T-004 |

### 11.2 Baru, muncul saat perencanaan

| ID | Keputusan | Opsi | Usulan agent | Memblokir |
|---|---|---|---|---|
| AP-13 | Tambah `flutter_localizations` (SDK Flutter, bukan pub.dev) | Tambah / tidak | **Disetujui (D-015, 2027-01-01)** | — |
| AP-14 | Mekanisme simpan/bagikan ekspor | `file_picker.saveFile` / `printing` / tambah `share_plus` | `file_picker.saveFile` (CSV+PDF) + `Printing.sharePdf`. Tanpa dependency baru | T-605 |
| AP-15 | Paginasi transaksi | Keyset / offset (`range`) | Keyset (stabil saat data baru masuk, cocok dengan index PRD) | T-501 |
| AP-16 | Durasi tombol "Urungkan" (PRD-Q04) | 4 detik / 5 detik / 10 detik. Hanya di sesi berjalan | 5 detik, hanya di sesi berjalan | T-504 |
| AP-17 | Strategi tes backend (OQ-09). Tambah `integration_test` (SDK) | pgTAP + stack lokal / SQL dalam transaksi rollback di project dev / branch Supabase (berbayar?) | SQL rollback di project dev + `integration_test` untuk alur aplikasi | T-205, T-308, T-507 |
| AP-18 | CI (OQ-06) | GitHub Actions / tidak ada dulu | Tunda sampai Git aktif. Usulkan setelah Fase 1 | — |
| AP-19 | Tanpa code generation | Tanpa / pakai `riverpod_generator`/`freezed` | **Disetujui (D-016, 2027-01-01)** | — |
| AP-20 | Kompresi foto nota | Tanpa / `imageQuality: 80, maxWidth: 1600` | Kompres agar hampir selalu < 5 MB | T-505 |
| AP-21 | DSH-2 termasuk bulan berjalan | Ya / tidak | Ya (6 bulan = bulan ini + 5 bulan lalu) | T-701 |
| AP-22 | Semantik pencarian catatan | Mengandung, tidak peka huruf besar/kecil / awalan | Mengandung, tidak peka huruf besar/kecil | T-501 |
| AP-23 | Login dengan email belum terverifikasi | Arahkan ke `/verify-email` + kirim ulang OTP / pesan generik saja | Arahkan ke verifikasi (hanya terjadi jika password benar, jadi kebocoran informasinya minimal) | T-305 |
| AP-24 | Nilai application ID rilis | contoh `id.<domain>.sparetrack` | Ditentukan pemilik | T-801 |
| AP-25 | Minimum Android SDK (OQ-05) | Default Flutter / nilai tertentu | Default Flutter. Tetapkan sebelum Fase 8 | T-801 |
| OQ-07 | Logging / crash monitoring provider | Debug logger lokal / layanan pihak ketiga | **Disetujui (D-017, 2027-01-01)**: debug logger lokal saja di MVP | — |
| OQ-11 | Penyedia SMTP sendiri untuk Supabase Auth (T-804, bisa berbayar) | Resend / Postmark / Brevo / SMTP lain | Ditentukan pemilik sebelum Fase 8 | T-804 |

> [!WARNING]
> **Keputusan minimal untuk memulai T-001:** AP-01. **Untuk memulai Fase 1:** AP-02, AP-04, AP-06, AP-19 (dan AP-13 untuk T-104).

---

## 12. Risiko lintas fase

| Risiko | Dampak | Mitigasi |
|---|---|---|
| SQL PRD gagal diterapkan apa adanya | Tahap 2 terhenti | Laporkan error persis, ajukan perubahan sebagai migrasi baru + update PRD (perlu approval) |
| Batas kirim email Supabase saat uji OTP | Tes auth terhambat | Hemat uji. SMTP sendiri (T-804) lebih awal jika perlu (berbayar?, approval) |
| Perubahan API `supabase_flutter` / `go_router` / Riverpod 3 | Kode tidak kompilasi | Verifikasi API dari source package versi terkunci di Pub cache sebelum menulis kode. Jangan upgrade tanpa approval |
| Data uji tercampur di project dev | Hasil tes tidak bersih | Akun uji khusus. Skrip SQL dalam transaksi rollback |
| Scope creep (contoh: impor CSV, tema gelap) | Melanggar PRD | Tolak. Catat di PRD §10 jika diminta |
| Tidak ada CI | Regresi tidak terdeteksi | Gate lokal wajib di setiap task. Usulkan CI (AP-18) |

---

## 13. Definition of Done per task

1. Requirement ID dan acceptance criteria terpenuhi **dengan bukti**.
2. `dart format`, `flutter analyze`, dan `flutter test` lolos (output dicatat).
3. Tes baru sesuai rencana task sudah ditulis dan lolos.
4. Diff ditinjau: tanpa secret, tanpa perubahan di luar scope, tanpa file generate yang tidak perlu.
5. Dokumentasi/status diperbarui jika relevan.
6. Laporan task: file yang berubah, perintah dan hasilnya, cek yang tidak dijalankan beserta alasannya, keputusan terbuka.
7. Commit dibuat **hanya** atas persetujuan. Hash dilaporkan hanya jika sudah terverifikasi.
