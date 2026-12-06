# Tahap 4: kejutan

Berkas dalam zip ini hanya yang baru atau berubah. Isinya:

| Berkas | Status |
| --- | --- |
| `lib/screens/welcome_screen.dart` | baru: layar pesan pembuka |
| `lib/screens/home_shell.dart` | berubah: menampilkan pesan pembuka, ikon surat di Beranda |
| `lib/models.dart`, `lib/repository.dart`, `lib/app_data.dart` | berubah: membaca pesan pembuka dan menandai sudah dibaca |
| `pubspec.yaml` | berubah: menambah `flutter_launcher_icons` (paket pengembangan) |
| `assets/icon/icon.png`, `assets/icon/icon_foreground.png` | baru: ikon hati |
| `tools/prepare_android.sh` | baru: mengatur nama aplikasi dan izin INTERNET |
| `test/welcome_test.dart` | baru |

Tidak ada perubahan di Supabase.

## 1. Pasang berkas
Dari folder tempat kamu mengekstrak zip ini (berisi folder `ruang_kita_tahap4`):

```bash
cp -r ruang_kita_tahap4/* ruang_kita_app/
cd ruang_kita_app
bash tools/prepare_android.sh      # nama "Ruang Kita" + izin INTERNET (wajib untuk APK rilis)
flutter pub get
dart run flutter_launcher_icons    # membuat ikon hati
flutter test                       # semua tes harus lolos
```

`TAHAP4.md` ikut tersalin; boleh dihapus.

## 2. Tulis pesan pembuka
Pesan ini muncul satu kali di HP pasanganmu saat pertama kali masuk.
Selama isinya masih teks bawaan ("Isi pesan pembukamu..."), pesan **tidak** muncul otomatis, jadi tidak mungkin bocor setengah jadi.

Cara termudah: Supabase Dashboard > **Table Editor** > tabel `settings` > baris `welcome_message` > ubah kolom `value`.
Atau lewat **SQL Editor** (tanda kutip tunggal di dalam pesan ditulis dua kali, misalnya `aku sayang kamu, ''ya''`):

```sql
update public.settings
set value = 'Tulis pesanmu di sini.'
where key = 'welcome_message';
```

## 3. Isi bucket list awal
Di HP-mu sendiri, buka tab Bucket list dan tambahkan 5 sampai 10 rencana (tempat, makanan, atau film yang pernah kalian bicarakan). Supaya terasa personal, tambahkan beberapa catatan.

## 4. Coba di HP-mu
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://rfonoefazcsfbprltiym.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_VMIewEGdAUAgN3rTgHPe6A_iF66yN7y
```
- Setelah pesan pembuka diisi, pesan muncul layar penuh sekali saja per akun, lalu tombol **Masuk ke Ruang Kita** menutupnya.
- Ikon surat di pojok Beranda membuka pesan itu lagi kapan saja.
- Untuk mengulang tampilan pertama (misalnya setelah mengubah pesan), jalankan di SQL Editor:

```sql
delete from public.settings where key like 'welcome_seen:%';
```

**Penting:** jangan masuk dengan akun pasanganmu di HP-mu sebelum hari H. Pesan pembuka dianggap sudah dibaca per akun, dan akan terpakai. Kalau terlanjur, jalankan SQL di atas.

## 5. Bangun APK rilis
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://rfonoefazcsfbprltiym.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_VMIewEGdAUAgN3rTgHPe6A_iF66yN7y
```
Hasilnya: `build/app/outputs/flutter-apk/app-release.apk`.

Cek dulu APK rilis ini di HP-mu: `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
Pastikan bisa masuk dan data muncul. Kalau APK rilis tidak bisa terhubung tapi versi debug bisa, biasanya `prepare_android.sh` belum dijalankan.

## 6. Pasang di HP pasangan (hari H)
1. Pastikan akun pasanganmu sudah ada di Supabase (Authentication > Users). Catat email dan passwordnya.
2. Kirim `app-release.apk` ke HP-nya (kabel USB, atau kirim sebagai dokumen lewat WhatsApp atau Drive).
3. Buka berkasnya. Android akan meminta izin **memasang dari sumber tidak dikenal**; izinkan. Play Protect mungkin menampilkan peringatan karena aplikasi tidak dari Play Store; pilih **Install anyway** atau **Tetap instal**.
4. Buka Ruang Kita, masuk dengan akunnya. Pesan pembukamu muncul.

## 7. Cadangan data
Paket gratis Supabase tidak menyediakan cadangan yang bisa diunduh. Sebagai gantinya, setiap beberapa minggu: Table Editor > pilih tabel > **Export** > CSV, untuk tabel `bucket_items`, `important_dates`, dan `settings`. Simpan di laptopmu.
Buka aplikasi minimal sekali seminggu, karena proyek Supabase gratis bisa dijeda jika lama tidak aktif.
