# ProjectNexus

**Platform Team-Matching & Inkubator Proyek Kolaborasi Lintas Keahlian Siswa**

Prototipe aplikasi mobile berbasis Flutter yang membantu siswa membentuk tim proyek lintas keahlian, dengan guru pendamping yang meninjau setiap ide proyek sebelum rekrutmen anggota dibuka.

| | |
|---|---|
| Mata kuliah | Mobile Programming (UTS – Proyek Mandiri) |
| Pengembang | Ryan Anggara Deki – 2413025074 – PTI 2024B |
| Program studi | Pendidikan Teknologi Informasi, Universitas Lampung |
| Platform | Flutter 3.47 (Dart 3.13), target Android dan web |

## Unduh aplikasi

**[Unduh ProjectNexus v1.0.3 untuk Android (APK, 41 MB)](https://github.com/ryananggara123/Project_Nexus/raw/main/release/ProjectNexus-v1.0.3.apk)**

1. Buka tautan di atas dari HP Android (Android 7.0 ke atas), atau unduh di laptop lalu kirim berkasnya ke HP.
2. Buka berkas `ProjectNexus-v1.0.3.apk`. Jika diminta, izinkan **Instal aplikasi dari sumber tidak dikenal**.
3. Masuk sebagai guru dengan `budi.santoso@school.id` / `guru12345`, atau daftar akun siswa lewat tombol **Daftar**.

APK ini berlaku untuk prosesor ARM 32-bit dan 64-bit. Berkasnya tersimpan di folder [`release/`](release/).

## Latar belakang

Siswa yang ingin ikut lomba atau membuat proyek sering kesulitan menemukan rekan dengan keahlian yang saling melengkapi. Tim biasanya dibentuk dari teman dekat sehingga keahliannya seragam, dan ide proyek belum tentu didampingi guru. ProjectNexus mempertemukan pemilik ide dengan siswa lain berdasarkan keahlian, mewajibkan persetujuan guru pendamping sebelum proyek dipublikasikan, dan menyediakan ruang kerja tim.

## Fitur utama

| Fitur | Keterangan |
|---|---|
| Login dua peran (Firebase) | Akun disimpan di Firebase Authentication. Siswa masuk dengan email, NIM, atau username; guru dengan email sekolah. Siswa baru dapat mendaftar, sedangkan akun guru dibuat administrator. Sesi login tetap tersimpan setelah aplikasi ditutup. |
| Pengajuan proyek | Siswa mengajukan draf proyek dan memilih guru pendamping. Draf berstatus *menunggu tinjauan*. |
| Persetujuan guru (ACC) | Hanya guru yang dipilih yang dapat menyetujui atau menolak draf disertai masukan. Siswa dapat merevisi lalu mengirim ulang. |
| Feed rekrutmen | Hanya proyek yang disetujui dan rekrutmennya terbuka yang tampil. Tersedia pencarian dan filter keahlian. |
| Rekomendasi & ramah pemula | Feed diurutkan berdasarkan kecocokan keahlian, minat, dan waktu luang. Proyek pemula diberi label, langkah pertama, dan perkiraan jam per minggu. |
| Lamaran & seleksi anggota | Siswa melamar sekali per proyek. Ketua menerima atau menolak pelamar dan dapat menutup rekrutmen. Jumlah anggota tidak dibatasi. |
| Workspace tim | Papan tugas To-Do, In Progress, dan Done yang hanya dapat dibuka anggota tim dan guru pendamping. Tugas dapat ditambah, dipindah, diedit, dan dihapus. |
| Portofolio & progres anggota | Tugas yang selesai tercatat otomatis sebagai kontribusi di portofolio, dan Workspace menampilkan jumlah tugas selesai setiap anggota. |
| Foto karya | Karya portofolio dapat diberi foto dari kamera atau galeri (pemilih berkas di browser). Foto diperkecil, dibatasi 700 KB, lalu disimpan di database lokal dan di Firestore sehingga tampil di semua perangkat. Karya milik sendiri dapat diedit (termasuk mengganti atau menghapus foto) dan dihapus. |
| Profil | Profil yang diisi pengguna sendiri (bio, institusi, keahlian, minat, waktu luang) dan disimpan di dokumen akunnya di Firestore, dengan ringkasan kegiatan dan Riwayat Prestasi (hasil lomba beserta tombol unduh sertifikat). |
| Foto profil | Foto dari kamera atau galeri, tersimpan di Firestore dan tampil di semua avatar (anggota tim, pelamar, kartu proyek). |
| Keahlian umum | Keahlian dipilih dari tujuh kelompok (Umum, Seni & Budaya, Olahraga, Sains, Bahasa & Debat, Teknologi, Wirausaha) atau diketik sendiri, sehingga aplikasi dapat dipakai untuk lomba apa pun, bukan hanya lomba IT. |
| Papan Info Lomba | Menu **Lomba**: guru memasang info lomba (bidang, tingkat, tenggat, hadiah, tautan) dengan hitung mundur berwarna. Siswa dapat langsung membuat tim dari halaman detail lomba. |
| Hasil lomba, Prestasi Siswa, sertifikat | Ketua mengajukan hasil lomba (Juara 1–3, Harapan, Finalis, Peserta) beserta foto sertifikat resmi dari penyelenggara. Guru pendamping memverifikasi atau menolaknya; hanya hasil terverifikasi yang tampil di menu Lomba › Prestasi Siswa dan Riwayat Prestasi, dan setiap anggota dapat mengunduh sertifikat PDF. |
| Direktori Siswa | Siswa mencari rekan berdasarkan nama, keahlian, atau minat. Siswa dengan keahlian yang dibutuhkan proyek ditaruh paling atas, dan ketua dapat mengirim ajakan bergabung sebagai notifikasi. Siswa dapat menutup diri dari ajakan di Profil. |
| Langkah memulai | Daftar periksa enam langkah untuk siswa baru (melengkapi profil, memasang foto, melamar atau mengajukan proyek, bergabung tim, menyelesaikan tugas, menambah karya) dengan tombol menuju halaman terkait. Kartu ini hilang dari Beranda setelah semua langkah selesai. Aplikasi sengaja tidak memakai poin, level, atau lencana agar tetap berkesan formal. |
| Diskusi tim | Ruang obrolan per proyek di Workspace untuk ketua, anggota, dan guru pendamping, tersinkron realtime. |
| Sinkronisasi realtime | Proyek, lamaran, tugas Workspace, dan notifikasi disimpan di Cloud Firestore dan langsung muncul di perangkat lain tanpa memuat ulang. Database lokal (Hive) tetap menyimpan salinan sebagai cache offline. |
| Pusat notifikasi | Lonceng dengan lencana jumlah belum dibaca. Guru diberi tahu saat ada draf atau revisi baru; siswa saat proyeknya disetujui atau ditolak, ada pelamar baru, lamarannya diputuskan, atau mendapat tugas baru. Notifikasi yang tiba saat aplikasi terbuka muncul sebagai pesan singkat; di Android, notifikasi yang tiba saat aplikasi di latar belakang muncul di bilah notifikasi HP. |
| Aturan keamanan | `firestore.rules` membatasi akses sesuai peran: hanya pengguna yang masuk yang dapat membaca data, siswa tidak dapat menyetujui proyek atau mengubah perannya, dan notifikasi hanya dapat dibaca penerimanya. |
| Mode lokal | Bila Firebase tidak tersedia (misalnya Windows desktop), aplikasi tetap berjalan dengan akun dan data di database lokal. Kata sandi akun lokal disimpan sebagai hash SHA-256. |
| Admin sekolah | Peran ketiga di halaman masuk. Admin membuat akun guru (dengan kata sandi awal) dan menonaktifkan atau mengaktifkan kembali akun siswa dan guru. Akun nonaktif tidak dapat masuk dan tidak dapat menulis data. Admin pertama dibuat sekali lewat skrip langsung di database; setelah itu jalur tersebut tertutup oleh aturan keamanan. |
| Lupa kata sandi | Tautan di halaman masuk. Pengguna mengisi email, NIM, atau username, lalu Firebase mengirim tautan pembuatan kata sandi baru ke email akun (hanya untuk alamat email yang sungguhan). |
| Data dari database | Aplikasi tidak memuat data karangan. Proyek, lomba, guru pendamping (akun berperan guru), dan profil semuanya dibaca dari Firestore; data contoh hanya ada di `test/fixtures/` untuk pengujian. |

## Tangkapan layar

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-splash.png" width="180"><br>Splash</td>
    <td align="center"><img src="docs/screenshots/02-login.png" width="180"><br>Login</td>
    <td align="center"><img src="docs/screenshots/03-registrasi.png" width="180"><br>Registrasi siswa</td>
    <td align="center"><img src="docs/screenshots/04-beranda-siswa.png" width="180"><br>Beranda siswa</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/05-detail-proyek.png" width="180"><br>Detail proyek</td>
    <td align="center"><img src="docs/screenshots/06-ajukan-proyek.png" width="180"><br>Ajukan proyek</td>
    <td align="center"><img src="docs/screenshots/07-antrean-guru.png" width="180"><br>Antrean guru</td>
    <td align="center"><img src="docs/screenshots/08-kelola-pelamar.png" width="180"><br>Kelola pelamar</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/09-workspace.png" width="180"><br>Workspace</td>
    <td align="center"><img src="docs/screenshots/10-portofolio.png" width="180"><br>Portofolio</td>
    <td align="center"><img src="docs/screenshots/11-profil.png" width="180"><br>Profil</td>
    <td></td>
  </tr>
</table>

Tampilan pada layar lebar (navigasi samping):

<img src="docs/screenshots/12-layar-lebar.png" width="720">

## Teknologi

- **Flutter** dan **Dart** dengan widget Material 3
- **ChangeNotifier** untuk state alur proyek dan lamaran (`ProjectWorkflowStore`)
- **Firebase Authentication** untuk akun siswa dan guru
- **Cloud Firestore** untuk data bersama yang tersinkron realtime, dilindungi `firestore.rules`
- **Hive CE** sebagai database lokal dan cache offline (IndexedDB di browser, berkas di Android)
- **crypto** (SHA-256) untuk hash kata sandi akun siswa
- **image_picker** untuk mengambil foto karya dari kamera atau galeri
- **flutter_local_notifications** untuk notifikasi sistem Android
- **shared_preferences** untuk sesi login mode lokal
- **flutter_test** untuk unit test dan widget test

## Struktur proyek

```
lib/
├── main.dart                     # titik masuk: membuka Hive dan menghubungkan Firebase
├── firebase_options.dart         # konfigurasi Firebase (dibuat FlutterFire CLI)
├── core/
│   ├── cloud/                    # CloudStore: Firestore dan versi memori untuk pengujian
│   ├── media/                    # pengambil foto kamera/galeri (PhotoPicker)
│   ├── storage/                  # database lokal (LocalDatabase)
│   └── theme/                    # warna dan tema terpusat (AppTheme)
└── features/
    ├── auth/                     # splash, login, registrasi, sesi (AuthGate)
    │   ├── data/                 # layanan akun: lokal dan Firebase
    │   ├── models/  screens/  widgets/
    ├── dashboard/                # beranda, workspace, portofolio, profil
    │   ├── data/                 # pemindahan preferensi lama ke database akun
    │   ├── models/               # model, aturan alur proyek, rekomendasi
    │   ├── screens/
    │   └── widgets/
    ├── competitions/             # Info Lomba, Prestasi Siswa, sertifikat PDF
    ├── discussion/               # diskusi tim per proyek
    ├── getting_started/          # Langkah memulai untuk siswa baru
    ├── talent/                   # Direktori Siswa dan ajakan bergabung
    └── notifications/            # model, penyimpanan, dan pusat notifikasi
test/                             # 112 pengujian unit dan widget
firestore.rules                   # aturan keamanan Cloud Firestore
docs/screenshots/                 # tangkapan layar untuk README
```

Aturan bisnis (siapa boleh mengajukan, meninjau, melamar, menerima anggota, dan membuka Workspace) dipusatkan di `lib/features/dashboard/models/project_workflow_store.dart`, sehingga dapat diuji tanpa antarmuka dan tidak bisa dilewati dari halaman mana pun.

## Cara menjalankan

**Prasyarat:** Flutter SDK 3.47 atau lebih baru, Google Chrome (target web), atau Android emulator / perangkat Android dengan JDK 17 (target Android).

```bash
git clone https://github.com/ryananggara123/Project_Nexus.git
cd Project_Nexus
flutter pub get

# menjalankan di Chrome
flutter run -d chrome

# menjalankan di Android emulator
flutter emulators --launch Pixel_6
flutter run
```

Konfigurasi Firebase (`lib/firebase_options.dart` dan `android/app/google-services.json`) sudah disertakan untuk proyek Firebase `project-nexus-3477f`. Untuk memakai proyek Firebase sendiri, jalankan `flutterfire configure`, aktifkan login Email/Password, buat Cloud Firestore, lalu terapkan aturan keamanan dengan `firebase deploy --only firestore:rules`.

**Akun uji coba:**

| Peran | Cara masuk |
|---|---|
| Siswa | Daftar akun lewat tombol **Daftar**, lalu masuk dengan email, NIM, atau username dan kata sandi minimal 6 karakter. |
| Guru (Budi Santoso) | Pilih **Guru**, masuk dengan `budi.santoso@school.id` dan kata sandi `guru12345`. |
| Guru (Siti Rahmawati) | Pilih **Guru**, masuk dengan `siti.rahmawati@school.id` dan kata sandi `guru12345`. |

Untuk melihat sinkronisasi realtime, buka aplikasi di dua jendela browser (misalnya satu jendela biasa dan satu jendela penyamaran), lalu masuk sebagai siswa di satu jendela dan sebagai guru di jendela lainnya.

## Pengujian

```bash
flutter analyze   # analisis statis: No issues found
flutter test      # 112 pengujian: All tests passed
```

## Batasan prototipe

- Foto karya disimpan sebagai base64 di Firestore (bukan Firebase Storage yang memerlukan paket Blaze berbayar), sehingga ukurannya dibatasi 700 KB.
- Notifikasi sistem Android tampil selama aplikasi masih berjalan di latar belakang; notifikasi push saat aplikasi ditutup sepenuhnya memerlukan server (Cloud Functions) dan belum tersedia.
- Papan tugas satu proyek disimpan sebagai satu dokumen. Bila dua anggota mengubahnya pada saat yang sama, perubahan terakhir yang dipakai.
- Pengguna dikenali lewat nama lengkap di data proyek, sehingga nama siswa sebaiknya unik.
- Direktori Siswa hanya berisi siswa yang sudah membuka aplikasi versi terbaru.
- Akun guru dibuat admin dari aplikasi; email reset kata sandi hanya sampai ke alamat email yang benar-benar ada.
- Pesan diskusi tim dan papan tugas Workspace hanya dapat dibaca anggota tim dan guru pendampingnya. Pesan baru belum memunculkan notifikasi.
- Nama lengkap harus unik karena dipakai untuk mengenali pemilik proyek dan lamaran; pendaftaran dengan nama yang sudah dipakai ditolak.
- Ajakan bergabung yang sudah dikirim dicatat di perangkat pengirim, sehingga dari perangkat lain ajakan yang sama dapat terkirim lagi.
- Prototipe ini belum ditujukan untuk menyimpan data siswa yang sensitif.

## Progres pasca-UTS

| Minggu | Pekerjaan | Status |
|---|---|---|
| 1 | Database lokal (Hive CE) untuk proyek, lamaran, tugas Workspace, portofolio, dan akun siswa, beserta hash kata sandi dan pengujian persistensi | Selesai |
| 2 | Unggah foto karya portofolio dari kamera atau galeri, disimpan di database lokal | Selesai |
| 3–4 | Firebase Authentication dan sinkronisasi realtime Cloud Firestore dengan aturan keamanan, pusat notifikasi, edit dan hapus karya portofolio dan tugas Workspace, sinkronisasi karya beserta fotonya, dan notifikasi sistem Android | Selesai |
| 5–6 | Uji di HP Android, foto profil, desain ulang tampilan, keahlian non-IT, Papan Info Lomba, hasil lomba dan Hall of Fame, sertifikat PDF, Direktori Bakat, Misi Pemula dan level, serta diskusi tim | Selesai |
| 7 | Penyesuaian kesan formal: poin, level, dan lencana dihapus; Misi Pemula menjadi Langkah memulai; lencana profil menjadi Riwayat Prestasi; Hall of Fame menjadi Prestasi Siswa; Direktori Bakat menjadi Direktori Siswa; bahasa notifikasi dan warna emas dibuat lebih formal | Selesai |
| 8 | Semua data dibaca dari database: data contoh dipindahkan ke pengujian, guru pendamping diambil dari akun guru, profil disimpan di akun, tab Katalog prestasi dan proyek fiktif di Firestore dihapus | Selesai |
| 9 | Peran Admin sekolah (membuat akun guru, menonaktifkan akun) dan fitur Lupa kata sandi, dengan aturan keamanan yang membatasi admin hanya mengubah status akun | Selesai |
| 10 | Perbaikan akhir: privasi Diskusi Tim dan Workspace, pencegahan nama ganda, dan pembersihan data | Selesai |
| 11 | Verifikasi hasil lomba oleh guru pendamping dengan bukti foto sertifikat resmi | Selesai |

## Rencana menuju UAS

1. Uji ulang di HP Android untuk fitur Minggu 5–6.
2. Pengujian penerimaan bersama pengguna (siswa dan guru) serta perbaikan berdasarkan masukan.
3. Penyempurnaan tampilan dan aksesibilitas.
4. Persiapan presentasi dan dokumentasi akhir UAS.

## Penggunaan AI

Pengembangan aplikasi ini dibantu asisten AI. Rincian alat, pembagian peran, dan contoh prompt dijelaskan di [AI_DECLARATION.md](AI_DECLARATION.md).
