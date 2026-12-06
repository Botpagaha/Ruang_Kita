# PRD — Ruang Kita

Oct 13, 2026 · @Miftah

## Ringkasan

Ruang Kita adalah aplikasi Android untuk dua orang, Miftah dan pasangannya, yang menggabungkan hitung hari bersama dan bucket list bersama dalam satu ruang privat. Nilai utamanya: setiap kali dibuka, keduanya langsung melihat sudah berapa hari bersama dan apa rencana berikutnya. Dibangun dengan Flutter, data dibagi lewat Supabase (paket gratis), dan dipasang langsung di kedua HP Android.

## Latar belakang & masalah

Miftah ingin aplikasi yang benar-benar dipakai berdua sehari-hari, bukan hadiah yang dilihat sekali lalu dilupakan. Dua kebutuhan yang ingin digabung: menghitung hari dan tanggal penting, serta mencatat hal-hal yang ingin dilakukan bersama.

Masalah yang ingin diselesaikan (asumsi, mohon dikoreksi):

- Tanggal penting dan daftar keinginan tersebar di chat, galeri, dan catatan HP.
- Aplikasi pasangan di pasaran tidak bisa disesuaikan dengan selera dan kebutuhan kami.
- Keinginan yang sudah terlaksana jarang didokumentasikan, padahal itu kenangan paling berharga.

Aplikasi buatan sendiri membuat data ada di proyek milik sendiri, tampilan bisa disesuaikan, dan fitur bisa ditambah bertahap.

## Tujuan & metrik keberhasilan

Versi 1 berhasil jika kedua orang memakainya rutin dan bucket list terisi serta terlaksana. Angka di bawah adalah usulan awal, bukan target mutlak.

| Tujuan | Ukuran keberhasilan |
| --- | --- |
| Dipakai rutin berdua | Kedua akun membuka aplikasi minimal 3 kali seminggu selama 4 minggu pertama |
| Bucket list hidup | Minimal 10 item ditambahkan dalam 2 minggu pertama, minimal 3 item ditandai terlaksana dalam 3 bulan |
| Nyaman di HP | Beranda tampil di bawah 3 detik di jaringan seluler dan aplikasi terpasang di kedua HP Android |
| Privat dan aman | Hanya 2 akun yang bisa masuk, registrasi publik dimatikan |

## Pengguna & skenario penggunaan

Ada dua pengguna dengan hak yang sama di dalam aplikasi. Perbedaannya hanya Miftah memegang akun Supabase dan mengelola sisi teknis (pembuatan akun login, pembaruan aplikasi). Aplikasi ini kejutan, jadi pasangan baru mengenalnya saat diberikan.

| Pengguna | Peran | Perangkat |
| --- | --- | --- |
| Miftah | Pembangun dan pengelola teknis, juga pengguna sehari-hari | HP Android, laptop Linux untuk pengembangan |
| Pasangan | Pengguna sehari-hari | HP Android |

Skenario utama:

- Membuka aplikasi di pagi hari dan melihat sudah hari ke berapa serta berapa hari lagi menuju tanggal penting berikutnya.
- Menambahkan tempat atau makanan yang ingin dicoba saat sedang ngobrol, dalam beberapa ketukan.
- Setelah suatu keinginan terlaksana, menandainya selesai, menulis catatan singkat, dan mengunggah foto.
- Menelusuri kembali daftar yang sudah terlaksana untuk bernostalgia.

## Ruang lingkup

Versi 1 fokus pada countdown, tanggal penting, dan bucket list. Fitur lain sengaja ditunda agar versi pertama cepat jadi dan benar-benar dipakai.

| Masuk versi 1 | Ditunda |
| --- | --- |
| Login untuk 2 akun | Registrasi publik dan banyak pasangan |
| Hitung hari sejak jadian di beranda | Notifikasi push |
| Tanggal penting dengan hitung mundur | Widget layar utama |
| Bucket list dengan status, kategori, dan catatan | Pencatat keuangan bersama |
| Pesan pembuka dan data awal (ulang tahun, isi bucket list) | Versi iPhone (iOS), ekspor album atau PDF |
| Aplikasi Flutter untuk Android dengan tampilan mobile | Foto, timeline lengkap, dan mode offline penuh (setelah kejutan) |

## Kebutuhan fungsional

Setiap kebutuhan punya kriteria penerimaan agar jelas kapan fitur dianggap selesai. Prioritas: M = wajib di versi 1, S = sebaiknya ada.

| ID | Kebutuhan | Kriteria penerimaan | Prioritas |
| --- | --- | --- | --- |
| A1 | Login dengan email dan password | Hanya akun yang sudah dibuat yang bisa masuk, tidak ada layar pendaftaran di aplikasi, pendaftaran publik dimatikan di Supabase | M |
| A2 | Sesi tetap aktif di HP | Pengguna tidak perlu login ulang selama sekitar 30 hari | M |
| C1 | Hitung hari sejak jadian | Beranda menampilkan jumlah hari, dan juga dalam format tahun, bulan, hari | M |
| C2 | Pengaturan tanggal jadian (nilai awal 10 Januari 2025) | Tanggal bisa diubah oleh kedua pengguna, hitungan langsung ikut berubah | M |
| C3 | Tanggal penting | Pengguna bisa menambah, mengubah, dan menghapus tanggal dengan judul dan opsi ulang tahunan, data awal: ulang tahun Miftah (24 Agustus 2006) dan pasangan (17 September 2006) | M |
| C4 | Hitung mundur tanggal penting | Beranda menampilkan tanggal penting terdekat dengan sisa hari, hari H diberi penanda khusus | M |
| B1 | Tambah item bucket list | Item punya judul, kategori (tempat, makanan, film, lainnya), dan catatan opsional, tersimpan dalam 3 ketukan atau kurang dari form | M |
| B2 | Tandai terlaksana | Item berubah status, tanggal terlaksana terisi otomatis dan bisa diubah, ada catatan kenangan | M |
| B3 | Foto pada item | Satu item bisa memiliki beberapa foto, ukuran dikecilkan otomatis saat diunggah | M |
| B4 | Filter dan pencarian | Daftar bisa disaring berdasarkan status dan kategori | S |
| B5 | Target tanggal | Item bisa diberi target waktu dan muncul di beranda bila sudah dekat | S |
| K1 | Timeline kenangan | Pengguna bisa menambah momen dengan tanggal, catatan, dan beberapa foto, tampil berurutan dari yang terbaru | S |
| K2 | Item terlaksana masuk timeline | Item bucket list yang selesai otomatis muncul di timeline | S |

Kebutuhan tambahan untuk kejutan: **P1 (M):** layar pesan pembuka dari Miftah yang muncul sekali saat aplikasi pertama kali dibuka. Kebutuhan B3 dan K1 sampai K5 dikerjakan setelah kejutan diberikan.

Rincian timeline lengkap, semua berprioritas S dan dikerjakan di tahap 6, setelah kejutan diberikan:

- **K3:** pencarian dan filter momen berdasarkan tahun atau bulan.
- **K4:** beberapa foto per momen, dengan tampilan slideshow.
- **K5:** kartu "hari ini setahun lalu" di beranda, tanpa notifikasi push.

## Kebutuhan non-fungsional

- **Android:** aplikasi Flutter untuk Android, tampilan dirancang untuk layar HP dengan tombol yang cukup besar untuk jempol.
- **Distribusi:** dibangun sebagai file APK dan dipasang langsung di kedua HP, tanpa Play Store. Pembaruan dilakukan dengan memasang APK baru.
- **Sinkronisasi:** perubahan di satu HP muncul di HP lainnya lewat Supabase, tanpa ekspor atau impor manual.
- **Keamanan:** data dikirim lewat HTTPS, akses dibatasi dengan aturan row-level security sehingga hanya dua akun yang bisa membaca dan menulis, pendaftaran publik dimatikan.
- **Privasi:** foto disimpan di bucket privat Supabase tanpa tautan publik, tanpa pelacak pihak ketiga.
- **Performa:** beranda tampil di bawah 3 detik di jaringan seluler, foto dikecilkan di HP sebelum diunggah.
- **Batas paket gratis:** database sekitar 500 MB dan penyimpanan file sekitar 1 GB ([sumber](https://www.koyeb.com/blog/top-postgresql-database-free-tiers-in-2026)). Proyek yang lama tidak aktif bisa dijeda ([sumber](https://swyftstack.com/blog/cheapest-postgresql-hosting-options)), jadi aplikasi perlu dibuka berkala.
- **Cadangan data:** ekspor database dan foto secara berkala, karena paket gratis tidak menjamin penyimpanan jangka panjang.
- **Zona waktu:** hitungan hari memakai zona waktu HP (WITA) agar pergantian hari tepat tengah malam lokal.

## Alur pengguna & halaman

Alur utamanya: login, lihat beranda, lalu bergerak ke bucket list atau timeline lewat navigasi bawah (bottom navigation) yang mudah dijangkau jempol.

| Halaman | Isi utama | Aksi utama |
| --- | --- | --- |
| Login | Form email dan password | Masuk |
| Beranda | Jumlah hari bersama, tanggal penting terdekat, beberapa item bucket list terbaru | Pindah ke bagian lain, tambah cepat |
| Bucket list | Daftar item dengan filter status dan kategori | Tambah, tandai terlaksana, buka detail |
| Detail item | Judul, catatan, status, foto, catatan kenangan | Ubah, unggah foto, hapus |
| Tanggal penting | Daftar tanggal dengan sisa hari | Tambah, ubah, hapus |
| Timeline | Momen berurutan dari terbaru, termasuk item yang sudah terlaksana | Tambah momen |
| Pengaturan | Tanggal jadian, nama panggilan, ganti password | Simpan |

## Model data

Skemanya sengaja kecil karena hanya ada satu pasangan. Tidak perlu tabel pasangan atau multi-tenant.

| Tabel | Kolom utama | Keterangan |
| --- | --- | --- |
| auth.users | id, email | Bawaan Supabase, dua akun dibuat manual di dashboard |
| settings | key, value | Tanggal jadian (10 Januari 2025) dan pengaturan lain |
| important\_dates | id, title, date, repeats\_yearly, created\_by | Tanggal penting dan ulang tahunan |
| bucket\_items | id, title, category, notes, status, target\_date, completed\_at, memory\_note, created\_by | Item bucket list, status: belum atau terlaksana |
| moments | id, title, date, body, created\_by | Momen di timeline |
| photos | id, bucket\_item\_id, moment\_id, path, caption, uploaded\_by | Foto di Supabase Storage, menempel ke satu item bucket list atau satu momen |

## Arsitektur & teknologi

Aplikasi Flutter di kedua HP Android terhubung langsung ke satu proyek Supabase yang menyimpan data, login, dan foto.

&#91;embedded content: arsitektur · 2 HP Android, 1 proyek Supabase\]

Tidak ada server sendiri yang perlu dirawat. Pilihan teknologi di bawah adalah usulan yang mudah diganti:

- **Aplikasi:** Flutter (Dart), target Android, dibangun sebagai APK.
- **Backend:** Supabase paket gratis, berisi PostgreSQL, Auth (email dan password), dan Storage untuk foto.
- **Akses data:** paket Flutter resmi Supabase, dengan row-level security agar hanya dua akun yang punya akses.
- **Foto:** dikecilkan di HP sebelum diunggah ke bucket privat.
- **Distribusi:** APK dipasang langsung ke kedua HP.
- **Tanpa hosting dan domain:** tidak perlu VPS maupun domain sendiri.

## Rencana rilis

Pengerjaan dibagi enam tahap berurutan, tiap tahap bisa dicoba berdua sebelum lanjut. Estimasi waktu belum diberikan karena bergantung pada waktu luang Miftah. Karena ini kejutan, tahap sebelum kejutan diuji di HP Miftah saja. Target kejutan: 10 Januari 2027, hari jadian ke-2.

1. **Fondasi:** proyek Flutter baru, proyek Supabase (tabel, aturan keamanan, dua akun), login, dan navigasi bawah. Selesai jika kedua akun bisa masuk dan pendaftaran publik mati (A1, A2).
2. **Countdown dan tanggal penting:** beranda, tanggal jadian dari pengaturan, tanggal penting dengan hitung mundur. Selesai jika C1 sampai C4 lolos.
3. **Bucket list:** tambah item, kategori, status terlaksana, dan catatan kenangan. Selesai jika B1 dan B2 lolos.
4. **Kejutan:** pesan pembuka (P1), isi data awal (tanggal jadian, dua ulang tahun, 5 sampai 10 rencana bucket list), ikon dan nama Ruang Kita, atur ekspor cadangan, bangun APK rilis, lalu Miftah memasang APK di HP pasangan.
5. **Foto (setelah kejutan):** pilih dari galeri, kecilkan di HP, unggah ke Storage, dan tampil pada item. Selesai jika B3 lolos.
6. **Timeline lengkap dan penyempurnaan (setelah kejutan):** timeline kenangan (banyak foto dan slideshow, pencarian dan filter, kartu hari ini setahun lalu), filter bucket list, dan target tanggal. Mencakup K1 sampai K5, B4, dan B5.

## Risiko dan pertanyaan terbuka

Risiko terbesar adalah aplikasinya jadi sepi karena hanya satu pihak yang aktif, sehingga pasangan perlu dilibatkan sejak awal.

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Pasangan jarang membuka aplikasi | Aplikasi sepi dan tidak terpakai | Karena kejutan, cari tahu selera pasangan secara halus sebelum membangun, lalu minta masukan setelah diberikan dan jaga beranda tetap ringan |
| Proyek Supabase gratis dijeda saat lama tidak aktif | Data gagal dimuat sampai proyek diaktifkan lagi | Buka aplikasi berkala, tahu cara mengaktifkan ulang proyek di dashboard |
| Batas paket gratis terlampaui | Unggahan foto gagal | Kecilkan foto sebelum diunggah, pantau pemakaian |
| Data hilang | Kenangan ikut hilang | Ekspor database dan foto secara berkala |
| Pembaruan lewat APK manual | Pasangan memakai versi lama | Miftah memasang pembaruan langsung di HP pasangan, tampilkan nomor versi di Pengaturan |
| Lingkup melebar | Proyek tidak selesai | Pegang lingkup versi 1, kerjakan fitur berprioritas S belakangan |

Pertanyaan terbuka:

- [ ] Nama aplikasi: Ruang Kita (sudah diputuskan, tinggal dipasang di ikon dan judul).
- [ ] Kapan kejutan diberikan? (Miftah sendiri yang memasang APK di HP pasangan.)
