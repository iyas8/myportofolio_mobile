# MyPortofolio Mobile

[![CI](https://github.com/iyas8/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/iyas8/myportofolio_mobile/actions/workflows/main.yaml)

## Deskripsi Proyek

Proyek ini adalah aplikasi portofolio pribadi sederhana yang dibuat menggunakan Flutter dan dihubungkan dengan backend Django REST Framework (DRF). Aplikasi menampilkan informasi NPM, nama, dan kelas pemilik portofolio. Bagian Education sudah terhubung ke API Django, sehingga daftar dan detail Education dapat dilihat secara publik tanpa login, sedangkan formulir tambah Education mengirim data ke server menggunakan autentikasi token (khusus akun superuser). Formulir Experience tetap berupa formulir lokal yang memvalidasi isian dan menampilkan ringkasan melalui dialog.

- Repository Backend Django: https://github.com/iyas8/myportofolio
- URL Deployment Backend (PWS): https://muhammad-ilhami-myportofolio.pws.cs.ui.ac.id
- Endpoint API: `/api/v1/educations/`, `/api/v1/auth/token/`, dan `/api/v1/auth/logout/`

## Cara Menjalankan Proyek (Setup)

1. Pastikan Flutter SDK (`3.47.9`) dan IDE sudah terinstal di komputer.
2. Clone repository ini, lalu masuk ke folder proyek dengan perintah: `git clone https://github.com/iyas8/myportofolio_mobile.git` dan `cd myportofolio_mobile`.
3. Instal semua dependensi dengan menjalankan: `flutter pub get`.
4. Generate file serialisasi model (`*.g.dart`) dengan perintah: `dart run build_runner build --delete-conflicting-outputs`.
5. Periksa kode dan jalankan pengujian dengan perintah: `flutter analyze` dan `flutter test`.
6. Untuk menguji dengan server Django lokal (`python manage.py runserver`):
   - Pada emulator Android (default `http://10.0.2.2:8000`): `flutter run`
   - Pada Chrome: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`
7. Untuk membuat APK release yang mengarah ke backend PWS: `flutter build apk --release --dart-define=API_BASE_URL=https://muhammad-ilhami-myportofolio.pws.cs.ui.ac.id`.

---

### Assignment 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` dipakai supaya nama field camelCase di Dart seperti `startYear`, `endYear`, `isActive`, `starCount`, `isStarred`, dan `starredByNames` otomatis diubah menjadi `snake_case` sesuai serializer DRF tanpa perlu menyusun `Map<String, dynamic>` manual di widget. `@JsonKey(includeToJson: false)` dipakai agar field dari server seperti `id`, `star_count`, `is_starred`, dan `starred_by_names` tetap terbaca saat `fromJson`, tetapi tidak ikut dikirim saat `toJson()` pada request POST. Contoh bug yang dicegah pada model `Education` adalah salah ketik key seperti `'startYear'` yang akan ditolak DRF dengan status 400, serta error ketika `description` dari database bernilai `null` karena sudah diberi `@JsonKey(defaultValue: '')`.

2. `Future` pada `FutureBuilder` harus dibuat di `initState()` karena fungsi `build()` bisa dipanggil berkali-kali, misalnya saat ukuran layar berubah, keyboard muncul, atau state berubah. Jika pemanggilan `getEducations()` ditaruh langsung di dalam `build()`, request GET ke server akan dikirim berulang kali setiap kali widget di-build ulang. Sementara itu, `ApiClient` melempar `ApiException` daripada mengembalikan `null` pada status HTTP non-2xx supaya error masuk ke `snapshot.hasError` atau blok `try-catch` lengkap dengan `statusCode`-nya. Dengan begitu, aplikasi bisa membedakan data yang memang kosong dengan error seperti 401 (token tidak valid sehingga harus logout dan login ulang) atau 403 (akun bukan superuser).

3. `SessionAuthentication` di Django menyimpan sesi login melalui cookie di browser dan membutuhkan token CSRF untuk setiap request yang mengubah data. Sebaliknya, `TokenAuthentication` di DRF bersifat stateless karena klien cukup menukar username dan password ke `/api/v1/auth/token/`, menyimpan token di `AuthState`, lalu mengirim header `Authorization: Token <key>` tanpa cookie maupun CSRF. `myportofolio_mobile` memakai `TokenAuthentication` karena aplikasi mobile tidak mengelola cookie sesi dan CSRF seperti browser. `SessionAuthentication` tetap diaktifkan di urutan kedua pada backend Django supaya halaman web portofolio dan Django Admin tetap bisa memakai login berbasis session, sementara urutan pertama `TokenAuthentication` membuat request API tanpa token yang sah mengembalikan status 401.

4. Job `build` menjalankan proses CI memakai workflow `VeryGoodOpenSource/very_good_workflows`, yang di balik layar menyiapkan Flutter, menjalankan `flutter pub get`, menjalankan `setup` (`dart run build_runner build --delete-conflicting-outputs`), mengecek format kode dengan `dart format`, menjalankan `flutter analyze`, dan menjalankan `very_good test` beserta coverage. Job `build_apk` berjalan setelah `build` berhasil (`needs: build`) untuk meng-generate model, mem-build APK release dengan `API_BASE_URL`, lalu mengunggah hasilnya sebagai artifact `app-release-apk`. File `*.g.dart` dimasukkan ke `.gitignore` karena file tersebut hasil generate otomatis dari `education.dart`, sehingga tidak mengotori commit dan tidak memicu konflik saat merge. CI tetap bisa menganalisis dan mem-build aplikasi karena kedua job menjalankan `build_runner` lebih dulu sebelum proses analisis dan build.

### AI Disclosure

Tool yang digunakan: Gemini

Konteks Penggunaan: Saya menggunakan AI untuk melengkapi field model `Education` sesuai serializer Django, menampilkan seluruh field di halaman detail, memperbaiki alur login ulang saat error 401, membuat unit test `MockClient`, serta memperbaiki versi Flutter di workflow GitHub Actions

---

### Tugas 8

1. `Navigator.push()` menambahkan halaman baru ke dalam stack dan digunakan saat kartu Tambah Experience ditekan, sehingga pengguna dapat kembali dengan tombol Back. `Navigator.pushReplacement()` mengganti halaman yang sedang dibuka, misalnya saat berpindah dari formulir Experience ke Education melalui drawer. Sementara itu, `Navigator.pop()` menutup drawer atau halaman aktif. Pada halaman formulir, opsi Home menutup drawer lalu kembali ke halaman utama

2. `Scaffold` menjadi kerangka halaman, `AppBar` menampilkan judul, dan `Drawer` menyediakan navigasi yang sama pada halaman Home, Education, dan Experience. Warna utama diambil dari `Theme.of(context).colorScheme.primary`, sehingga AppBar dan header drawer menggunakan warna tema yang konsisten

3. Formulir menggunakan `Column` agar input tersusun dari atas ke bawah. `Padding` memberi jarak antarfield, sedangkan `SingleChildScrollView` membuat seluruh input dan tombol Simpan tetap dapat dijangkau saat layar sempit atau keyboard tampil

4. `GlobalKey<FormState>` digunakan untuk mengakses state dari Form. Setiap `validator` memeriksa input, lalu `validate()` menjalankan seluruh validasi saat tombol Simpan ditekan. Contohnya, judul yang kosong atau hanya berisi spasi akan ditolak. Memilih jenis keyboard saja tidak cukup karena keyboard hanya membantu cara memasukkan teks, bukan memastikan isian wajib sudah benar

### AI Disclosure

Tool yang digunakan: ChatGPT

Konteks Penggunaan: Saya menggunakan ChatGPT untuk membantu menyusun rancangan awal halaman Experience Form, navigasi, validasi dan widget test

---

### Tugas 7

1. Widget tree adalah susunan widget yang membentuk tampilan aplikasi Flutter. Widget dapat memiliki widget lain sebagai child. Widget yang berada di luar disebut parent, sedangkan widget di dalamnya disebut child. Contohnya, `MaterialApp` menjadi pembungkus utama `MyHomePage`, kemudian `Scaffold` menyusun bagian halaman seperti `AppBar` dan `body`. Di dalam `body`, terdapat widget lain untuk menampilkan kartu informasi dan kartu aksi

2. Widget yang digunakan dalam proyek ini terdiri dari widget bawaan Flutter dan widget yang dibuat sendiri. `MaterialApp` mengatur dasar aplikasi, `Scaffold` menjadi kerangka halaman, dan `AppBar` menampilkan bagian atas halaman. `Padding` mengatur jarak, `Column` dan `Row` menyusun widget secara vertikal dan horizontal, sedangkan `Center` menempatkan widget di tengah. `Card` dan `Container` digunakan untuk membuat kartu, `Text` menampilkan tulisan, dan `SizedBox` memberi jarak. `GridView` menyusun kartu aksi dalam bentuk grid. `Material` mengatur tampilan kartu aksi, `InkWell` mendeteksi sentuhan, `Icon` menampilkan ikon, dan `SnackBar` menampilkan notifikasi. Selain itu, `MyHomePage`, `InfoCard`, dan `ItemCard` merupakan widget yang dibuat sendiri untuk menyusun halaman, kartu informasi, dan kartu aksi

3. `MaterialApp` digunakan untuk mengatur dasar aplikasi, seperti judul, tema, warna dan halaman utama. Widget ini biasanya menjadi root widget karena menjadi pembungkus utama bagi halaman aplikasi, sehingga pengaturan tersebut dapat digunakan oleh widget di bawahnya

4. `StatelessWidget` digunakan ketika widget tidak perlu menyimpan data yang berubah selama interaksi. Sementara itu, `StatefulWidget` digunakan ketika tampilan perlu berubah mengikuti perubahan data atau keadaan. Pada proyek ini, `MyHomePage`, `InfoCard` dan `ItemCard` menggunakan `StatelessWidget` karena tampilannya tidak membutuhkan perubahan state internal. Jika nantinya aplikasi memiliki fitur seperti penghitung atau form yang memperbarui tampilan, `StatefulWidget` dapat digunakan

5. `BuildContext` adalah informasi mengenai posisi sebuah widget di dalam widget tree. Context digunakan untuk mengakses informasi dari widget lain yang berada di atasnya. Contohnya, `Theme.of(context)` digunakan untuk mengambil warna tema, `MediaQuery.of(context)` untuk mengetahui ukuran layar dan `ScaffoldMessenger.of(context)` untuk menampilkan SnackBar

6. Hot reload digunakan untuk menerapkan perubahan kode dengan cepat tanpa menjalankan ulang seluruh aplikasi, serta mempertahankan state yang sedang berjalan. Hot restart menjalankan ulang aplikasi dari awal sehingga state kembali seperti semula. Full restart diperlukan ketika perubahan tidak dapat diterapkan melalui hot reload atau hot restart, misalnya perubahan pada konfigurasi native atau plugin aplikasi

### AI Disclosure

Tool yang digunakan: ChatGPT

Konteks Penggunaan: Saya menggunakan ChatGPT untuk membantu memahami dan menyesuaikan implementasi widget pada `menu.dart`, serta memahami konsep widget tree, `StatelessWidget`, `StatefulWidget` dan `BuildContext`