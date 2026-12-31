# SpareTrack

SpareTrack adalah aplikasi Android untuk membantu pemilik bengkel mencatat pendapatan dan pengeluaran, memantau ringkasan keuangan, serta membuat laporan berdasarkan periode.

> **Status:** Tahap fondasi / pengembangan awal. Status fitur harus diperbarui berdasarkan implementasi dan hasil verifikasi aktual.

## Ruang lingkup MVP

- Registrasi, verifikasi email, login, reset password, dan profil bengkel.
- Manajemen kategori pendapatan dan pengeluaran.
- Pencatatan, pencarian, filter, edit, dan soft delete transaksi.
- Lampiran foto nota.
- Dashboard pendapatan, pengeluaran, dan laba kas sederhana.
- Laporan PDF dan CSV.

Fitur di luar MVP tercantum dalam `PRD.md` dan tidak boleh dikerjakan tanpa persetujuan serta perubahan PRD.

## Teknologi

| Area | Teknologi |
|---|---|
| Mobile | Flutter |
| Backend services | Supabase |
| Authentication | Supabase Auth |
| Database | PostgreSQL |
| File storage | Supabase Storage |

Pilihan state management, routing, dependency injection, dan beberapa keputusan teknis lain masih menunggu persetujuan. Lihat `docs/DECISIONS.md`.

## Prasyarat

- Flutter SDK yang memenuhi constraint pada `pubspec.yaml`.
- Android SDK dan perangkat/emulator Android.
- Akun/proyek Supabase untuk pengembangan fitur backend.

Periksa versi SDK aktual dengan `flutter --version` dan `dart --version`.

## Menjalankan project

1. Salin `config/dev.example.json` menjadi `config/dev.json` (file ini diabaikan Git) lalu isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` milik project dev.
2. Jalankan perintah dasar:

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=config/dev.json
```

Jangan pernah menaruh `service_role` key atau secret key lain di aplikasi klien.

## Struktur dokumentasi

- `PRD.md` — kebutuhan produk dan acuan skema database.
- `CLAUDE.md` — instruksi utama untuk Claude Code.
- `.claude/rules/` — aturan engineering modular.
- `docs/ARCHITECTURE.md` — arsitektur dan status keputusan.
- `docs/DATABASE.md` — model data dan prinsip migrasi.
- `docs/SECURITY.md` — persyaratan keamanan.
- `docs/TESTING.md` — strategi QA.
- `docs/DECISIONS.md` — keputusan yang disetujui dan Open Decisions.
- `docs/IMPLEMENTATION_STATUS.md` — status berdasarkan bukti.

## Kontribusi dan perubahan

Perubahan produk harus sesuai PRD. Perubahan arsitektur atau keamanan yang berdampak besar memerlukan persetujuan pemilik project. Jangan commit file rahasia atau kredensial.
