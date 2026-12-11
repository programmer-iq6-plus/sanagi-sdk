# Kit Pengembang SanagiOS (sanagi-sdk)

Kit untuk membuat **game belajar** bagi SanagiOS (laptop belajar anak). Game ditulis
dengan **Lua**, dijalankan di simulator, lalu dibungkus jadi paket `.sanagi` untuk
dikirim ke toko game.

Analogi: SanagiOS adalah **panggung**, dan game kamu adalah **pertunjukannya**. Kit ini
berisi panggung latihan (simulator) + perlengkapan supaya kamu bisa berlatih di rumah
sebelum tampil.

## Pasang (satu baris)

**Tidak perlu memasang Python** — alat `sanagi` sudah berupa biner mandiri. Cukup tempel satu baris:

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.ps1 | iex
```

**Linux / macOS:**

```sh
curl -fsSL https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.sh | sh
```

Pemasang mengunduh biner `sanagi` + simulator (keduanya diperiksa SHA-256-nya), memasang ke
folder pengguna, lalu menambahkan `sanagi` ke PATH. **Buka terminal baru**, lalu langsung:

```
sanagi baru game-pertamaku
sanagi jalan game-pertamaku
```

> **Dari sumber (butuh Python 3):** biner `sanagi` dikompilasi dari `sanagi.py` + `alat/` di repo
> ini. Untuk memakai langsung dari sumber, salin repo lalu jalankan `python3 sanagi.py ...`
> (`./sanagi` di Linux/macOS, `sanagi.bat` di Windows), dan unduh simulator dari
> [Releases](https://github.com/programmer-iq6-plus/sanagi-sdk/releases) ke folder
> [`simulator/`](simulator/) — lihat [`simulator/BACA.md`](simulator/BACA.md).

## Mulai cepat

Semua lewat satu alat **`sanagi`**:

```
sanagi baru hitung_apel "Hitung Apel"   # buat folder game baru dari templat
sanagi jalan hitung_apel                # jalankan di simulator (muat ulang otomatis)
sanagi cek hitung_apel                  # periksa: aman & sesuai aturan
sanagi bungkus hitung_apel              # bungkus jadi hitung_apel.sanagi
```

Coba dulu contoh yang sudah jadi:

```
sanagi jalan contoh/hitung_buah    # kuis sederhana
sanagi jalan contoh/jalan_jalan    # panggung dengan karakter & balon kata
sanagi jalan contoh/nonton_video   # pemutar video
```

## Isi kit

| Folder/berkas | Isi |
| --- | --- |
| `pasang.ps1` / `pasang.sh` | pemasang satu-baris (Windows / Linux-macOS) |
| `sanagi` / `sanagi.bat` | alat utama (peluncur `sanagi.py`) |
| `alat/` | `game_baru.py` (buat game), `buat_paket.py` (bungkus paket) |
| `dokumen/API_GAME.md` | kontrak API game: fungsi Lua, `info.lua`, versi API, batas pengaman |
| `dokumen/PANDUAN_KREATOR.md` | panduan lengkap membuat game langkah demi langkah |
| `dokumen/EULA.md` | perjanjian lisensi (sama dengan `EULA.txt`) |
| `contoh/` | contoh game siap jalan |
| `simulator/` | tempat simulator diletakkan (diunduh dari Releases) |

## Versi API

Kit ini untuk **API game versi 7** (Edisi Stabil). Fungsi yang sudah ada tidak akan dihapus
atau diubah artinya; tambahan baru hanya menambah, tidak merusak game lama. Rinciannya di
[`dokumen/API_GAME.md`](dokumen/API_GAME.md).

## Mengirim game ke toko

Setelah `sanagi bungkus` menghasilkan `.sanagi`, kirim game lewat **Pull Request** ke repo
toko (lihat panduan di `dokumen/PANDUAN_KREATOR.md`). Pengelola toko yang memeriksa dan
**menandatangani** paketmu — kamu tidak perlu kunci tanda tangan apa pun.

## Lisensi

Pemakaian kit tunduk pada **[`EULA.txt`](EULA.txt)**, termasuk larangan membongkar
(reverse engineering) simulator. Game buatanmu tetap milikmu.

Font: SIL Open Font License (lihat berkas lisensi font di dalam paket simulator).
Emoji: Twemoji (CC-BY 4.0).
