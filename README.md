# Airloom · SwiftUI 0.1

Buka Airloom.xcodeproj di Xcode. Pilih scheme Airloom, pilih My Mac atau simulator iPhone atau iPad, lalu tekan Command + R. Tidak perlu paket tambahan. Target minimum macOS 14 dan iOS/iPadOS 17. Untuk perangkat fisik, pilih tim penandatanganan milikmu dan gunakan bundle ID yang tersedia.

## Jalur demo

1. Pilih Start Experience, coba C4 dan G4, lalu buka timeline.
2. Geser grafik, ketuk label waktu atau gunakan Previous dan Next. Tekan Play from here untuk memutar rangkaian. Pause menghentikan nada dan pulsa.
3. Tinjau pola. Di kuis, dengarkan empat pilihan dan temukan puncak pukul 14.00. Kembali dengan Return to Main Menu.
4. Dari Free Exploration, bandingkan dua kota atau ubah kepadatan titik di Atmosphere Lab.
5. Di Accessibility, ubah interval, matikan suara, atau sesuaikan pulsa pada iPhone yang mendukung. Pengaturan hanya berlaku selama sesi. Gerak partikel mengikuti Reduce Motion.

## Struktur

- AirloomApp.swift mengatur navigasi, kuis, kontrol dan sesi.
- Scene.swift menggambar panorama, partikel dan grafik yang dapat disesuaikan melalui VoiceOver.
- Samples.swift memisahkan contoh ISPU Jakarta dan PM2.5 antarkota.
- Feedback.swift menyintesis empat nada WAV dan mengatur pulsa iPhone.
- Assets.xcassets berisi logo, empat waktu, enam ilustrasi kota dan ikon. Desain asli proyek ada di [Figma](https://www.figma.com/design/R1c83Bihlhl95LQtoNkG5x/Airloom?node-id=6-2).

## Batas versi ini

Semua data adalah simulasi. Nada menunjukkan urutan nilai dalam empat sampel, bukan ambang kesehatan. Titik grafik berjarak sama menurut urutan sampel. Lab hanya mengubah jumlah partikel visual. Tidak ada login, pelacakan, koneksi jaringan atau penyimpanan riwayat. watchOS dan visionOS belum diimplementasikan.

Uji di Mac memakai Swift Command Line Tools dengan menjalankan sh Tests/check.sh dari direktori proyek. Ini memeriksa logika dan berkas audio tanpa mengeluarkan suara. Pengujian antarmuka Xcode, iPhone, iPad, VoiceOver dan haptic di perangkat fisik masih perlu dilakukan.

## Catatan pengembangan

Konsep dan arahan oleh Gusti Surya Aditama. AI membantu menyusun rancangan, ilustrasi, ikon, kode Swift, konfigurasi Xcode dan pengujian. Simpan catatan perubahan, kontribusi pribadi, lisensi aset serta penggunaan AI untuk pengungkapan saat pengajuan. Ini prototipe awal untuk dipelajari dan dikembangkan lebih lanjut.
# Airloom
