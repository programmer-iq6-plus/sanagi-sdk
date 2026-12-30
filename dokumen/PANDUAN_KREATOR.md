# Panduan Kreator Game SanagiOS

Selamat datang! Panduan ini mengajak kamu membuat game belajar untuk SanagiOS, laptop belajar
anak usia 3-15 tahun. Game ditulis dengan bahasa **Lua**, bahasa yang kecil dan mudah dibaca.

Daftar lengkap fungsi ada di [API_GAME.md](API_GAME.md). Panduan ini adalah jalan cepatnya.

> Analogi: SanagiOS itu **panggung kosong**: lantai, lampu sorot, pengeras suara, dan satpam.
> Semua yang tampil di atasnya kamu bawa sendiri lewat Lua: tokoh, latar, cahaya, balon kata,
> dan ceritanya. Tidak ada tokoh atau tombol bawaan, jadi kamu bebas sebebas-bebasnya.
>
> Cara kerjanya meniru **LÖVE**, mesin game 2D Lua yang dipakai banyak pembuat game: setiap
> frame (sekitar 30 kali per detik) kamu **melukis ulang seluruh layar** dari keadaan game.

---

## 0. Pasang kit

Pasang sekali dengan **satu baris**. Ia mengunduh alat `sanagi` + simulator, memeriksa
keasliannya (SHA-256), lalu menaruhnya di foldermu.

**Linux / WSL** (di terminal):

```
curl -fsSL https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.sh | sh
```

**Windows** (di PowerShell):

```
irm https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.ps1 | iex
```

Sesudahnya kamu punya satu perintah: **`sanagi`**.

> Catatan: macOS belum didukung (biner macOS belum tersedia). Gunakan Linux, Windows, atau WSL.

```
sanagi baru <nama> ["Judul"]   buat folder game baru dari templat
sanagi jalan <folder>          jalankan game di simulator (muat ulang otomatis saat disimpan)
       --meter                 + tampilkan FPS, waktu frame, dan memori game
       --ukuran 1872x1177      + coba ukuran jendela lain
sanagi cek <folder>            periksa game sebelum dibagikan
sanagi bungkus <folder>        bungkus jadi paket <nama>.sanagi
```

Perintah `sanagi` **sama persis di Linux dan Windows** — tidak ada `.bat` atau Python yang
perlu dipasang; simulatornya sudah **membawa semua pustakanya sendiri** (SDL, Lua, SQLite,
FFmpeg), jadi kamu tidak perlu memasang apa pun. Simulator, contoh, dan dokumen tersimpan di
`~/.sanagi-sdk/` (Windows: `%LOCALAPPDATA%\sanagi-sdk\`).

> **Simpan game-mu di folder sendiri** (misalnya `~/game-sanagi` atau `Documents\game-sanagi`),
> bukan di folder kit. Memperbarui kit = jalankan perintah pemasang yang sama; contoh bawaan yang
> pernah kamu edit disalin dulu ke folder `cadangan/` di folder kit.

Coba dulu contohnya:

```
sanagi jalan ~/.sanagi-sdk/contoh/hitung_buah
```

(Windows: `sanagi jalan $env:LOCALAPPDATA\sanagi-sdk\contoh\hitung_buah`. Atau salin folder
`contoh/` ke tempat kerjamu, lalu cukup `sanagi jalan hitung_buah`.)

## 1. Halo dunia

Buat folder game baru dari templat:

```
sanagi baru hitung_apel "Hitung Apel"
```

Hasilnya folder `hitung_apel/` berisi:

- `info.lua`: data kartu game di desktop (judul, usia, topik, warna ikon, `api = 8`).
- `main.lua`: game kecil yang **sudah bisa dimainkan** (klik bintang sebanyak-banyaknya).

Jalankan:

```
sanagi jalan hitung_apel
```

Biarkan jendela simulator terbuka. Buka `hitung_apel/main.lua` di editor, ganti satu tulisan,
lalu **simpan**. Simulator langsung memuat ulang game kamu. Coba ganti seluruh isinya dengan:

```lua
atur_latar(0xFFF7E0)

saat_gambar(function()
  atur_huruf(48)
  atur_warna(0x333333)
  tulis_di("Halo dunia!", 0, 270, LEBAR, "tengah")
end)
```

`saat_gambar` adalah **pelukis** game kamu. SanagiOS memanggilnya terus-menerus, dan apa yang
dilukisnya itulah yang tampil. Aturan nama folder: huruf kecil, angka, dan `_` saja (contoh
`hitung_apel`, bukan `Hitung Apel`).

## 2. Melukis: bentuk, tulisan, dan gambar

Panggung berukuran **1024 x 600 piksel** (`LEBAR` x `TINGGI`), titik (0,0) di kiri atas. Warna
ditulis `0xRRGGBB` (sama seperti warna di desain web, `#FF8800` jadi `0xFF8800`).

Seperti kuas cat: **pilih warna dulu**, lalu lukis. Warna dipakai terus sampai diganti.

```lua
local kucing = muat_gambar("kucing.png")      -- di atas, SEKALI: file di folder game / gambar/

saat_gambar(function()
  atur_warna(0xE74C3C)
  kotak_di("isi", 100, 200, 80, 80, 16)       -- kotak merah, pojok bulat 16
  lingkaran_di("isi", 300, 240, 40)           -- lingkaran merah juga (warnanya masih sama)

  atur_warna(0x2563EB)
  atur_tebal_garis(4)
  kotak_di("garis", 400, 200, 120, 80)        -- bingkai biru saja
  garis_di(560, 200, 700, 280)

  atur_huruf(32)
  atur_warna(0x333333)
  tulis_di("Ayo berhitung", 0, 40, LEBAR, "tengah")

  atur_warna(0xFFFFFF)                        -- putih = gambar tampil dengan warna aslinya
  if kucing then gambar_di(kucing, 760, 180) end
end)
```

## 3. Bergerak: keadaan + setiap_frame

Di LÖVE (dan di SanagiOS), gerakan tidak "dipasang" ke objek. Kamu menyimpan **keadaan** di
variabel, mengubahnya sedikit setiap frame, dan pelukis menggambar keadaan itu.

```lua
local x = 0                                    -- keadaan: posisi bola

setiap_frame(function(dt)                      -- dt = milidetik sejak frame lalu
  x = x + 0.2 * dt                             -- 200 piksel per detik
  if x > LEBAR then x = 0 end
end)

saat_gambar(function()
  atur_warna(0xF59E0B)
  lingkaran_di("isi", x, 300, 30)
end)
```

Memakai `dt` membuat kecepatan sama walaupun frame kadang lebih lambat.

**Kamera** untuk memutar, memperbesar, atau menggeser apa saja:

```lua
saat_gambar(function()
  simpan_kamera()
  geser_kamera(512, 300)                -- pindah ke titik pusat
  putar_kamera(0.3)                     -- putar 0,3 radian (sekitar 17 derajat)
  skala_kamera(1.5)                     -- perbesar 1,5 kali
  atur_warna(0x22C55E)
  kotak_di("isi", -50, -50, 100, 100)   -- kotak di sekitar titik pusat
  pulihkan_kamera()              -- kembali normal untuk lukisan berikutnya
end)
```

**Tokoh beranimasi dari sprite sheet**: satu PNG berisi beberapa pose berjajar. Potong sekali
di awal, lalu tampilkan bergantian:

```lua
local lembar = muat_gambar("anak.png")          -- 4 pose, masing-masing 64 x 96
local pose = {}
for i = 0, 3 do pose[i + 1] = potongan(lembar, i * 64, 0, 64, 96) end
lepas_gambar(lembar)                            -- potongan itu salinan, lembarnya tak dipakai lagi

local waktu = 0
setiap_frame(function(dt) waktu = waktu + dt end)

saat_gambar(function()
  local p = pose[1 + (waktu // 150) % 4]         -- ganti pose setiap 150 ms
  atur_warna(0xFFFFFF)
  gambar_di(p, 300, 400, 0, -1, 1, 32, 96)       -- skala -1 = menghadap kiri
end)
```

PNG sprite bisa dibuat di aplikasi gambar piksel seperti Aseprite, LibreSprite, atau Krita.

### Supaya gerakan mulus: 30, 15, atau 10 pose per detik

SanagiOS berputar **30 kali per detik**. Buat animasi dengan jumlah pose yang membagi rata angka
itu: 30, 15, atau 10 pose per detik. Animasi 24 pose per detik (kebiasaan film) tidak pas: empat
pose tampil sekali, lalu satu pose tampil dua kali, berulang terus. FPS di meteran tetap bagus,
tetapi mata melihat gerakan tersendat.

> Analogi: membagi 24 kue ke 30 anak. Selalu ada yang kebagian lain sendiri.

Untuk animasi 30 pose per detik, majukan **satu pose setiap putaran**, jangan membulatkan waktu.
Waktu suara cukup dipakai untuk mengoreksi kalau sudah meleset jauh:

```lua
local LAJU = 30                                -- pose per detik
local waktu, nomor = 0, 0                      -- waktu = ikut suara, nomor = pose sekarang

setiap_frame(function(dt)
  waktu = waktu + dt / 1000
  nomor = nomor + 1                            -- satu putaran = satu pose
  local tuju = waktu * LAJU
  if math.abs(tuju - nomor) > 1.5 then         -- tertinggal / kecepatan: kejar
    nomor = math.floor(tuju + 0.5)
  end
end)
```

Siklus jalan 20 pose di 24 pose per detik sama lamanya dengan 25 pose di 30 pose per detik, jadi
cukup membuat ulang siklus itu dengan 25 pose. Hindari juga pose yang ditahan tidak rata (1, 3, 2,
5 putaran bergantian) di tengah gerakan.

### Game dengan banyak gambar: muat per adegan

Memori gambar dibatasi 64 MB, dan yang dihitung **bukan ukuran file PNG**, melainkan
`lebar x tinggi x 4` byte. Satu latar 1024 x 600 = 2,3 MB, jadi 28 latar saja sudah penuh.

> Analogi: panggung teater. Properti babak 1 diangkut keluar dulu sebelum properti babak 2
> dibawa masuk. Kalau semua properti dari semua babak ditumpuk di panggung, panggungnya penuh.

```lua
local adegan = {}                                  -- gambar milik adegan yang sedang tampil

local function buka_adegan(daftar_file)
  for _, g in pairs(adegan) do lepas_gambar(g) end -- 1. kembalikan memori adegan lama
  adegan = {}
  for _, nama in ipairs(daftar_file) do            -- 2. muat yang dibutuhkan saja
    adegan[nama] = muat_gambar(nama .. ".png")
  end
end

buka_adegan({"kebun", "pohon", "apel"})            -- panggil lagi saat pindah adegan
```

`lepas_gambar` ada **sejak API 8**, jadi tulis `api = 8` di `info.lua`. Setelah dilepas, gambar itu
tidak boleh dilukis lagi; muat ulang kalau dibutuhkan. Tips lain supaya hemat:

- Simpan PNG sebesar ukuran tampilnya. Gambar 2048 x 2048 yang ditampilkan 200 x 200 tetap
  memakan 16 MB.
- Potong tepi bening yang tidak perlu: piksel bening juga memakan memori dan waktu lukis.
- Gambar yang muncul di semua adegan (tokoh utama, tombol) cukup dimuat sekali di awal dan
  jangan dimasukkan ke daftar adegan.
- Memuat gambar besar butuh waktu. Lakukan saat pindah adegan, bukan di tengah gerakan.

## 4. Tombol keyboard dan sentuhan

```lua
local pesan = "Tekan spasi atau klik kotak"
local KOTAK = {400, 250, 224, 100}                  -- x, y, lebar, tinggi

local function di_dalam(x, y, k)
  return x >= k[1] and x < k[1] + k[3] and y >= k[2] and y < k[2] + k[4]
end

saat_tombol(function(t)
  if t == "SPASI" then pesan = "Spasi ditekan!" end
end)

saat_sentuh(function(x, y, jenis)              -- jenis: "tekan", "geser", "lepas"
  if jenis == "lepas" and di_dalam(x, y, KOTAK) then pesan = "Kotaknya diklik!" end
end)

saat_gambar(function()
  local mx, my = posisi_mouse()
  local ditunjuk = di_dalam(mx, my, KOTAK)
  atur_kursor(ditunjuk and "tangan" or "panah")          -- kursor tangan di atas kotak
  atur_warna(ditunjuk and 0x1D4ED8 or 0x3B82F6)          -- lebih gelap saat ditunjuk
  kotak_di("isi", KOTAK[1], KOTAK[2], KOTAK[3], KOTAK[4], 20)
  atur_huruf(28)
  atur_warna(0x333333)
  tulis_di(pesan, 0, 120, LEBAR, "tengah")
end)
```

Tidak ada tombol bawaan: **game sendiri** yang menentukan bagian mana yang bisa disentuh,
cukup dengan memeriksa apakah titik sentuhan ada di dalam kotaknya.

Nama tombol: `"A"`..`"Z"`, `"0"`..`"9"`, `"ENTER"`, `"SPASI"`, `"KIRI"`, `"KANAN"`, `"ATAS"`,
`"BAWAH"`, `"HAPUS"`. Tombol Esc selalu milik SanagiOS (kembali ke desktop).

Untuk menunggu sebentar, pakai `nanti`:

```lua
nanti(1000, function() pesan = "Soal berikutnya" end)
```

## 5. Suara

```lua
suara("betul.wav")         -- suara bawaan SanagiOS
suara("belum_betul.wav")
suara("meong.wav")         -- file milik game: hitung_apel/meong.wav atau suara/meong.wav
```

Suara bawaan: `betul.wav`, `belum_betul.wav`, `klik.wav`. File suara milik game ditaruh di
folder game atau subfolder `suara/`, format WAV.

### Video (opening, Game Over, playlist)

Video diperlakukan seperti gambar yang bergerak: buka sekali, putar, lalu lukis dengan
`gambar_di` di `saat_gambar`. Taruh file video di subfolder `video/`.

```lua
local pembuka = buka_video("pembuka.mpg")    -- atau "https://server-sekolah.id/video/a.mp4"
if pembuka then pembuka:putar() end

saat_gambar(function()
  if pembuka then
    gambar_di(pembuka, 0, 0, 0, LEBAR / 640)  -- video 640 piksel diperbesar selebar layar
    atur_warna(0xFFFFFF)
    tulis_di("SPASI = lewati", 20, 560)       -- tulisan di atas video
  end
end)

saat_tombol(function(t)
  if t == "SPASI" and pembuka then pembuka:tutup(); pembuka = nil end
end)
```

Pakai format `.mpg` untuk video di dalam game: paling ringan untuk laptop anak. Ubah video
apa pun dengan [FFmpeg](https://ffmpeg.org):

```
ffmpeg -i asli.mp4 -vf scale=640:-2 -c:v mpeg1video -q:v 5 -c:a mp2 -b:a 128k -ar 44100 -f mpeg video/pembuka.mpg
```

Video dari internet butuh **izin**: tulis `izin = { "internet" }` di `info.lua`, lalu orang
tua yang memutuskan (ditanya saat memasang game, bisa diubah di Pengaturan). Di simulator
izin yang kamu tulis dianggap sudah disetujui. Izin bisa ditolak dan internet bisa putus, jadi
selalu siapkan cadangan saat `buka_video` mengembalikan `nil`. Daftar lengkap fungsi video ada di
`API_GAME.md` bagian Video, dan contoh playlist lengkap di `contoh/nonton_video/`.

## 6. Menyimpan skor dan papan juara

Pakai tabel `simpan`. Data otomatis milik game kamu dan milik anak yang sedang bermain, dan
tetap ada walaupun laptop dimatikan.

```lua
-- Lemari kunci-nilai: satu nama, satu nilai
local bintang = simpan.baca("bintang", 0)
simpan.tulis("bintang", bintang + 1)

-- Buku catatan: daftar skor
simpan.tambah("skor", {nilai = 4})
simpan.pangkas("skor", 200)                  -- simpan secukupnya, kuota 1 MB
simpan.progres("Level 3 dari 10", 30)        -- "sampai mana" untuk Laporan Belajar orang tua

-- Papan juara: 5 skor tertinggi. Baca SEKALI, lalu lukis dari variabelnya.
local juara = simpan.cari("skor", {urut = "nilai", turun = true, batas = 5})
saat_gambar(function()
  atur_huruf(28)
  for i, s in ipairs(juara) do
    tulis_di(i .. ". " .. s.nilai, 0, 200 + i * 40, LEBAR, "tengah")
  end
end)
```

Membaca dan menulis saat ada kejadian (menjawab, menang, membuka layar juara), **jangan** di
`setiap_frame` atau `saat_gambar`.

## 7. Kalau ada error

Di mode kreator, error tampil di layar lengkap dengan **nama file dan nomor baris**, misalnya:

```
hitung_apel/main.lua:12: attempt to index a nil value (local 'apel')
```

Artinya: di baris 12, kamu memakai `apel` padahal isinya kosong (`nil`). Perbaiki, simpan,
dan game dimuat ulang sendiri. Tekan `Enter` untuk menjalankan ulang secara manual.

Error yang sering muncul saat mulai:

- `kotak_di() hanya boleh dipakai di dalam saat_gambar atau gambar_ke`: alat melukis dipanggil
  di luar pelukis. Pindahkan ke dalam `saat_gambar(function() ... end)`.
- `terlalu banyak perintah gambar dalam satu frame`: lebih dari 4000 lukisan per frame. Lukis
  bagian yang tidak berubah **sekali** ke kanvas (`buat_kanvas` + `gambar_ke`), lalu tempel
  kanvasnya dengan `gambar_di`.

- `memori gambar game ini penuh`: gambar yang dimuat lebih dari 64 MB. Muat per adegan
  (bagian 3, "Game dengan banyak gambar").
- `gambar ... sudah dilepas`: gambar dilukis setelah `lepas_gambar`. Muat lagi dulu, atau hapus
  dari daftar yang dilukis.

### Kalau game terasa patah-patah

```
sanagi jalan hitung_apel --meter
```

Meteran tampil di pojok kanan bawah: FPS, jarak antar-frame (rata-rata dan **terlama**), lama
kode Lua, lama melukis, RAM, memori Lua, serta memori dan jumlah gambar. Ringkasannya juga
ditulis ke terminal setiap 5 detik supaya mudah disalin. Cara membacanya:

- **FPS sekitar 30** sudah penuh: SanagiOS memang berjalan 30 frame per detik.
- FPS dan jeda bagus tetapi gerakan tetap tersendat = pose animasinya yang tidak rata. Lihat
  bagian 3, "Supaya gerakan mulus".
- **Jeda terlama** jauh di atas 33 ms = ada sentakan. Lihat apakah `Lua` atau `lukis` yang besar.
- `Lua` besar: ada pekerjaan berat di satu frame, sering kali memuat gambar atau suara besar.
  Patokan di PC: satu latar 1024x600 sekitar 25 ms, satu pose tokoh sekitar 2 ms. Jadi saat
  pindah adegan, muat **satu latar per putaran** `setiap_frame`, jangan semuanya sekaligus.
  Di Windows, antivirus memeriksa setiap berkas baru saat pertama dibuka (sekitar 10 ms per
  gambar). Simulator membuka semua berkas game sekali sebelum game dimulai, jadi game yang baru
  disalin bisa menunggu 1-2 detik di awal, tetapi tidak tersendat di tengah permainan.
- `lukis` besar: terlalu banyak gambar besar bertumpuk. Gabungkan latar yang diam ke satu kanvas.
  Gambar besar yang ukurannya berubah terus (kamera zoom) lebih berat daripada yang ukurannya
  tetap, karena harus dibesarkan ulang setiap frame.
- Memori gambar terus naik setiap pindah adegan: ada gambar yang lupa dilepas.

Di laptop anak, error membuat game ditutup dengan pesan ramah. Jadi pastikan game bebas error
di simulator dulu.

Batas yang dijaga SanagiOS (rincian di API_GAME.md bagian 4): satu bagian kode maks 1 detik
(file `main.lua` dari atas sampai bawah maks 3 detik), memori Lua 32 MB,
gambar 64 MB (`lebar x tinggi x 4` byte per gambar), 4000 lukisan per frame.
Pekerjaan berat dipecah dengan `nanti()` atau `setiap_frame()`.

Game **tidak bisa** membaca/menulis file, membuka koneksi internet sendiri, atau menjalankan
program lain. Ini sengaja, demi keamanan anak. Satu-satunya jalan ke internet adalah video
dari `https://` dengan izin `"internet"` yang disetujui orang tua.

## 8. Periksa sebelum dibagikan

```
sanagi cek hitung_apel
```

Pemeriksa game seperti guru yang memeriksa PR: ia mengecek nama folder, isi `info.lua`, salah
tulis di `main.lua`, fungsi terlarang, dan file yang mencurigakan. Contoh hasil:

```
Memeriksa .../hitung_apel
  PERINGATAN : topik "olahraga" tidak dikenal desktop (bahasa, matematika, sains, logika)
  MASALAH    : info.lua belum menulis `api = 8`
  MASALAH    : main.lua:2 memakai `io` yang tidak tersedia di SanagiOS
Hasil: 2 masalah, 1 peringatan. Perbaiki MASALAH sebelum dibungkus.
```

**MASALAH** wajib diperbaiki. **Peringatan** sebaiknya diperbaiki.

## 9. Bungkus jadi paket `.sanagi`

```
sanagi bungkus hitung_apel
```

Hasilnya `hitung_apel.sanagi`: satu file berisi semua file game, ditambah "surat jalan" berisi
ukuran dan sidik jari setiap file. Jika ada satu byte saja yang berubah di jalan, SanagiOS
menolak paket itu.

**Langkah terakhir: segel penerbit.** Kirim file `.sanagi` itu ke penerbit SanagiOS. Penerbit
mencoba game kamu, lalu memberinya segel digital. Segel itu seperti cap stempel resmi di surat
jalan, dan hanya penerbit yang memegang stempelnya. Game Store SanagiOS hanya menampilkan dan
memasang paket yang bersegel. Jadi game palsu atau game yang diubah orang lain di tengah jalan
tidak akan pernah sampai ke anak. Selama membuat game, kamu tidak butuh segel: cukup coba
foldernya di simulator. Rinciannya ada di API_GAME.md bagian 6.

## 10. Belajar dari contoh

Ada tiga contoh lengkap di folder `contoh/`, setiap bagiannya diberi komentar:

- `contoh/hitung_buah/`: game kuis. Layar judul, soal acak, sentuhan dan tombol angka, suara
  benar/salah, efek membesar dengan kamera, bintang yang tersimpan, papan juara, dan progres untuk Laporan Belajar orang tua.
- `contoh/jalan_jalan/`: game panggung. Tokoh dari sprite sheet (lembarnya dilepas setelah dipotong) berjalan di taman yang lebih
  lebar dari layar (kamera mengikuti), latar dilukis sekali ke kanvas, siang/malam dengan
  cahaya lampu (`atur_campur("kali")` dan `"tambah"`), dan balon kata buatan sendiri di file
  terpisah yang dimuat dengan `pakai("pustaka/balon")`.
- `contoh/nonton_video/`: playlist video. Video `.mpg` dan `.mp4`, putar/jeda, lompat 5 detik,
  garis waktu, pindah otomatis ke video berikutnya, dan contoh video dari internet.

Salin, ubah, dan jadikan game kamu sendiri!

Tips membuat game belajar yang baik:

- Satu layar, satu tugas yang jelas. Tulisan besar (minimal 24) untuk anak kecil.
- Puji jawaban benar, dan beri petunjuk lembut saat salah (jangan menghukum).
- Bisa dimainkan dengan sentuhan **dan** keyboard.
- Lukis yang tidak berubah (latar, peta) sekali ke kanvas; laptop anak lebih hemat baterai.
- Uji dengan `sanagi cek` sebelum dibungkus.
