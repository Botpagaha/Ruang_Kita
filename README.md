# Ruang Kita (tahap 1: fondasi)

Isi paket ini: `supabase/schema.sql`, `pubspec.yaml`, dan folder `lib/`.
Folder `android/` tidak disertakan; dibuat oleh `flutter create` di langkah 3.

## 1. Siapkan Flutter di laptop Linux
Pasang Flutter SDK dan Android SDK (atau Android Studio), lalu:

```bash
flutter doctor        # ulangi sampai bagian Android toolchain hijau
```

Aktifkan Opsi pengembang dan USB debugging di HP-mu, sambungkan lewat kabel, cek dengan `flutter devices`.

## 2. Siapkan Supabase (akun milik Miftah)
1. Buat proyek di supabase.com (paket gratis).
2. **Authentication > Providers > Email**: matikan "Allow new users to sign up" (dan, supaya mudah, matikan "Confirm email").
3. **Authentication > Users > Add user**: buat dua akun (kamu dan pasangan) dengan email dan password.
4. **SQL Editor**: tempel isi `supabase/schema.sql`, lalu Run. Ini membuat tabel, aturan keamanan, dan data awal (tanggal jadian, dua ulang tahun).
5. **Project Settings > API**: catat Project URL dan kunci `anon public`.

Kunci `service_role` jangan pernah dipakai di aplikasi.

## 3. Buat proyek Flutter dan salin berkas
```bash
flutter create --org com.miftah --project-name ruang_kita --platforms android ruang_kita_app
cd ruang_kita_app
```
Salin `pubspec.yaml` (timpa) dan folder `lib/` dari paket ini ke `ruang_kita_app/`, lalu:

```bash
flutter pub get
```

**Penting untuk APK rilis:** buka `android/app/src/main/AndroidManifest.xml` dan tambahkan baris ini di dalam `<manifest>`, sebelum `<application>`. Tanpa ini, versi rilis tidak bisa terhubung ke internet (versi debug tidak apa-apa):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Di berkas yang sama, ubah `android:label` menjadi `Ruang Kita`.

## 4. Jalankan di HP
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://XXXX.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=ISI_KUNCI_ANON
```
Hasil yang benar: layar login muncul; masuk dengan salah satu akun; tampil tiga tab bawah (Beranda, Bucket list, Tanggal) berisi placeholder.

Cek juga: tutup aplikasi lalu buka lagi, kamu seharusnya tetap masuk.

## 5. Bangun APK (nanti, untuk kejutan)
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://XXXX.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=ISI_KUNCI_ANON
```
Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`.

## Catatan
- Kode ini belum dijalankan di mesin pembuatnya (tidak ada Flutter di sana). Kalau `flutter pub get` atau `flutter run` memberi galat, kirim pesannya ke Claude.
- Tahap 2 berikutnya: beranda dengan hitung hari sejak 10 Januari 2025 dan tanggal penting dengan hitung mundur.

---

# Tahap 2: beranda dan tanggal penting

Berkas baru: `lib/date_utils.dart`, `models.dart`, `repository.dart`, `app_data.dart`,
`screens/home_screen.dart`, `screens/dates_screen.dart`, `widgets/error_view.dart`,
dan `test/date_utils_test.dart`. `screens/home_shell.dart` diperbarui.
Tidak ada paket baru dan tidak ada perubahan di Supabase.

## Cara memasang (dari folder tempat kamu mengekstrak paket ini)
```bash
cp -r ruang_kita/lib/* ruang_kita_app/lib/
mkdir -p ruang_kita_app/test
cp ruang_kita/test/date_utils_test.dart ruang_kita_app/test/
rm -f ruang_kita_app/test/widget_test.dart   # berkas contoh bawaan, akan gagal karena merujuk MyApp
cd ruang_kita_app
flutter test                                 # tes logika tanggal, tidak butuh HP
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Cara mengecek
1. **Beranda:** tampil jumlah hari sejak 10 Januari 2025, rincian tahun-bulan-hari, dan tiga tanggal penting terdekat dengan hitung mundur. Tarik ke bawah untuk memuat ulang.
2. **Ikon kalender di kartu hari:** mengubah tanggal jadian; angka langsung ikut berubah.
3. **Tab Tanggal:** terlihat tiga data awal (hari jadian, dua ulang tahun). Tombol + menambah, ketuk item untuk mengubah atau menghapus.
4. **Dua akun:** tambah satu tanggal, keluar, masuk dengan akun kedua, tanggal itu harus muncul (cukup di HP-mu sendiri, karena ini kejutan).
# Ruang_Kita
