# Kit Pengembang SanagiOS (sanagi-sdk)

Kit resmi untuk membuat game edukasi bagi **SanagiOS**, sistem laptop belajar untuk anak
usia 3–15 tahun. Game ditulis dalam **Lua 5.4**, dikembangkan dan diuji di simulator yang
disertakan, lalu dikemas menjadi paket `.sanagi` untuk dikirim ke Game Store SanagiOS.

Kit ini berisi:

- Alat baris perintah **`sanagi`** (membuat, menjalankan, memeriksa, dan mengemas game).
- **Simulator** SanagiOS (menjalankan game di komputer pengembang; mandiri, tanpa pustaka tambahan).
- **Dokumentasi**: kontrak API, panduan kreator, dan EULA.
- **Contoh game** siap jalan.

Model pemrograman mengikuti gaya LÖVE: SanagiOS menyediakan panggung (layar, mesin gambar,
suara, masukan, dan pembatas sumber daya), sedangkan seluruh isi game — tokoh, latar, tata
letak, dan logika — dibawa oleh game melalui Lua. Setiap frame, game melukis ulang seluruh
layar dari keadaannya.

---

## Daftar isi

1. [Persyaratan sistem](#persyaratan-sistem)
2. [Instalasi](#instalasi)
3. [Perintah `sanagi`](#perintah-sanagi)
4. [Memulai cepat](#memulai-cepat)
5. [Struktur proyek game](#struktur-proyek-game)
6. [Berkas `info.lua`](#berkas-infolua)
7. [Ringkasan API game](#ringkasan-api-game)
8. [Batas dan sandbox](#batas-dan-sandbox)
9. [Menguji game](#menguji-game)
10. [Mengemas game](#mengemas-game)
11. [Mengirim game ke Store](#mengirim-game-ke-store)
12. [Contoh](#contoh)
13. [Versi API dan kompatibilitas](#versi-api-dan-kompatibilitas)
14. [Dokumentasi lengkap](#dokumentasi-lengkap)
15. [Lisensi](#lisensi)
16. [Pemecahan masalah](#pemecahan-masalah)

---

## Persyaratan sistem

| Platform | Dukungan | Keterangan |
| --- | --- | --- |
| Linux x86-64 | Didukung | glibc 2.35 atau lebih baru (Ubuntu 22.04+, Debian 12+, dan turunannya). |
| Windows x64 | Didukung | Windows 10 atau 11. |
| macOS | Belum didukung | Direncanakan; biner macOS belum tersedia. |

Simulator dan alat `sanagi` bersifat **mandiri**: seluruh pustaka (SDL2, Lua 5.4, SQLite,
libzip, FFmpeg) sudah dilebur ke dalam biner. Tidak ada pustaka sistem, runtime, atau
interpreter Python yang perlu dipasang. Kebutuhan ruang penyimpanan setelah terpasang
sekitar 20 MB.

## Instalasi

Pemasang mengunduh alat `sanagi` dan simulator dari halaman
[Releases](https://github.com/programmer-iq6-plus/sanagi-sdk/releases), memverifikasi
SHA-256 setiap berkas, memasang simulator beserta contoh dan dokumen ke folder pengguna,
lalu menaruh perintah `sanagi` pada PATH.

**Linux (bash/sh):**

```sh
curl -fsSL https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.sh | sh
```

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.ps1 | iex
```

Lokasi pemasangan:

| Komponen | Linux | Windows |
| --- | --- | --- |
| Perintah `sanagi` | `~/.local/bin` (ditambahkan ke PATH) | `%LOCALAPPDATA%\sanagi-sdk\` (ditambahkan ke PATH) |
| Simulator, contoh, dokumen | `~/.sanagi-sdk/` | `%LOCALAPPDATA%\sanagi-sdk\` |

> **Simpan game di folder sendiri**, misalnya `~/game-sanagi` atau `Documents\game-sanagi`,
> bukan di dalam folder kit di atas. Folder kit adalah milik pemasang.

**Memperbarui kit:** jalankan perintah pemasang yang sama. Pemasang hanya menimpa berkas milik
kit; berkas lain di folder itu dan data simpanan simulator tidak disentuh. Contoh atau dokumen
bawaan yang pernah diedit disalin dulu ke folder `cadangan/`. Tutup simulator sebelum memperbarui.

> Pemasang yang diunduh sebelum pembaruan ini **menghapus seluruh folder kit** saat memasang
> ulang. Selalu pakai perintah satu-baris di atas, jangan salinan pemasang lama.

Folder pemasangan dapat diatur lewat variabel lingkungan `SANAGI_HOME` (dan `SANAGI_BIN` di
Linux). Setelah instalasi, **buka terminal baru** agar PATH termuat, lalu verifikasi:

```sh
sanagi baru game-pertamaku
sanagi jalan game-pertamaku
```

## Perintah `sanagi`

Seluruh alur kerja dijalankan melalui satu perintah. Sintaksnya identik di Linux dan Windows.

| Perintah | Fungsi |
| --- | --- |
| `sanagi baru <nama> ["Judul"]` | Membuat folder game baru dari templat. `<nama>` menjadi nama folder; `"Judul"` opsional untuk kartu game. |
| `sanagi jalan <folder>` | Menjalankan game di simulator dengan muat-ulang otomatis setiap berkas disimpan. |
| `sanagi jalan <folder> --meter` | Sama, ditambah meteran: FPS, jeda antar-frame, waktu Lua dan lukis, memori gambar dan Lua. |
| `sanagi jalan <folder> --ukuran LxT` | Sama, dengan ukuran jendela lain, mis. `--ukuran 1872x1177`. |
| `sanagi cek <folder>` | Memeriksa game terhadap aturan SanagiOS (lihat [Menguji game](#menguji-game)). |
| `sanagi bungkus <folder>` | Mengemas game menjadi paket `<nama>.sanagi`. |

## Memulai cepat

```sh
sanagi baru hitung_apel "Hitung Apel"   # buat proyek baru
sanagi jalan hitung_apel                # jalankan di simulator
sanagi cek hitung_apel                  # periksa sebelum dibagikan
sanagi bungkus hitung_apel              # hasilkan hitung_apel.sanagi
```

Menjalankan contoh bawaan (lihat [Contoh](#contoh)):

```sh
# Linux
sanagi jalan ~/.sanagi-sdk/contoh/hitung_buah
# Windows (PowerShell)
sanagi jalan $env:LOCALAPPDATA\sanagi-sdk\contoh\hitung_buah
```

## Struktur proyek game

Folder game minimal berisi `info.lua` dan `main.lua`. Berkas aset bersifat opsional dan
dikelompokkan per jenis.

```
hitung_apel/
  info.lua      # metadata game (wajib)
  main.lua      # kode game (wajib)
  icon.png      # ikon kartu game (opsional)
  gambar/       # berkas PNG (opsional)
  suara/        # berkas WAV (opsional)
  video/        # berkas video, mis. .mpg (opsional)
```

Aturan penamaan folder game: hanya huruf kecil, angka, dan garis bawah (`_`), maksimum
48 karakter. Contoh: `hitung_apel` (bukan `Hitung Apel`).

Berkas gambar dan suara dicari berurutan di `<game>/<berkas>`, lalu
`<game>/gambar|suara/<berkas>`, lalu aset bawaan SanagiOS. Nama berkas yang mengandung
`..` atau diawali `/` ditolak.

## Berkas `info.lua`

`info.lua` mengembalikan tabel metadata. Bidang utama:

| Bidang | Wajib | Keterangan |
| --- | --- | --- |
| `nama` | Ya | Judul game pada kartu desktop. |
| `deskripsi` | Ya | Deskripsi singkat. |
| `jenjang` | Ya | Rentang usia sasaran. |
| `topik` | Ya | Salah satu topik yang dikenal desktop (mis. `bahasa`, `matematika`, `sains`, `logika`). |
| `versi` | Ya | Versi game. |
| `api` | Ya | Harus `7` atau lebih tinggi. |
| `izin` | Tidak | Daftar izin, mis. `{ "internet" }` untuk video dari `https://`. |

Spesifikasi lengkap bidang `info.lua`, aturan `api`, dan daftar izin ada di
[`dokumen/API_GAME.md`](dokumen/API_GAME.md) bagian 2.

## Ringkasan API game

Kode game berpusat pada dua pemanggilan balik: `saat_gambar(fn)` yang melukis satu frame,
dan `setiap_frame(fn)` yang memperbarui keadaan. Panggung berukuran `LEBAR` × `TINGGI`
(1024 × 600 piksel), titik (0,0) di kiri atas, warna dalam format `0xRRGGBB`.

API versi 8 mencakup kategori berikut (daftar fungsi lengkap di
[`dokumen/API_GAME.md`](dokumen/API_GAME.md) bagian 3):

| Kategori | Cakupan |
| --- | --- |
| Keadaan gambar | warna, huruf, ketebalan garis, mode campur warna. |
| Melukis | kotak, lingkaran, garis, teks, gambar (hanya di dalam `saat_gambar`/`gambar_ke`). |
| Kamera | geser, putar, skala, simpan/pulihkan. |
| Gambar dan kanvas | muat gambar, potong sprite sheet, kanvas luar layar, lepas gambar dari memori (`lepas_gambar`, sejak API 8). |
| Tulisan | ukuran huruf dan perataan teks. |
| Suara | memutar WAV dari folder game atau suara bawaan. |
| Video | memutar `.mpg` lokal atau video `https://` (dengan izin `internet`). |
| Waktu dan masukan | `nanti()`, keyboard, sentuhan/mouse, kursor. |
| Simpan progres | kunci-nilai, daftar, papan juara, dan progres Laporan Belajar (SQLite per game). |

Untuk tutorial bertahap dengan contoh kode, lihat
[`dokumen/PANDUAN_KREATOR.md`](dokumen/PANDUAN_KREATOR.md).

## Batas dan sandbox

SanagiOS menjalankan game dalam sandbox dengan batas sumber daya (rincian di
[`dokumen/API_GAME.md`](dokumen/API_GAME.md) bagian 4):

- Satu bagian kode maksimum 1 detik; eksekusi `main.lua` dari atas ke bawah maksimum 3 detik.
- Memori maksimum 32 MB per game.
- Maksimum 4000 perintah gambar per frame.
- Kuota penyimpanan 1 MB per game.

Game **tidak dapat** membaca atau menulis berkas, membuka koneksi jaringan sendiri, atau
menjalankan program lain. Satu-satunya akses internet adalah pemutaran video dari `https://`
dengan izin `internet` yang disetujui orang tua. Pekerjaan berat harus dipecah dengan
`nanti()` atau `setiap_frame()`.

## Menguji game

```sh
sanagi cek <folder>
```

Pemeriksa memvalidasi nama folder, isi `info.lua`, kesalahan sintaksis di `main.lua`,
pemakaian fungsi terlarang, dan berkas yang tidak diizinkan. Keluaran membedakan dua tingkat:

- **MASALAH** — wajib diperbaiki sebelum game dikemas.
- **PERINGATAN** — sebaiknya diperbaiki.

Untuk memeriksa kelancaran, jalankan `sanagi jalan <folder> --meter`. SanagiOS berputar sekitar
30 kali per detik, jadi FPS sekitar 30 sudah penuh. Bila FPS bagus tetapi gerakan tersendat, lihat
"Supaya gerakan mulus" di [`dokumen/PANDUAN_KREATOR.md`](dokumen/PANDUAN_KREATOR.md).

Game harus lolos tanpa MASALAH (idealnya `0 masalah, 0 peringatan`) sebelum dikirim ke Store.

## Mengemas game

```sh
sanagi bungkus <folder>
```

Perintah ini menghasilkan `<nama>.sanagi`, satu berkas berisi seluruh berkas game beserta
manifes ukuran dan sidik jari (SHA-256) tiap berkas. SanagiOS menolak paket yang isinya
berubah setelah dikemas.

Paket yang dibuat kreator **belum** bersegel penerbit. Segel diberikan oleh pengelola Store
saat peninjauan; kreator tidak memerlukan kunci penanda tangan apa pun. Untuk pengembangan
sehari-hari, cukup jalankan folder game di simulator — pengemasan hanya diperlukan saat
mengirim ke Store.

## Mengirim game ke Store

Game dikirim ke Game Store SanagiOS melalui Pull Request ke repositori
[`sanagi-store`](https://github.com/programmer-iq6-plus/sanagi-store) (lihat `CONTRIBUTING.md`
di repositori tersebut). Ringkas alurnya:

1. Kirim **sumber** game (skrip Lua + aset) ke `kiriman/<nama_game>/`, bukan paket `.sanagi`
   atau berkas hasil build.
2. CI menjalankan pemeriksaan dasar (struktur, ukuran, versi API, jenis berkas).
3. Pengelola Store menjalankan simulator untuk pemeriksaan penuh dan meninjau isi game.
4. Jika lolos, pengelola mengemas, menyegel, dan memasukkan game ke katalog.

Saat ini pengiriman berstatus **beta tertutup**: hanya kreator terdaftar yang kirimannya
diproses.

## Contoh

Contoh lengkap tersedia di `~/.sanagi-sdk/contoh/` (dan di [`contoh/`](contoh) pada
repositori ini):

| Contoh | Isi |
| --- | --- |
| `hitung_buah` | Game kuis: layar judul, soal acak, masukan sentuh dan keyboard, suara, efek kamera, bintang tersimpan, papan juara, dan progres Laporan Belajar. |
| `jalan_jalan` | Game panggung: tokoh sprite sheet, kamera mengikuti, latar dilukis ke kanvas, pencahayaan siang/malam, dan modul balon kata terpisah. |
| `nonton_video` | Playlist video: `.mpg` dan `.mp4`, putar/jeda, lompat, garis waktu, serta contoh video internet. |

## Versi API dan kompatibilitas

Kit ini menyasar **API game versi 8** (Edisi Stabil dimulai dari API 7). Jaminan kompatibilitas:

- Fungsi, nilai, dan bidang `info.lua` yang sudah ada tidak dihapus dan tidak diubah artinya.
- Penambahan hanya berupa fungsi atau parameter opsional baru yang menaikkan nomor versi API.
- Game dengan `api` ≥ 7 akan tetap berjalan pada versi SanagiOS berikutnya.

Rincian kebijakan versi ada di [`dokumen/API_GAME.md`](dokumen/API_GAME.md) bagian 2 dan 7.

## Dokumentasi lengkap

| Dokumen | Isi |
| --- | --- |
| [`dokumen/PANDUAN_KREATOR.md`](dokumen/PANDUAN_KREATOR.md) | Panduan bertahap membuat game, dari "halo dunia" sampai pengemasan. |
| [`dokumen/API_GAME.md`](dokumen/API_GAME.md) | Kontrak API lengkap: `info.lua`, seluruh fungsi Lua, batas pengaman, versi API. |
| [`dokumen/EULA.md`](dokumen/EULA.md) | Perjanjian lisensi pengguna (identik dengan `EULA.txt`). |

## Lisensi

Pemakaian kit ini tunduk pada [`EULA.txt`](EULA.txt), termasuk larangan merekayasa balik
(reverse engineering) simulator dan alat `sanagi`. Game yang kamu buat tetap menjadi milikmu.

Lisensi komponen pihak ketiga: font di bawah SIL Open Font License (berkas lisensi disertakan
dalam paket simulator); emoji Twemoji di bawah CC-BY 4.0.

## Pemecahan masalah

| Gejala | Penyebab dan solusi |
| --- | --- |
| `sanagi: command not found` setelah instalasi | PATH belum termuat. Buka terminal/jendela baru. Pada Linux, pastikan `~/.local/bin` ada di PATH atau atur `SANAGI_BIN`. |
| Game menampilkan error `main.lua:<n>: ...` di simulator | Error Lua runtime; nomor baris menunjuk lokasi. Perbaiki lalu simpan — simulator memuat ulang otomatis. Tekan `Enter` untuk menjalankan ulang manual. |
| `... hanya boleh dipakai di dalam saat_gambar atau gambar_ke` | Fungsi melukis dipanggil di luar `saat_gambar`. Pindahkan ke dalam pemanggilan balik gambar. |
| `terlalu banyak perintah gambar dalam satu frame` | Melebihi 4000 lukisan per frame. Lukis bagian statis sekali ke kanvas (`buat_kanvas` + `gambar_ke`), lalu tempel dengan `gambar_di`. |
| Instalasi gagal saat mengunduh | Periksa koneksi dan ketersediaan berkas di [Releases](https://github.com/programmer-iq6-plus/sanagi-sdk/releases). Pemasang memverifikasi SHA-256; berkas yang tidak cocok ditolak. |
| Video `https://` tidak diputar | Pastikan `izin = { "internet" }` di `info.lua` dan tangani kasus `buka_video` mengembalikan `nil` (izin ditolak atau jaringan putus). |
| Perlu macOS | Belum didukung. Gunakan Linux atau Windows, atau WSL pada Windows. |
