# Vacibulero: versi lengkap (Sprint 3)

Ganti isi `lib/` proyekmu dengan `lib/` di ZIP ini, salin `test/` dan `supabase_schema.sql`, lalu:

    flutter pub add supabase_flutter flutter_tts audioplayers
    flutter pub get
    flutter analyze
    flutter test

## Fitur yang sudah ada (seluruh backlog MVP)
- Splash, onboarding dwibahasa (bahasa panduan dan level), login Google (PB-10, PB-01)
- Tambah kata satu kolom dengan arti, jenis kata, IPA, contoh dan terjemahan otomatis (PB-02, PB-12)
- Pelafalan: tombol Listen memakai text-to-speech HP (PB-11)
- Treasury: cari, filter, urutan, detail, tambah dari hasil kosong (PB-03, PB-04)
- Explore: 3 tema x 3 level, flashcard, review singkat (PB-05, 06, 07)
- Review time: jadwal 3/7/14 hari, mastered setelah 3 jawaban benar berturut-turut (PB-08)
- Variasi kalimat: tiap review memakai kalimat yang belum pernah muncul (PB-17)
- Soal konteks dengan alasan benar dan salah, efek suara lembut (PB-09, PB-15)
- Streak, gems, target mingguan 20 kata, aktivitas mingguan, lencana (PB-13)
- Maskot gajah tumbuh 4 tahap dari kata dikuasai + streak (PB-14)
- Pengaturan: tampilan Auto/Light/Dark, bahasa panduan, Sound On/Off, reset data demo, logout (PB-15)
- Data tersimpan per akun di HP dan disinkronkan ke Supabase (tabel `user_data`)

## Setup satu kali

### 1. Supabase
1. Authentication, Providers, Google: aktifkan (langkah Google di bawah).
2. Authentication, URL Configuration, Redirect URLs: tambahkan `io.supabase.vacibulero://login-callback/`
   (untuk uji di browser tambahkan juga `http://localhost:3000`).
3. SQL Editor: jalankan isi `supabase_schema.sql` (membuat tabel `user_data` dengan keamanan per pengguna).
4. Isi `lib/core/supabase_config.dart` dengan Project URL dan kunci publik (anon/publishable).
   Jangan pernah memakai kunci `service_role`. Jika paketmu tidak mengenal `anonKey`, ganti nama
   parameter di `main.dart` menjadi `publishableKey`.

### 2. Google Cloud Console
1. OAuth consent screen: External. Selama status Testing, tambahkan Gmail kamu dan Gmail semua tester
   di Test users (atau Publish app).
2. Credentials, OAuth client ID, tipe Web application, Authorized redirect URI:
   `https://<project-ref>.supabase.co/auth/v1/callback`. Salin Client ID dan Client secret ke Supabase.

### 3. Android (`android/app/src/main/AndroidManifest.xml`)
Di dalam `<activity android:name=".MainActivity" ...>`:

    <intent-filter>
      <action android:name="android.intent.action.VIEW" />
      <category android:name="android.intent.category.DEFAULT" />
      <category android:name="android.intent.category.BROWSABLE" />
      <data android:scheme="io.supabase.vacibulero" android:host="login-callback" />
    </intent-filter>

Di dalam `<manifest>` (sejajar dengan `<application>`), untuk text-to-speech di Android 11 ke atas:

    <queries>
      <intent>
        <action android:name="android.intent.action.TTS_SERVICE" />
      </intent>
    </queries>

Pastikan ada `<uses-permission android:name="android.permission.INTERNET"/>`.

## Uji cepat (±10 menit)
1. Buka app, lihat splash dan onboarding, lalu masuk dengan Google.
2. Tambah kata "serendipity", tekan Listen.
3. Explore, Daily conversation Level 1: balik kartu, jawab review singkat, cek kata masuk Treasury.
4. Home, Start review, selesaikan sesi: cek gems, streak, dan maskot.
5. Profile: coba Dark, Sound, bahasa panduan, Reset demo data.
6. Untuk demo cepat: ubah `reviewIntervals` di `lib/viewmodels/words_viewmodel.dart` menjadi menit.

## Catatan jujur
- Kode ditulis tanpa bisa dikompilasi di lingkungan pembuatnya. Jalankan `flutter analyze` dan `flutter test`,
  lalu kirim error apa pun.
- Konten Explore baru 3 kata per set (27 kata). Strukturnya siap untuk lebih banyak: tambah kata di
  `lib/data/explore_content.dart` dan kalimat variasinya di `lib/data/sentence_variants.dart`.
- Kata yang diketik pengguna memakai kalimat dari kamus online; variasinya bergantung pada jumlah contoh yang
  tersedia. Bila habis, kalimat terlama dipakai ulang.
- Kata dari sebelum login (data "guest") tidak ikut ke akun. Akun baru mulai dari enam kata contoh
  (ubah `kSeedDemoWords` di `lib/data/word_repository.dart` menjadi false untuk akun kosong).
- Commit per isu Jira (SCRUM-n), satu cabang per fitur, supaya riwayat GitHub bertahap.
