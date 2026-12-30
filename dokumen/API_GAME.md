# Kontrak API Game SanagiOS

**Versi API sekarang: 8.** **Status: EDISI STABIL** (dikunci sejak API 7, 2026-12-10): game yang
ditulis untuk API 7 atau sesudahnya akan tetap berjalan di semua SanagiOS berikutnya.

> Dokumen publik untuk kreator game (ikut dibagikan di kit pengembang). Jangan menulis nama
> file kode atau cara kerja internal SanagiOS di sini.

Dokumen ini adalah "perjanjian" antara SanagiOS dan setiap game Lua: apa saja yang boleh dipakai
game, apa yang dijamin SanagiOS, dan apa yang terjadi jika game melanggar batas. Pembuat game
cukup membaca dokumen ini. Cara memulai langkah demi langkah ada di
[PANDUAN_KREATOR.md](PANDUAN_KREATOR.md).

---

## 1. Isi folder game

```
nama_game/
  main.lua     WAJIB: kode permainan
  info.lua     data untuk kartu desktop (dianjurkan)
  icon.png     ikon kartu sekitar 40x40 (opsional)
  gambar/      gambar PNG milik game (opsional)
  suara/       suara WAV milik game (opsional)
  video/       video .mpg / .mp4 milik game (opsional, sejak API 4)
```

Nama folder dipakai sebagai nama cadangan dan tampil di kartu. Setelah dipasang, folder ini
berada di daftar game SanagiOS. Gunakan huruf kecil, angka, dan `_`.

## 2. info.lua

`info.lua` hanya berisi data. Ia dijalankan di mesin Lua kosong tanpa pustaka apa pun, jadi
tidak bisa memanggil fungsi. Semua kolom opsional.

| Kolom | Isi | Bawaan |
| --- | --- | --- |
| `nama` | Judul kartu | nama folder |
| `deskripsi` | Keterangan singkat, maks 2 baris | kosong |
| `kategori` | Label kecil di atas judul | `"Permainan"` |
| `jenjang` | `"3-6"`, `"7-11"`, atau `"12-15"` (tab usia) | `"3-6"` |
| `topik` | `"bahasa"`, `"matematika"`, `"sains"`, atau `"logika"` (chip topik) | tanpa topik |
| `ikon_emoji` | Satu emoji dari daftar yang disediakan SanagiOS (`aset/emoji/` di simulator) | kosong |
| `ikon_teks` | 1-2 huruf, dipakai jika tidak ada `icon.png`/`ikon_emoji` | huruf pertama nama |
| `warna`, `warna2` | Gradien kotak ikon `0xRRGGBB` | biru, `warna` digelapkan |
| `urutan` | Posisi di desktop, kecil = lebih dulu | 100 |
| `versi` | Versi game sendiri, tampil di kartu | `"0.1.0"` |
| **`api`** | **Versi API game ini. Wajib, contoh `api = 8`** | **1** (tidak dijalankan) |
| `izin` | Izin yang dibutuhkan game, contoh `izin = { "internet" }` (sejak API 5). Lihat "Izin game" di bawah | tanpa izin |

### Aturan `api`

- Tulis `api = 8` (versi sekarang), atau versi API terkecil yang memuat semua fungsi yang
  dipakai game (lihat bagian 7). Game `api = 7` juga jalan di laptop yang SanagiOS-nya belum
  diperbarui ke API 8.
- SanagiOS menjalankan game dengan `api` di antara versi tertua yang masih didukung dan versi
  sekarang (saat ini 7 sampai 8). Versi tertua selalu 7: game draf (`api` 1-6) harus diperbarui. Di luar rentang itu game **tidak dijalankan**: anak melihat pesan
  "Permainan ini butuh SanagiOS versi baru" (api terlalu baru) atau "Permainan ini dibuat untuk
  SanagiOS lama" (api terlalu lama), dan log mencatat alasannya.
- Game tanpa `api` dianggap `api = 1` dan tidak dijalankan lagi.

### Izin game (sejak API 5)

Seperti aplikasi di HP, game yang butuh hal di luar folder dirinya harus **meminta izin** di
`info.lua`, lalu **orang tua yang memutuskan**:

```lua
izin = { "internet" },   -- game ini memutar video dari internet
```

| Izin | Membuka | Tanpa izin |
| --- | --- | --- |
| `"internet"` | `buka_video("https://...")` | `buka_video` mengembalikan `nil, pesan` |

- Orang tua ditanya saat memasang game ("Izinkan" / "Tolak"), dan bisa mengubahnya kapan saja (untuk setiap profil anak)
  di Pengaturan SanagiOS. Keputusan dikunci PIN orang tua.
- Meminta izin **tidak** berarti pasti diberi. Game harus tetap jalan tanpa izin (misalnya
  memutar video lokal atau menulis "Video tidak tersedia").
- Minta hanya izin yang benar-benar dipakai. Nama izin yang tidak dikenal = masalah saat
  `sanagi cek`.
- Di mode kreator (bagian 5) izin yang ditulis di `info.lua` dianggap sudah disetujui, supaya
  kreator bisa langsung mencoba.

### Edisi Stabil: janji SanagiOS kepada pembuat game

API 1 sampai 6 adalah **draf**: selama itu fungsi masih boleh diganti dan dirapikan. **API 7 adalah
Edisi Stabil pertama** dan kontraknya dikunci. Mulai API 7 SanagiOS berjanji:

- Setiap fungsi, nilai, dan kolom `info.lua` yang sudah ada **tidak akan dihapus, diganti
  namanya, atau diubah artinya**. Parameter dan nilai kembalian yang sudah ada tetap sama.
- Hal baru hanya **ditambah**: fungsi baru, parameter opsional baru di **akhir** daftar
  parameter, atau pilihan teks baru (misalnya mode baru `atur_campur`). Setiap tambahan menaikkan
  versi API satu angka dan dicatat di bagian 7 dengan kata "sejak API N".
- Versi tertua yang dijalankan tetap **7 selamanya**: game `api = 7` yang dibuat hari ini tetap
  berjalan di SanagiOS mana pun sesudahnya.
- Batas pengaman (bagian 4) boleh **dilonggarkan** (misalnya memori lebih besar di laptop
  baru), tetapi tidak diperketat untuk game yang sudah ada.
- Perbaikan bug yang membuat fungsi bekerja seperti yang tertulis di dokumen ini bukan perubahan
  arti. Jika sebuah fungsi kelak dianggap usang, fungsi itu hanya diberi tanda "usang, pakai X"
  di dokumen dan **tetap bekerja**.

Game yang memakai fungsi tambahan dari versi yang lebih baru wajib menulis `api` setinggi versi
itu; SanagiOS yang lebih lama akan menolaknya dengan pesan "butuh SanagiOS versi baru", bukan
berhenti di tengah permainan.

Ingin memakai fungsi baru **jika ada**, tetapi tetap jalan di SanagiOS lama? Tulis versi API
yang lama dan periksa dulu: `if lepas_gambar then lepas_gambar(g) end`.

## 3. Fungsi yang boleh dipakai (API versi 8)

SanagiOS hanya menyediakan **panggung**: layar, alat gambar, suara, masukan, dan pengaman.
Semua isi (karakter, tata letak, cahaya, balon kata, cerita) dibuat oleh game sendiri.
Cara kerjanya meniru [LÖVE](https://love2d.org), mesin game 2D Lua yang sudah terbukti:

```lua
local x = 100                          -- STATUS game: variabel biasa

setiap_frame(function(dt)              -- 1. hitung gerak (dt = milidetik sejak frame lalu)
  x = x + 0.1 * dt
end)

saat_gambar(function()                 -- 2. lukis SELURUH layar dari status, setiap frame
  atur_warna(0xFF8800)
  lingkaran_di("isi", x, 300, 40)
end)
```

Sekitar 30 kali per detik SanagiOS memanggil `setiap_frame(dt)`, lalu `saat_gambar()`. Tidak ada
objek yang disimpan di layar: yang tampil adalah apa yang dilukis `saat_gambar` di frame itu.
Animasi paling mulus memakai 30, 15, atau 10 pose per detik (bukan 24), supaya setiap pose tampil
sama lama. Tombol, sentuhan, dan `nanti()` cukup mengubah status; frame berikutnya otomatis
menampilkannya. Jika `saat_gambar` melukis hal yang persis sama dengan frame sebelumnya,
SanagiOS tidak menggambar ulang layar, jadi game yang diam tetap hemat baterai.

Koordinat dalam piksel. Panggung berukuran `LEBAR` x `TINGGI` (1024 x 600), titik (0,0) di kiri
atas. Game selalu melukis di 1024 x 600; di layar lain (layar penuh, jendela diperbesar)
SanagiOS memperbesar atau memperkecil seluruh panggung secara otomatis dengan rasio tetap, dan
sisa di pinggir berwarna latar (`atur_latar`). Koordinat sentuhan ikut diubah ke 1024 x 600,
jadi game tidak perlu mengurus ukuran layar. Warna ditulis `0xRRGGBB`.
Sudut putar dalam **radian** (`math.pi` = setengah putaran).

### Keadaan gambar

Seperti LÖVE, warna dan gaya **diatur dulu**, lalu berlaku untuk semua gambar sesudahnya sampai
diganti. Keadaan ini bertahan antar-frame.

| Fungsi | Keterangan |
| --- | --- |
| `atur_warna(warna, alfa?)` | Warna untuk bentuk dan tulisan berikutnya. `alfa` 0 (tak terlihat) .. 1 (penuh), bawaan 1. Untuk gambar PNG: putih `0xFFFFFF` = warna asli, warna lain mewarnai gambar, `alfa` = tembus pandang |
| `atur_campur(mode)` | Cara warna baru dicampur dengan yang sudah ada: `"normal"` (bawaan), `"tambah"` (menambah terang, untuk cahaya), `"kali"` (menggelapkan, untuk bayangan/malam), `"kurang"` |
| `atur_huruf(ukuran)` | Ukuran tulisan berikutnya (6..256, bawaan 32). Font Fredoka |
| `atur_tebal_garis(n)` | Tebal garis untuk `garis_di` dan mode `"garis"` (1..100, bawaan 1) |
| `atur_latar(warna)` | Warna latar seluruh layar (di belakang semua gambar). Boleh dipanggil kapan saja |

### Melukis (hanya di dalam `saat_gambar` atau `gambar_ke`)

| Fungsi | Keterangan |
| --- | --- |
| `kotak_di(mode, x, y, lebar, tinggi, sudut?)` | Kotak. `mode` = `"isi"` atau `"garis"` (bingkai saja). `sudut` = jari-jari pojok bulat, bawaan 0 |
| `lingkaran_di(mode, x, y, jari2)` | Lingkaran dengan titik pusat (x, y) |
| `garis_di(x1, y1, x2, y2)` | Garis lurus, ujung bulat |
| `tulis_di(teks, x, y, lebar?, rata?)` | Tulisan dengan pojok kiri atas (x, y). Dengan `lebar`, teks panjang dipecah jadi beberapa baris dan `rata` (`"kiri"`, `"tengah"`, `"kanan"`) berlaku di dalam lebar itu. Contoh rata tengah layar: `tulis_di("Halo", 0, 100, LEBAR, "tengah")` |
| `gambar_di(g, x, y, putar?, sx?, sy?, ox?, oy?)` | Gambar `g` (dari `muat_gambar`, `potongan`, atau `buat_kanvas`) dengan pojok kiri atas di (x, y). `putar` radian, `sx`/`sy` skala (bawaan 1; `sy` bawaan = `sx`; nilai negatif = dibalik/cermin), `ox`/`oy` = titik pusat putar dan skala di dalam gambar. Contoh karakter menghadap kiri: `gambar_di(g, x, y, 0, -1, 1, 32, 96)` |

Memanggil fungsi melukis di luar `saat_gambar`/`gambar_ke` menghasilkan error yang menjelaskan
hal ini.

### Kamera

Kamera mengubah **semua** lukisan berikutnya: menggeser, memutar, atau memperbesar. Di awal
setiap frame kamera kembali normal.

| Fungsi | Keterangan |
| --- | --- |
| `geser_kamera(x, y)` | Pindahkan titik (0,0). Contoh dunia yang lebih lebar dari layar: `geser_kamera(-kamera_x, 0)` |
| `putar_kamera(sudut)` | Putar (radian) di sekitar titik (0,0) sekarang |
| `skala_kamera(sx, sy?)` | Perbesar/perkecil (`sy` bawaan = `sx`) |
| `simpan_kamera()` | Simpan kamera sekarang (maks 32 bertumpuk) |
| `pulihkan_kamera()` | Kembali ke kamera yang terakhir disimpan |

Pola umum untuk memutar/memperbesar satu benda di titik pusatnya:

```lua
simpan_kamera()
geser_kamera(pusat_x, pusat_y)
skala_kamera(1.2)
tulis_di("Hebat!", -100, -20, 200, "tengah")
pulihkan_kamera()
```

### Gambar dan kanvas

| Fungsi | Keterangan |
| --- | --- |
| `muat_gambar(file)` | Muat PNG sekali, mengembalikan gambar `g`, atau `nil` jika file tidak ada (nama filenya dicatat di log sebagai peringatan). Memuat file yang sama lagi mengembalikan `g` yang sama (selama belum dilepas). Maks 2048 x 2048 piksel |
| `potongan(g, x, y, lebar, tinggi)` | Gambar baru dari sebagian `g`. Untuk **sprite sheet**: satu PNG berisi banyak pose berjajar, dipotong sekali di awal. Potongan adalah **salinan**: `g` asalnya boleh dilepas sesudahnya |
| `lepas_gambar(g)` | **Sejak API 8.** Buang gambar, potongan, atau kanvas dari memori karena tidak dipakai lagi. Mengembalikan `true`, atau `false` jika `g` sudah pernah dilepas. Rinciannya di bawah |
| `ukuran_gambar(g)` | Mengembalikan `lebar, tinggi` |
| `buat_kanvas(lebar, tinggi)` | Gambar kosong (bening) yang bisa dilukis sendiri |
| `gambar_ke(kanvas, fungsi)` | Kosongkan kanvas, lalu semua lukisan di dalam `fungsi` masuk ke kanvas. Lakukan **sekali** (misalnya latar yang rumit), lalu tempel kanvas setiap frame dengan `gambar_di`: jauh lebih ringan daripada melukis ulang semuanya |

Muat gambar dan buat kanvas **sekali**, bukan di setiap `saat_gambar`: di bagian atas `main.lua`
untuk gambar yang selalu dipakai, atau saat adegannya dibuka untuk game bergambar banyak.

**Berapa memori satu gambar?** `lebar x tinggi x 4` byte, **bukan** ukuran file PNG-nya. PNG itu
seperti baju di koper vakum: filenya kecil, tetapi harus dibentangkan penuh sebelum bisa
dilukis. Latar 1024 x 600 memakai 2,3 MB walaupun filenya hanya 200 KB; latar 2048 x 2048
memakai 16 MB. Bagian yang bening juga dihitung. Batasnya 64 MB (bagian 4), dan `potongan` serta
kanvas ikut dihitung karena punya pikselnya sendiri.

**Kapan memori itu kembali?** Gambar tetap di memori sampai dilepas dengan `lepas_gambar(g)`
atau sampai game ditutup. Mengisi variabelnya dengan `nil` **tidak** mengembalikan memori gambar.

Aturan `lepas_gambar(g)` (sejak API 8):

- Memori kembali saat itu juga, atau paling lambat setelah frame yang memakainya tidak tampil lagi.
- Aman dipanggil kapan saja, juga di dalam `saat_gambar`: yang sudah dilukis di frame itu tetap
  tampil. Setelah dilepas, `g` tidak boleh dipakai lagi; memakainya = error "sudah dilepas".
- `g` lama tidak pernah berubah menjadi gambar lain, walaupun tempatnya sudah diisi gambar baru.
- `muat_gambar` dengan file yang sama sesudahnya memuat ulang dari file dan memberi `g` **baru**.
- `muat_gambar` file yang sama dari dua tempat memberi `g` yang sama, jadi sekali dilepas,
  dilepas untuk keduanya.
- Melepas dua kali tidak apa-apa (`false`). Yang bukan gambar = error. Kanvas yang sedang dilukis
  `gambar_ke` belum bisa dilepas (error). Video ditutup dengan `v:tutup()`, bukan fungsi ini.

Pola untuk game bergambar banyak, muat per adegan:

```lua
local adegan = {}                                  -- gambar milik adegan yang sedang tampil

local function buka_adegan(daftar_file)
  for _, g in pairs(adegan) do lepas_gambar(g) end -- 1. kembalikan memori adegan lama
  adegan = {}
  for _, nama in ipairs(daftar_file) do            -- 2. muat yang dibutuhkan saja
    adegan[nama] = muat_gambar(nama .. ".png")
  end
end

buka_adegan({"kebun", "pohon", "apel"})
```

### Tulisan

| Fungsi | Keterangan |
| --- | --- |
| `ukur_tulisan(teks, lebar?)` | Mengembalikan `lebar, tinggi` tulisan pada ukuran huruf sekarang (untuk membuat balon kata yang pas, menengahkan, dan sebagainya) |

### Suara

| Fungsi | Keterangan |
| --- | --- |
| `suara(file)` | Putar WAV. `true` jika diputar, `false` jika file belum ada |
| `ucapkan(kata)` | Putar `<kata huruf kecil>.wav`, contoh `ucapkan("Apel")` memutar `apel.wav` |

File gambar dan suara dicari berurutan di `<game>/<file>`, `<game>/gambar|suara/<file>`, lalu
`aset/gambar|suara/<file>`. Nama file yang mengandung `..` atau diawali `/` ditolak.

### Video (sejak API 4)

Video adalah **gambar yang isinya berganti**: buka sekali dengan `buka_video`, putar, lalu
lukis di `saat_gambar` dengan `gambar_di` seperti gambar biasa (boleh diperbesar, diputar,
diwarnai, ditimpa tulisan). Cocok untuk opening, layar Game Over, atau playlist video edukasi.
SanagiOS hanya memutar; tombol, judul, dan playlist dibuat game sendiri.

| Fungsi | Keterangan |
| --- | --- |
| `buka_video(sumber)` | Buka video, mengembalikan objek video `v`, atau `nil, pesan` (file tidak ada, alamat ditolak). `sumber` = nama file (dicari di `<game>/` lalu `<game>/video/`) atau alamat `https://...` / `http://...`. Video mulai **terjeda** di frame pertama |
| `v:putar()` | Putar (lanjut dari posisi sekarang; jika sudah selesai, mulai dari awal) |
| `v:jeda()` | Berhenti sementara di posisi sekarang |
| `v:berhenti()` | Berhenti dan kembali ke awal |
| `v:ke_detik(t)` | Lompat ke detik `t` |
| `v:posisi()` | Detik yang sedang tampil |
| `v:durasi()` | Panjang video dalam detik, atau `nil` jika belum/tidak diketahui (siaran langsung) |
| `v:selesai()` | `true` jika sudah sampai akhir (dan tidak diulang) |
| `v:sedang_putar()` | `true` jika sedang diputar |
| `v:sedang_memuat()` | `true` jika sedang menunggu data dari internet (tampilkan "Memuat...") |
| `v:galat()` | Pesan jika video rusak atau internet putus, atau `nil` |
| `v:ukuran()` | `lebar, tinggi` gambar video (`0, 0` jika video internet belum siap). `ukuran_gambar(v)` sama |
| `v:atur_volume(k)` | Keras suara video, 0 (diam) .. 1 (penuh, bawaan) |
| `v:atur_ulangi(ya)` | `true` = video diulang terus dari awal (misalnya latar menu) |
| `v:tutup()` | Lepaskan video sekarang (memori dan suaranya). Video yang tidak dipakai lagi juga ditutup otomatis, dan semuanya ditutup saat game keluar |

```lua
local pembuka = buka_video("pembuka.mpg")
pembuka:putar()

saat_gambar(function()
  if pembuka then gambar_di(pembuka, 0, 0, 0, LEBAR / 640) end   -- video 640 lebar -> layar penuh
end)

setiap_frame(function(dt)
  if pembuka and pembuka:selesai() then pembuka:tutup(); pembuka = nil end   -- lanjut ke menu
end)
```

**Format yang didukung:**

| Format | Kapan dipakai |
| --- | --- |
| `.mpg` (MPEG-1 + suara MP2) | **Dianjurkan** untuk video di dalam folder game: paling ringan untuk laptop SanagiOS dan bebas paten |
| `.mp4` (H.264/H.265 + AAC), `.webm`/`.mkv` (VP8/VP9/AV1 + Opus/Vorbis) | Video dari internet, atau jika `.mpg` terlalu besar. Lebih berat untuk prosesor |

Ubah video apa pun menjadi `.mpg` dengan [FFmpeg](https://ffmpeg.org):

```
ffmpeg -i asli.mp4 -vf scale=640:-2 -c:v mpeg1video -q:v 5 -c:a mp2 -b:a 128k -ar 44100 -f mpeg pembuka.mpg
```

`-q:v` = kualitas (2 paling bagus dan besar, 10 kecil). Ukuran 640 lebar sudah cukup tajam
karena panggung 1024 x 600.

**Video dari internet** (`https://...`): butuh internet dan **izin `"internet"`** (bagian 2,
"Izin game"): game menulis `izin = { "internet" }` di `info.lua` dan orang tua menyetujuinya.
Tanpa itu `buka_video` mengembalikan `nil, pesan`, jadi selalu siapkan cadangan (misalnya video lokal atau tulisan "Video tidak tersedia").
Gunakan hanya alamat **file video langsung** (`.mp4`, `.webm`, atau daftar siaran `.m3u8`)
yang boleh diputar ulang, misalnya dari server sekolah atau koleksi berlisensi terbuka.
Halaman web video (YouTube dan sejenisnya) **tidak** bisa diputar: aturan layanannya
mewajibkan pemutar resmi mereka.

### Waktu dan masukan

| Fungsi | Keterangan |
| --- | --- |
| `saat_gambar(fungsi())` | Fungsi pelukis layar, dipanggil setiap frame (seperti `love.draw`) |
| `setiap_frame(fungsi(dt))` | Dipanggil sekitar 30 kali per detik sebelum `saat_gambar`, `dt` = milidetik sejak frame lalu (seperti `love.update`). `nil` = berhenti |
| `nanti(ms, fungsi)` | Jalankan fungsi sekali setelah jeda; maks 64 yang menunggu bersamaan |
| `saat_tombol(fungsi(t))` | `t` = `"A"`..`"Z"`, `"0"`..`"9"`, `"ENTER"`, `"SPASI"`, `"KIRI"`, `"KANAN"`, `"ATAS"`, `"BAWAH"`, `"HAPUS"`. Esc tidak pernah sampai ke game |
| `saat_sentuh(fungsi(x, y, jenis))` | Mouse atau layar sentuh di panggung. `jenis` = `"tekan"`, `"geser"` (bergerak sambil ditekan), atau `"lepas"`. Game sendiri yang memeriksa apa yang disentuh (misalnya titik di dalam kotak tombol) |
| `posisi_mouse()` | Mengembalikan `x, y` mouse di panggung (untuk efek "ditunjuk") |
| `atur_kursor(bentuk)` | `"tangan"` (bisa diklik) atau `"panah"`. Game memilih sendiri kapan |
| `keluar()` | Kembali ke desktop |

### Simpan progres (sejak API 2)

Progres disimpan di database milik SanagiOS. Game **tidak** menulis
perintah database. Game hanya memakai tabel `simpan`, dan setiap data otomatis menjadi milik:

- **game itu sendiri.** Game lain tidak bisa membaca atau mengubahnya, walaupun memakai nama
  kunci yang sama.
- **anak yang sedang bermain** (profil aktif). Setiap anak (profil) punya progresnya sendiri.

Data tetap ada walaupun laptop dimatikan atau game dihapus lalu dipasang lagi.

Ada dua cara menyimpan, ditambah satu laporan untuk orang tua (c).

**a. Lemari kunci-nilai.** Satu nama menyimpan satu nilai: angka, teks, atau `true`/`false`.

| Fungsi | Keterangan |
| --- | --- |
| `simpan.tulis(kunci, nilai)` | Simpan nilai. `nil` = hapus. Mengembalikan `true`, atau `nil, pesan` jika penyimpanan penuh |
| `simpan.baca(kunci, bawaan?)` | Nilai tersimpan, atau `bawaan` (atau `nil`) jika belum pernah disimpan |
| `simpan.hapus(kunci)` | Hapus satu kunci |

**b. Buku catatan (koleksi).** Daftar baris dengan kolom bebas, untuk skor, riwayat jawaban,
atau papan juara.

| Fungsi | Keterangan |
| --- | --- |
| `simpan.tambah(koleksi, {kolom = nilai, ...})` | Tambah satu catatan. Mengembalikan `id`, atau `nil, pesan` jika penuh |
| `simpan.cari(koleksi, opsi?)` | Daftar catatan. `opsi`: `saring = {kolom = nilai}` (harus sama persis), `urut = "kolom"` atau `"waktu"`, `turun = true` (besar ke kecil), `batas = n` (bawaan 50, maks 500). Setiap catatan juga punya `id` dan `waktu` (detik Unix) |
| `simpan.jumlah(koleksi, saring?)` | Banyak catatan yang cocok |
| `simpan.pangkas(koleksi, sisa)` | Sisakan `sisa` catatan terbaru saja, yang lebih lama dihapus |
| `simpan.kosongkan(koleksi)` | Hapus semua catatan di koleksi itu |

**c. Progres untuk Laporan Belajar orang tua (sejak API 6).** SanagiOS sendiri mencatat berapa
kali dan berapa lama anak bermain. Game boleh menambahkan "sampai mana" anak dengan kata-kata
game sendiri, yang tampil di Pengaturan → Laporan Belajar (hanya dibuka orang tua).

| Fungsi | Keterangan |
| --- | --- |
| `simpan.progres(teks, persen?)` | Laporkan progres terkini, contoh `simpan.progres("Level 3 dari 10", 30)`. `teks` 1-80 huruf, `persen` 0-100 (ditampilkan sebagai bilah) atau tidak diisi. Hanya satu progres per game per anak: yang baru menggantikan yang lama. Mengembalikan `true` |

Tulis dengan kalimat yang dipahami orang tua ("Sudah kenal 18 huruf"), bukan kode internal
("lvl=3"). Panggil saat ada kemajuan (naik level, ronde selesai), bukan setiap frame.

Aturan:

- Kunci: 1-64 huruf. Nama koleksi dan nama kolom: huruf, angka, `_` (maks 32, tidak diawali
  angka). Kolom `id` dan `waktu` diisi otomatis, jadi tidak boleh dipakai sendiri.
- Nilai: angka, teks (maks 4096 huruf), atau `true`/`false`. Tabel di dalam tabel tidak bisa.
- Maks 32 kolom per catatan.
- Kuota: **1 MB per game per anak**. Riwayat yang terus bertambah sebaiknya dipangkas, misalnya
  `simpan.pangkas("jawaban", 500)`.
- Salah pakai (misalnya menyimpan tabel, atau nama koleksi tidak sah) = error seperti fungsi
  lain. Penyimpanan penuh = `nil, pesan`, dan game tetap jalan.
- Semua tulisan dalam satu panggilan (satu tombol, satu sentuhan, satu `nanti`) disimpan sekaligus
  dalam satu transaksi. Ini cepat dan utuh walaupun listrik mati. Hindari menulis di
  `setiap_frame` atau `saat_gambar` (30 kali per detik). Tulis saat ada kejadian, misalnya
  saat menjawab.

Contoh:

```lua
-- Lanjutkan level kemarin
local level = simpan.baca("level", 1)

-- Setelah menang
simpan.tulis("level", level + 1)
simpan.tambah("skor", {nilai = 120, level = level, bintang = 3})

-- Papan juara: 5 skor tertinggi. Baca SEKALI (misalnya saat layar juara dibuka),
-- bukan di saat_gambar: membaca penyimpanan 30 kali per detik itu boros.
local juara = simpan.cari("skor", {urut = "nilai", turun = true, batas = 5})
saat_gambar(function()
  for i, s in ipairs(juara) do tulis_di(i .. ". " .. s.nilai, 100, 100 + i * 40) end
end)

-- Berapa kali menjawab benar di huruf B?
local n = simpan.jumlah("jawaban", {huruf = "B", benar = true})
```

Contoh lengkap ada di kit pengembang: `contoh/hitung_buah/main.lua` (Hitung Buah). Bintang
berlanjut sampai besok, dan setiap skor masuk papan juara. Contoh panggung lengkap (sprite
sheet, kamera, kanvas, cahaya, balon kata buatan sendiri): `contoh/jalan_jalan/`.

### Nilai

| Nama | Keterangan |
| --- | --- |
| `API_VERSI` | Angka versi API SanagiOS yang sedang menjalankan game |
| `LEBAR`, `TINGGI` | Ukuran panggung dalam piksel (1024, 600) |

### Pustaka Lua

Tersedia: fungsi dasar (`print`, `pairs`, `ipairs`, `tostring`, `tonumber`, `type`, `pcall`,
`error`, `select`, `setmetatable`, dan sejenisnya), `string`, `table`, `math`, `utf8`.

Game boleh dipecah menjadi beberapa file dengan `pakai`:

| Fungsi | Keterangan |
| --- | --- |
| `pakai(nama)` | Jalankan `<game>/<nama>.lua` **sekali** dan kembalikan nilai `return`-nya, seperti `require`. Contoh: `local balon = pakai("pustaka/balon")`. Dipanggil lagi = nilai yang sama. Hanya file teks Lua di folder game sendiri; maks 32 file |

Tidak tersedia: `io`, `os`, `package`, `debug`, `coroutine`, `require`, `load`, `loadfile`,
`dofile`, `collectgarbage`. Artinya game tidak bisa membaca atau menulis file, mengakses
jaringan, atau menjalankan program lain.

## 4. Pengaman game (batas yang dijaga SanagiOS)

| Batas | Nilai | Jika dilanggar |
| --- | --- | --- |
| Memori Lua per game | 32 MB | Error "not enough memory" |
| Waktu `main.lua` dari atas sampai bawah | 3 detik | Error "berjalan terlalu lama" |
| Waktu satu panggilan fungsi game (tombol, sentuh, `nanti`, frame, gambar) | 1 detik | Error "berjalan terlalu lama" |
| Perintah melukis dalam satu frame | 4000 | Error "terlalu banyak perintah gambar dalam satu frame" |
| Huruf yang ditulis dalam satu frame | 64 KB | Error "terlalu banyak tulisan dalam satu frame" |
| Gambar (`muat_gambar`, `potongan`, `buat_kanvas`) | 1023 buah, total 64 MB | Error "terlalu banyak gambar" / "memori gambar game ini penuh". Dihitung `lebar x tinggi x 4` byte per gambar; kembalikan dengan `lepas_gambar` (sejak API 8). Gambar cermin (skala negatif) tidak menambah hitungan |
| Ukuran satu gambar atau kanvas | 2048 x 2048 piksel | Error "gambar terlalu besar" |
| Video terbuka bersamaan (`buka_video`) | 4 | Error "terlalu banyak video terbuka" (tutup dulu dengan `v:tutup()`) |
| Ukuran gambar video | `.mpg` maks 1280 x 720 (lebih besar ditolak); format lain diperkecil otomatis ke 1280 x 720. Memakai jatah memori gambar di atas | `nil, pesan` / `v:galat()` |
| Video dari internet | Hanya `http://` dan `https://`; koneksi tanpa data 15 detik diputus; hanya dengan izin `"internet"` yang disetujui orang tua | `nil, pesan` / `v:galat()` |
| `nanti()` yang menunggu bersamaan | 64 | Error "terlalu banyak nanti()" |
| Penyimpanan `simpan.*` per game per anak | 1 MB | `nil, pesan` ("penyimpanan game ini sudah penuh") |

Apa pun error-nya, termasuk salah ketik di kode:

1. Rincian untuk pengembang (pesan, file:baris, jejak panggilan, batas yang terlampaui) ditulis
   ke log SanagiOS. Di mode kreator (bagian 5), rinciannya langsung tampil di layar.
2. Game ditutup dan anak kembali ke desktop.
3. Anak melihat pesan singkat yang ramah, misalnya "Permainannya macet, kita kembali ke desktop
   dulu ya". Pesan teknis tidak ditampilkan.

Error "berjalan terlalu lama" **tidak bisa ditangkap** dengan `pcall`. Game yang macet pasti
dihentikan. Error biasa tetap boleh ditangkap `pcall` seperti biasa.

Pekerjaan berat sebaiknya dipecah menjadi potongan kecil dengan `nanti()` atau `setiap_frame()`.
Jangan mengerjakan semuanya dalam satu panggilan.

Ada satu batasan: pengaman waktu memeriksa jam setiap 10.000 instruksi Lua. Satu fungsi pustaka
C yang sangat lama, misalnya pola `string.find` yang rumit pada teks raksasa, baru terdeteksi
setelah fungsi itu selesai.

## 5. Menguji game (kit pengembang)

Kit pengembang berisi simulator SanagiOS untuk PC (Linux/WSL). Analogi: **panggung latihan**
sebelum pentas. Di sini kreator bisa mencoba game sesering mungkin tanpa memasangnya.

```
sanagi jalan nama_game            # mode kreator
sanagi jalan nama_game --meter    # + meteran kinerja
sanagi cek nama_game              # pemeriksa game
```

**Mode kreator** (`sanagi jalan`):

- Hanya game itu yang dijalankan, tanpa desktop dan Store.
- **Muat ulang otomatis**: setiap kali file di folder game disimpan, game dimulai ulang.
- Jika ada error, game berhenti dan **pesan error lengkap dengan nama file dan nomor
  barisnya** tampil di layar (di SanagiOS asli anak hanya melihat pesan ramah).
- `Enter` = jalankan lagi, `Esc` = keluar.
- Progres `simpan.*` di simulator terpisah dari progres anak sungguhan.
- Semua pengaman di bagian 4 tetap berlaku, sama seperti di laptop anak.
- `--ukuran 1872x1177` mencoba ukuran jendela lain (minimal 1024x600).

**Meteran kinerja** (`--meter`), seperti dasbor mobil: angka di pojok kanan bawah, diperbarui dua
kali per detik, dan ringkasan `[meter] ...` di terminal serta log setiap 5 detik.

| Angka | Arti | Yang wajar |
| --- | --- | --- |
| FPS | Frame per detik | sekitar 30 (batas atas, bukan 60) |
| jeda rata-rata / terlama | Jarak antar-frame dalam ms. Terlama = 5 detik terakhir; inilah yang terasa sebagai sentakan | sekitar 33 / di bawah 50 |
| Lua | Lama `setiap_frame` + `saat_gambar` (rata-rata/terlama) | beberapa ms |
| lukis, kirim | Lama melukis layar, lalu mengirimnya ke jendela | bersama Lua di bawah 33 ms |
| RAM | Memori seluruh program simulator | - |
| memori Lua | Variabel game | batas 32 MB |
| gambar | Memori dan jumlah gambar yang belum dilepas | batas 64 MB, 1023 buah |
| cermin | Simpanan sementara untuk gambar berskala negatif, dikelola SanagiOS | tidak dihitung ke batas |
| skala | Simpanan sementara untuk gambar besar yang dilukis tidak pada ukuran aslinya (misalnya latar saat jendela diperbesar), dikelola SanagiOS | tidak dihitung ke batas |

PC biasanya jauh lebih cepat daripada laptop anak, jadi sisakan ruang yang lega.

**Pemeriksa game** (`sanagi cek`), seperti guru yang memeriksa PR sebelum dikumpulkan:

| Diperiksa | Jika salah |
| --- | --- |
| Nama folder (huruf kecil, angka, `_`, maks 48) | MASALAH |
| `main.lua` ada dan tidak ada salah tulis (syntax) | MASALAH |
| `info.lua` bisa dibaca, `jenjang` sah, `api` ditulis dan masih dijalankan simulator ini | MASALAH |
| `info.lua` belum ada / belum menulis `nama`, `topik` tidak dikenal | peringatan |
| Memakai fungsi yang lebih baru daripada `api` di `info.lua` (contoh `lepas_gambar` dengan `api = 7`) | peringatan |
| Memakai fungsi yang tidak tersedia (`io.`, `os.`, `require`, `load`, dan lainnya di bagian 3) | MASALAH |
| Symlink, nama file aneh/terlalu panjang, file terlalu besar | MASALAH |
| File `.png` / `.wav` yang isinya bukan PNG / WAV | MASALAH |
| File tersembunyi (`.xxx`, tidak ikut dibungkus) | peringatan |

Hasil 0 MASALAH = game siap dibungkus (bagian 6). Peringatan boleh dibiarkan.

## 6. Membagikan game: paket `.sanagi`

Analogi: paket `.sanagi` itu **kardus kiriman**. Di dalamnya ada semua file game, ditambah
**surat jalan** (`paket.lua`) yang mencatat setiap barang beserta beratnya (ukuran) dan sidik
jarinya (SHA-256). Sebelum barang masuk rumah, SanagiOS membuka kardus di teras (folder
sementara) dan mencocokkan setiap barang dengan surat jalan. Satu saja tidak cocok, seluruh
kardus ditolak dan teras dibersihkan.

**Membuat paket** (Linux maupun Windows, tanpa memasang apa pun). Jalankan pemeriksa game dulu:

```
sanagi bungkus nama_game                      # -> nama_game.sanagi
sanagi bungkus nama_game keluaran/nama_game.sanagi
```

Isi paket = isi folder game apa adanya, ditambah `paket.lua`:

```lua
return {
  format = 1,
  folder = "nama_game",          -- nama folder game setelah dipasang
  file = {
    ["main.lua"] = {ukuran = 6631, sha256 = "7ec9a7..."},
    ["gambar/apel.png"] = {ukuran = 2048, sha256 = "..."},
  },
}
```

**Segel penerbit.** Paket buatan kreator belum bisa langsung dipasang. Kreator mengirim file
`.sanagi`-nya ke penerbit SanagiOS. Penerbit memeriksa game itu lalu memberinya **segel
digital**, yaitu file `paket.segel` yang ditambahkan ke dalam paket. Analoginya cap stempel
resmi di surat jalan.

- Hanya penerbit yang memegang stempelnya (kunci rahasia).
- SanagiOS hanya menyimpan contoh capnya (kunci umum), jadi bisa mengecek keaslian cap tetapi
  tidak bisa membuat cap.
- Segel dibuat dari isi `paket.lua`, dan `paket.lua` mencatat sidik jari semua file. Akibatnya,
  satu byte saja diubah setelah disegel, di file mana pun, segelnya tidak cocok lagi.
- Paket tanpa segel resmi **tidak tampil di Game Store dan tidak bisa dipasang**.
- Untuk mencoba game selama membuatnya, tetap pakai folder game di simulator (bagian 5). Folder
  tidak butuh segel.

Format `paket.segel` (teks 3 baris, dibuat oleh alat penerbit):

```
sanagi-segel 1
kunci <kunci umum penerbit, 64 huruf heksa>
tanda <tanda tangan Ed25519, 128 huruf heksa>
```

Yang ditandatangani: teks `sanagi-segel-1` + baris baru, lalu isi `paket.lua` byte demi byte.

**Memasang:** taruh file `.sanagi` yang sudah disegel di folder `katalog/` SanagiOS. Game itu
muncul di Game Store dengan tombol Pasang (orang tua membuka kunci dulu). Nanti cara yang sama
dipakai dari flashdisk.

**Paket ditolak jika:**

| Pemeriksaan | Contoh yang ditolak |
| --- | --- |
| File paket wajar | lebih dari 64 MB, bukan ZIP, ZIP rusak |
| Segel | tidak ada `paket.segel`, formatnya salah, disegel orang yang bukan penerbit, `paket.lua` diubah setelah disegel |
| Surat jalan | tidak ada `paket.lua`, `format` bukan 1, nama folder bukan huruf kecil/angka/`_`, `paket.lua` macet |
| Jalur aman | `../keluar.lua`, `/tmp/x`, `C:\x`, `a//b` (mencoba menulis di luar folder game) |
| Symlink | file "jalan pintas" ke tempat lain |
| Cocok dengan surat jalan | ada file yang tidak tercatat, file tercatat tapi hilang, file dobel |
| Ukuran | satu file lebih dari 32 MB, total lebih dari 128 MB, isi lebih besar dari yang dicatat ("bom zip") |
| Sidik jari | isi file berubah setelah paket dibuat |
| Isi game | tidak ada `main.lua`; `api` di `info.lua` lebih baru dari SanagiOS |
| Belum terpasang | folder game dengan nama sama sudah ada (hapus dulu lewat Store) |

Anak/orang tua melihat pesan singkat ("Paket ini tidak bersegel resmi, tidak dipasang", "Paket
rusak atau tidak aman, tidak dipasang", "Game ini butuh SanagiOS versi baru", "Game ini sudah
terpasang"); alasan teknisnya di log.

Sidik jari memastikan paket **tidak rusak atau diubah** setelah dibuat; segel memastikan
**siapa** yang meloloskannya (penerbit SanagiOS).

## 7. Riwayat versi API

| Versi | Tanggal | Perubahan |
| --- | --- | --- |
| 1 | 2026-12-08 | Versi pertama: semua fungsi tampilan, suara, waktu dan masukan, serta nilai `API_VERSI` |
| 2 | 2026-12-08 | Tabel `simpan`: `tulis`, `baca`, `hapus`, `tambah`, `cari`, `jumlah`, `pangkas`, `kosongkan` |
| 3 | 2026-12-09 | **Panggung gaya LÖVE (selama status draf, mengganti cara lama).** Baru: `saat_gambar`, `atur_warna`, `atur_campur`, `atur_huruf`, `atur_tebal_garis`, `atur_latar`, `kotak_di`, `lingkaran_di`, `garis_di`, `tulis_di`, `ukur_tulisan`, `gambar_di`, `muat_gambar`, `potongan`, `ukuran_gambar`, `buat_kanvas`, `gambar_ke`, kamera (`geser`, `putar`, `skala`, `simpan_kamera`, `pulihkan_kamera`), `saat_sentuh`, `posisi_mouse`, `atur_kursor`, `pakai`, nilai `LEBAR`/`TINGGI`. Dihapus: `teks`, `ubah_teks`, `warna`, `gambar`, `kotak`, `di_bawah`, `hapus`, `bersihkan`, `latar` (diganti `atur_latar`), `animasi` (gerak dihitung sendiri di `setiap_frame`), `saat_klik` (diganti `saat_sentuh`). Game `api` 1-2 tidak dijalankan lagi. `api` wajib ditulis |
| 4 | 2026-12-10 | **Video.** Baru: `buka_video` dan objek video (`putar`, `jeda`, `berhenti`, `ke_detik`, `posisi`, `durasi`, `selesai`, `sedang_putar`, `memuat`, `galat`, `ukuran`, `atur_volume`, `ulangi`, `tutup`). `gambar_di` dan `ukuran_gambar` menerima objek video. Folder `video/` di game. Game `api = 3` tetap berjalan |
| 5 | 2026-12-10 | **Izin game.** Kolom baru `izin` di `info.lua` (izin pertama: `"internet"`). Video dari internet (`buka_video("https://...")`) kini hanya untuk game yang meminta izin `"internet"` dan disetujui orang tua; sebelumnya diizinkan untuk semua game. Game `api` 3-4 tetap berjalan, tetapi tidak bisa memutar video dari internet sampai menulis `izin` |
| 6 | 2026-12-10 | **Laporan Belajar.** Fungsi baru `simpan.progres(teks, persen?)`: game melaporkan "sampai mana" anak untuk Laporan Belajar orang tua. Lama bermain dicatat SanagiOS sendiri (game tidak perlu apa-apa). Game `api` 3-5 tetap berjalan |
| 7 | 2026-12-10 | **EDISI STABIL PERTAMA: kontrak dikunci** (bagian 2, "Edisi Stabil"). Perapian nama sebelum dikunci: kamera `geser`, `putar`, `skala` menjadi `geser_kamera`, `putar_kamera`, `skala_kamera` (seragam dengan `simpan_kamera`/`pulihkan_kamera`, dan `putar` tidak lagi tertukar dengan `v:putar()` video); video `v:memuat()` menjadi `v:sedang_memuat()` dan `v:ulangi(ya)` menjadi `v:atur_ulangi(ya)`. Fungsi lain tidak berubah. Game draf `api` 1-6 tidak dijalankan lagi; ganti nama tiga fungsi kamera dan dua fungsi video itu, lalu tulis `api = 7` |
| 8 | 2026-12-30 | **Melepas gambar.** Fungsi baru `lepas_gambar(g)`: mengembalikan memori gambar, potongan, atau kanvas saat game masih berjalan. Fungsi lain tidak berubah. Game `api = 7` tetap berjalan tanpa diubah |

Catatan paket (bukan perubahan API Lua; saat itu versi API 3): sejak 2026-12-09 paket `.sanagi` wajib
bersegel penerbit (`paket.segel`, bagian 6). Format `paket.lua` tetap `format = 1`.
