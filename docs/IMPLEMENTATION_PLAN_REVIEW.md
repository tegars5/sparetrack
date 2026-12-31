# SpareTrack — Implementation Plan Validation Review

- **Tanggal validasi:** 2027-01-01
- **Dokumen yang divalidasi:** `docs/IMPLEMENTATION_PLAN.md` (v0.1 DRAFT)
- **Acuan validasi:** `PRD.md` (v1.0), `CLAUDE.md`, `.claude/rules/00`–`11`, `docs/DECISIONS.md`, `docs/PROJECT_AUDIT_REPORT.md`
- **Sifat validasi:** read-only terhadap kode, database, dependency, dan `docs/IMPLEMENTATION_PLAN.md`. Satu-satunya file yang dibuat adalah laporan ini.

---

## 1. Putusan kelayakan roadmap

**Status: LAYAK DENGAN SYARAT (Conditionally Ready).**

Roadmap 9 fase (Fase 0–8) sudah selaras dengan tahapan `PRD.md` §9, bebas dari fitur di luar scope MVP, dan menempatkan tata kelola/Git serta database/RLS pada urutan yang benar sebelum implementasi fitur.

Namun, **implementasi belum boleh dimulai** sebelum:
1. Keputusan blocking minimal disetujui oleh pemilik (`AP-01` untuk mulai `T-001`; `AP-02`, `AP-04`, `AP-06`, `AP-13`, `AP-19` untuk mulai Fase 1).
2. Masalah konkret pada `docs/IMPLEMENTATION_PLAN.md` yang ditemukan pada §3–§6 (terutama **bug urutan penghapusan `test/widget_test.dart`**, **rework invalidasi provider lintas fase**, **rework `ReportRepository`**, **ketidaklengkapan field/AC pada beberapa task**, dan **keputusan `OQ-07`/SMTP yang belum terdaftar**) dicatat atau diperbaiki atas persetujuan pemilik.

---

## 2. Matriks kecocokan Requirement PRD vs Task

| Area PRD | Requirement / Kriteria | Task di `IMPLEMENTATION_PLAN.md` | Status cakupan | Catatan |
|---|---|---|---|---|
| Tujuan MVP #1 | Catat 1 transaksi < 30 detik (`PRD.md:15`) | Tidak disebut eksplisit | **Parsial / terlewat** | Tidak ada uji waktu alur input transaksi di `T-507` atau `T-806` |
| Tujuan MVP #2–3 | Laba akurat & ekspor PDF/CSV (`PRD.md:16-17`) | `T-601`–`T-606`, `T-701`–`T-703` | Tercakup | — |
| Autentikasi | `AUTH-1` s.d. `AUTH-6` + 4 AC (`PRD.md:51-65`) | `T-102`, `T-108`, `T-202`, `T-204`, `T-205`, `T-301`–`T-308` | Tercakup penuh | — |
| Kategori | `CAT-1` s.d. `CAT-4` + 9 bawaan + 2 AC (`PRD.md:67-82`) | `T-202`, `T-205`, `T-401`–`T-403`, `T-502`, `T-506`, `T-602` | Tercakup | AC `T-403` belum lengkap untuk verifikasi Fase 4 (lihat §4) |
| Transaksi | `TRX-1` s.d. `TRX-6` + tabel field + 6 AC (`PRD.md:84-110`) | `T-105`, `T-501`–`T-507` | Tercakup | Skenario uji ganti foto & soft delete mempertahankan foto belum eksplisit di `Tes` `T-505` |
| Dashboard | `DSH-1` s.d. `DSH-4` + 2 AC (`PRD.md:112-122`) | `T-701`–`T-703` | Tercakup penuh | Ada isu rework di `T-701` (lihat §3) |
| Laporan | `RPT-1` s.d. `RPT-5` + 3 AC (`PRD.md:124-136`) | `T-105`, `T-601`–`T-606` | Tercakup | Ada tegangan dengan `rules/10-performance.md:5` untuk ekspor skala besar (lihat §3) |
| Navigasi & UI | Semua rute, 4 tab bawah, 4 kondisi UI (`PRD.md:138-153`) | `T-107`, `T-108`, seluruh screen fitur | Tercakup penuh | — |
| NFR | < 3 dtk 4G, 10.000 trx, 48 dp, font 200%, bukan warna saja, error ID (`PRD.md:155-161`) | `T-103`, `T-106`, `T-107`, `T-503`, `T-702`, `T-806` | Tercakup | `T-604` baru menguji PDF hingga 500 baris; belum menguji batas memori pada dataset besar |
| Database & RLS | SQL `PRD.md:169-406`, bucket `receipts`, grant kolom | `T-201`–`T-206` | Tercakup penuh | — |
| Keamanan | Tabel risiko & pengaturan Dashboard (`PRD.md:415-429`) | `T-003`, `T-101`, `T-204`, `T-205`, `T-505`, `T-603`, `T-807` | Tercakup penuh | — |
| Checklist rilis | 7 butir (`PRD.md:445-453`) | `T-109`, `T-801`–`T-808` | Tercakup penuh | `T-808` kondisional terhadap `OQ-10` dan perubahan PRD |

---

## 3. Pemeriksaan dependency & potensi pekerjaan berulang (rework)

Tidak ditemukan *circular dependency*, tetapi ditemukan **6 masalah dependency/urutan** yang dapat menyebabkan kegagalan gate atau pengerjaan ulang:

| ID | Prioritas | Lokasi di Plan | Temuan | Dampak | Rekomendasi perbaikan |
|---|---|---|---|---|---|
| **V-01** | **Tinggi (Gate blocker)** | `T-102` (baris 156, 159) vs `T-110` (baris 250) | `T-102` mengganti `lib/main.dart` (menghapus `MyApp`/counter) dan membuat `test/app_test.dart`, tetapi penghapusan `test/widget_test.dart` baru dijadwalkan di `T-110`. | `T-102` **pasti gagal** `flutter analyze` dan `flutter test` karena `test/widget_test.dart` masih menguji `MyApp` counter. | Hapus/ganti `test/widget_test.dart` langsung di `T-102`, bukan di `T-110`. |
| **V-02** | **Tinggi (Rework lintas fase)** | `T-502` (baris 486) & `T-504` (baris 504) vs Fase 6 & 7 | `T-502` dan `T-504` mewajibkan invalidasi provider **dashboard** dan **laporan** saat transaksi disimpan/dihapus. Pada Fase 5, provider laporan (Fase 6) dan dashboard (Fase 7) **belum ada**. | Memaksa kembali mengedit `T-502` dan `T-504` di Fase 6 dan Fase 7 (rework & coupling arah terbalik). | Buat sinyal mutasi bersama (mis. `transactionMutationVersionProvider` di `T-501`/`core`) yang di-`watch` oleh Fase 5, 6, dan 7. |
| **V-03** | **Sedang (Rework kontrak)** | `T-601` (baris 543) vs `T-701` (baris 594, 598) | `T-701` secara eksplisit menyatakan perlu memperluas `ReportRepository` (`T-601`) untuk menambah `getMonthlyTotals`, padahal RPC `public.get_monthly_totals` sudah ada sejak Fase 2. | Mengubah interface repository, implementasi, dan fake tes di dua fase terpisah. | Masukkan `getMonthlyTotals` sejak awal di `T-601` (atau pisahkan sebagai `MonthlyTotalsRepository` agar tidak mengubah kontrak `T-601`). |
| **V-04** | **Sedang (Tumpang tindih)** | `T-108` (baris 231) vs `T-302` (baris 363) | `T-108` menguji state `unverified` di `app_router_test.dart`, tetapi `T-302` baru mengubah `app_router.dart` untuk mengarahkan user `unverified` ke `/verify-email`. | Kepemilikan logika guard `unverified` ganda dan berisiko tes `T-108` ditulis ulang di `T-302`. | Tetapkan kontrak state auth (`AuthStatus: unauthenticated / unverified / authenticated`) sejak `T-108`; `T-302` cukup menghubungkan stream nyata dari Supabase tanpa mengubah logika redirect. |
| **V-05** | **Rendah (Rework kecil)** | `T-506` (baris 524–529) vs `T-501`/`T-502`/`T-503` | `T-506` ("penyesuaian `category_picker.dart` dan `transaction_tile.dart` bila perlu") mengulang aturan kategori nonaktif yang sudah menjadi AC `T-501` dan `T-502`. | Menyentuh file yang sama dua kali atau menjadi task kosong. | Gabungkan AC dan tesnya langsung ke `T-502` dan `T-503`, lalu verifikasi end-to-end di `T-507`. |
| **V-06** | **Rendah (Dependency implisit)** | `T-101` (baris 143) | `T-101` hanya mencantumkan `Dependency: T-003`, padahal bergantung pada persetujuan `AP-06` yang dicatat di `T-002`. | Urutan masih aman di jalur kritis, tetapi dependency tidak eksplisit. | Tambahkan `T-002, AP-06` ke dependency `T-101`. |

**Catatan tegangan aturan performa vs PRD pada ekspor (`T-601`, `T-604`, `T-605`):**
- `.claude/rules/10-performance.md:5` menyatakan *"Avoid loading all transactions for dashboard summaries or exports"*, sedangkan `PRD.md:136` mewajibkan *"Ekspor memuat semua transaksi pada periode itu, bukan hanya halaman pertama."*
- Sesuai urutan otoritas `CLAUDE.md` §2, **PRD lebih tinggi** daripada `.claude/rules/`. Namun karena `T-601` memuat semua baris ke memori dan `FilePicker.saveFile(bytes:)` memegang seluruh byte file di memori, **risiko OOM pada 10.000 transaksi** (untuk rentang "tahun ini" / "rentang bebas") perlu diuji di `T-806` (saat ini `T-604` baru menguji sampai 500 transaksi).

---

## 4. Task dengan Acceptance Criteria atau atribut belum lengkap

Sesuai standar perencanaan (10 atribut wajib per task: ID, tujuan, requirement, file, dependency, AC, tes, risiko/mitigasi, verifikasi, rencana commit), ditemukan kekurangan berikut:

### 4.1 Task yang belum memiliki Acceptance Criteria memadai

| Task | Lokasi | Kondisi aktual | Dampak |
|---|---|---|---|
| **T-808** | Baris 627 | Kolom AC, File, Verifikasi, dan Commit seluruhnya `—` (kosong), menunggu `OQ-10` dan perubahan PRD. | Wajar karena kondisional Play Store, tetapi harus tetap berstatus *placeholder/deferred*, bukan task siap eksekusi. |
| **T-403** | Baris 451–454 | AC hanya menulis *"kriteria PRD:81-82 ditandai pending sampai Fase 5–6"*. Tidak ada AC terukur untuk membuktikan `CAT-1`–`CAT-4` (tambah, ubah nama, tolak duplikat case-insensitive, aktif/nonaktif) di backend dev pada Fase 4. | Fase 4 bisa diklaim selesai tanpa bukti end-to-end CRUD kategori di Supabase. |
| **T-505** | Baris 514–521 | `Alur:` menyebut ganti foto (upload baru → update path → hapus lama) dan soft delete tidak menghapus foto, tetapi keduanya tidak punya test case eksplisit di bagian `Tes:`. | Risiko regresi pada pembersihan foto lama atau foto terhapus saat soft delete. |

### 4.2 Task yang kehilangan atribut wajib (format tidak seragam)

| Atribut yang hilang | Task terdampak | Catatan |
|---|---|---|
| **Tujuan** | `T-303`–`T-307`, `T-401`–`T-403`, `T-501`–`T-507`, `T-601`–`T-606`, `T-701`–`T-703` | Langsung melompat ke `Requirement` tanpa baris `Tujuan`. |
| **Dependency** | `T-403`, `T-507`, `T-606`, `T-703` | Task verifikasi fase tidak mencantumkan dependency eksplisit ke task-task dalam fasenya. |
| **Requirement** | `T-403`, `T-507`, `T-703` | Tidak mencantumkan ID requirement PRD yang diverifikasi (seharusnya `CAT-1..4`, `TRX-1..6`, `DSH-1..4`). |
| **Risiko / mitigasi** | `T-401`–`T-403`, `T-506`–`T-507`, `T-601`–`T-603`, `T-605`–`T-606`, `T-702`–`T-703`, serta per baris `T-801`–`T-808` | Fase 8 hanya merangkum risiko dalam 1 kalimat umum di bawah tabel. |
| **Verifikasi** | `T-401`–`T-403`, `T-501`–`T-507`, `T-601`–`T-606`, `T-701`–`T-703` | Tidak menuliskan perintah/cara verifikasi per task (meski ada gate global di §0). |
| **Tes** | `T-308`, `T-403`, `T-507`, `T-703`, `T-801`–`T-808` | Sebagian hanya tersirat di kolom `File` atau 1 kalimat umum. |

---

## 5. Pemeriksaan ruang lingkup (Scope Creep Check)

Diperiksa terhadap seluruh daftar pengecualian di `PRD.md:37-47`:
- **Tidak ditemukan fitur di luar scope PRD.** Tidak ada stok/inventaris, pelanggan/kendaraan/antrean, invoice/utang/pajak, akun karyawan/role/multi-cabang, mode offline, impor CSV, payment gateway/push/chat/AI, login Google/HP, tema gelap, maupun multi-bahasa.
- `file_picker` dibatasi hanya untuk `saveFile(bytes:)` (ekspor CSV/PDF, `T-605`), bukan impor CSV.
- `T-808` (kebijakan privasi & hapus akun) dikunci oleh syarat perubahan PRD terlebih dahulu sesuai `PRD.md:453`.

---

## 6. Keputusan yang masih membutuhkan approval

Seluruh `AP-01` s.d. `AP-25` di `docs/IMPLEMENTATION_PLAN.md` §11 **masih terbuka** karena belum ada persetujuan tertulis pemilik di `docs/DECISIONS.md`. Selain itu, ditemukan **2 keputusan terbuka yang belum tercatat di tabel §11**:

| ID / Sumber | Keputusan yang terlewat di §11 Plan | Dampak |
|---|---|---|
| **OQ-07** (`docs/DECISIONS.md:27`) | Penyedia logging / crash monitoring (atau keputusan eksplisit "tanpa crash reporting pihak ketiga di MVP, hanya debug logger lokal"). | `T-106` membuat `app_logger.dart` tanpa persetujuan resmi atas `OQ-07`. |
| **SMTP provider** (`T-804`, baris 623) | Penyedia SMTP sendiri untuk Supabase (berpotensi layanan berbayar; `CLAUDE.md` §3 mewajibkan approval layanan berbayar). | Disebut di tabel Fase 8 tetapi tidak punya ID `AP-xx` di §11. |

### Pengelompokan keputusan berdasarkan urgensi

1. **Wajib sebelum `T-001` (memulai pekerjaan):**
   - `AP-01`: Strategi Git (hubungkan ke `tegars5/sparetrack` atau `git init` baru).
2. **Wajib sebelum Fase 1 (`T-101`–`T-110`):**
   - `AP-02` (dependency set termasuk `flutter_riverpod`, `go_router`, `file_picker`, `printing`), `AP-03` (rujukan `Rules.md` di `PRD.md:6`), `AP-04` (struktur folder, profil di `auth`, tanpa `usecases`), `AP-06` (`--dart-define-from-file`), `AP-12` (update dokumen status), `AP-13` (tambah SDK `flutter_localizations`), `AP-19` (tanpa code-gen), dan **`OQ-07`** (logging/crash reporting untuk `T-106`).
3. **Wajib sebelum Fase 2 (`T-201`–`T-206`):**
   - `AP-05` (project `sparetrack` sebagai dev), `AP-07` (Supabase CLI vs MCP), `AP-08` (trigger signup sebelum verifikasi), `AP-17` (strategi tes backend & `integration_test`).
4. **Dapat diputuskan bertahap sebelum fase fitur terkait:**
   - Fase 3: `AP-11` (`PRD-Q01`), `AP-23`.
   - Fase 5: `AP-09`, `AP-11` (`PRD-Q03`, `Q06`, `Q09`), `AP-15`, `AP-16`, `AP-20`, `AP-22`.
   - Fase 6: `AP-11` (`PRD-Q07`, `Q08`, `Q12`), `AP-14`.
   - Fase 7: `AP-21`.
   - Fase 8: `AP-24`, `AP-25`, `OQ-08` (backup), `OQ-10` (target distribusi/Play Store), penyedia SMTP (`T-804`).
   - Non-blocking: `AP-10`, `AP-18`.

---

## 7. Rekomendasi Task Pertama

- **Task pertama:** **`T-001` — Aktifkan version control** (setelah `AP-01` disetujui).
- **Alasan:**
  1. Memblokir semua task lain secara aturan (`CLAUDE.md` §6 dan `.claude/rules/09-git-workflow.md` mewajibkan `git status` dan inspeksi diff sebelum mengedit file apa pun).
  2. Memberi baseline snapshot dan mekanisme rollback yang aman sebelum mengubah `PRD.md`, `docs/DECISIONS.md`, `.gitignore`, atau kode aplikasi.
  3. Menutup risiko P0 `R-01` dan konflik `K-07` (hubungan dengan repo publik `tegars5/sparetrack`) sejak awal.
- **File yang akan terdampak:**
  - `.git/` (direktori metadata Git baru).
  - Tidak ada perubahan pada source code, `pubspec.yaml`, database, maupun dokumen yang sudah ada.
  - Jika memilih menghubungkan ke `tegars5/sparetrack`, perbandingan dilakukan dulu di folder terpisah (`git diff --no-index`) agar tidak ada file lokal yang tertimpa.
