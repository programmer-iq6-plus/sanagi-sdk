#!/usr/bin/env python3
# =====================================================================
# game_baru.py — Membuat folder game baru dari templat (kit pengembang)
# =====================================================================
# Analogi: ini "buku tulis yang sudah bergaris". Kreator tidak mulai dari
# kertas kosong: folder game langsung berisi info.lua (kartu di desktop)
# dan main.lua kecil yang SUDAH bisa dimainkan. Tinggal diubah sedikit
# demi sedikit sambil dilihat di simulator.
#
# Cara pakai (lewat alat 'sanagi'):
#   sanagi baru hitung_apel                 -> folder ./hitung_apel
#   sanagi baru hitung_apel "Hitung Apel"   -> judul kartu sendiri
#   sanagi baru hitung_apel "" folder/induk -> dibuat di folder lain
# (setara memanggil langsung: python3 game_baru.py hitung_apel ...)
#
# Alur:
#   1. periksa nama folder: huruf kecil, angka, _ (maks 48), belum ada
#   2. tulis info.lua (data kartu, api = 7) dan main.lua (contoh lengkap
#      gaya panggung: saat_gambar, sentuh, tombol, suara, simpan skor terbaik,
#      simpan.progres untuk Laporan Belajar orang tua)
#   3. tampilkan langkah selanjutnya (jalankan, periksa, bungkus)
# Hanya memakai pustaka bawaan Python.
# =====================================================================
import os
import re
import sys

API_SEKARANG = 7

INFO = '''-- info.lua: data kartu game di desktop SanagiOS.
-- Hanya DATA (tidak boleh memanggil fungsi). Semua kolom boleh dihapus.
return {
  nama      = "{judul}",
  deskripsi = "Tulis keterangan singkat game di sini",
  kategori  = "Permainan",
  jenjang   = "3-6",        -- "3-6", "7-11", atau "12-15"
  topik     = "logika",     -- "bahasa", "matematika", "sains", atau "logika"
  ikon_teks = "{ikon}",     -- 1-2 huruf di kotak ikon (jika tidak ada icon.png)
  warna     = 0x4F8EF7,     -- warna kotak ikon
  versi     = "0.1.0",      -- versi game kamu sendiri
  api       = {api},        -- versi API game (lihat API_GAME.md bagian 7)
}
'''

MAIN = '''-- =====================================================================
-- {judul}
-- =====================================================================
-- Templat awal dari game_baru.py. Game kecil ini SUDAH bisa dimainkan:
-- klik bintang (atau tekan SPASI) sebanyak-banyaknya dalam 10 detik.
-- Skor terbaik disimpan, jadi besok masih diingat.
--
-- Cara kerja (gaya panggung, seperti LÖVE):
--   status      : variabel di bawah (skor, sisa, main, denyut)
--   gambar()    : melukis SELURUH layar dari status, sekitar 30x per detik
--   setiap_frame: menghitung waktu (hitung mundur, efek denyut)
--   saat_sentuh / saat_tombol: hanya mengubah status
--
-- Alur:
--   mulai()          skor = 0, hitung mundur 10 detik
--   klik / SPASI  -> tambah_skor(): +1, bintang membesar sebentar
--   waktu habis   -> selesai(): simpan skor, tampilkan skor terbaik,
--                    ENTER = main lagi
-- Ubah sedikit, simpan file, lihat simulator memuat ulang sendiri.
-- =====================================================================

local LAMA = 10                                   -- detik per ronde
local BX, BY, BR = 512, 320, 100                  -- bintang: titik pusat dan jari-jari
local skor, sisa, main = 0, LAMA * 1000, false    -- sisa dalam milidetik
local denyut = 0                                  -- sisa efek denyut (ms)
local terbaik = simpan.baca("terbaik", 0)

-- Tambah satu poin dan beri efek "denyut" pada bintang.
local function tambah_skor()
  if not main then return end
  skor = skor + 1
  denyut = 160
end

-- Waktu habis: simpan skor lalu tampilkan papan juara singkat.
local function selesai()
  main = false
  if skor > terbaik then
    simpan.tulis("terbaik", skor)
    terbaik = skor
    suara("betul.wav")
  end
  simpan.tambah("ronde", {skor = skor})
  simpan.pangkas("ronde", 100)                    -- cukup 100 ronde terakhir
  -- Laporan Belajar orang tua: "sampai mana" anak (API 6).
  simpan.progres("Skor terbaik " .. terbaik)
end

-- Mulai ronde baru.
local function mulai()
  skor, sisa, main, denyut = 0, LAMA * 1000, true, 0
end

-- Melukis layar dari status (dipanggil setiap frame).
local function gambar()
  atur_huruf(44)
  atur_warna(0x333333)
  tulis_di("{judul}", 0, 40, LEBAR, "tengah")
  atur_huruf(36)
  atur_warna(0x4F8EF7)
  tulis_di("Skor: " .. skor, 0, 110, LEBAR, "tengah")

  -- Bintang (lingkaran kuning) membesar sebentar saat diklik.
  local s = 1 + denyut / 800
  simpan_kamera()
  geser_kamera(BX, BY)
  skala_kamera(s)
  atur_warna(0xFFCC00)
  lingkaran_di("isi", 0, 0, BR)
  atur_huruf(30)
  atur_warna(0x333333)
  tulis_di("Klik aku!", -BR, -18, BR * 2, "tengah")
  pulihkan_kamera()

  atur_huruf(30)
  atur_warna(0x666666)
  if main then
    tulis_di("Sisa " .. math.ceil(sisa / 1000) .. " detik", 0, 470, LEBAR, "tengah")
  else
    tulis_di("Selesai! Terbaik: " .. terbaik .. "  (ENTER = lagi)", 0, 470, LEBAR, "tengah")
  end
end

-- Waktu berjalan: hitung mundur dan efek denyut.
setiap_frame(function(dt)
  if denyut > 0 then denyut = math.max(0, denyut - dt) end
  if main then
    sisa = sisa - dt
    if sisa <= 0 then selesai() end
  end
end)

-- Klik / sentuh di dalam lingkaran bintang = poin.
saat_sentuh(function(x, y, jenis)
  local dx, dy = x - BX, y - BY
  if jenis == "tekan" and dx * dx + dy * dy <= BR * BR then tambah_skor() end
end)

-- Tombol: SPASI = poin, ENTER = main lagi setelah selesai.
saat_tombol(function(t)
  if t == "SPASI" then tambah_skor()
  elseif t == "ENTER" and not main then mulai() end
end)

atur_latar(0xFFF7E0)
saat_gambar(gambar)
mulai()
'''


def main(argv=None):
    # argv: daftar argumen tanpa nama program. Bila None, ambil dari sys.argv
    # (dipakai saat dijalankan langsung: python3 game_baru.py ...). Bila alat
    # `sanagi` memanggil fungsi ini, ia mengoper argv sendiri (tanpa proses baru).
    argv = sys.argv[1:] if argv is None else list(argv)
    if len(argv) < 1:
        sys.exit("pakai: sanagi baru <nama_folder> [judul] [folder_induk]")
    nama = argv[0]
    judul = argv[1] if len(argv) > 1 and argv[1] else nama.replace("_", " ").title()
    induk = argv[2] if len(argv) > 2 else "."

    # 1. Periksa nama.
    if not re.fullmatch(r"[a-z0-9_]{1,48}", nama):
        sys.exit(f"Berhenti: nama folder '{nama}' harus huruf kecil, angka, atau _ (maks 48)")
    if any(c in judul for c in ('"', "\\", "\n")):
        sys.exit("Berhenti: judul tidak boleh berisi tanda kutip, garis miring terbalik, atau baris baru")
    folder = os.path.join(induk, nama)
    if os.path.exists(folder):
        sys.exit(f"Berhenti: {folder} sudah ada (tidak ditimpa)")

    # 2. Tulis file templat (akhiran baris LF).
    os.makedirs(folder)
    ikon = "".join(k[0] for k in judul.split()[:2]).upper() or nama[0].upper()
    isi = {
        "info.lua": INFO.replace("{judul}", judul).replace("{ikon}", ikon)
                        .replace("{api}", str(API_SEKARANG)),
        "main.lua": MAIN.replace("{judul}", judul),
    }
    for f, teks in isi.items():
        with open(os.path.join(folder, f), "w", encoding="utf-8", newline="\n") as h:
            h.write(teks)

    # 3. Langkah selanjutnya (semua lewat alat tunggal 'sanagi').
    #    Windows: "sanagi ..."; Linux/macOS: "./sanagi ...".
    s = "sanagi" if os.name == "nt" else "./sanagi"
    print(f"Game baru dibuat: {folder}")
    print("Langkah selanjutnya:")
    print(f"  {s} jalan {folder}     main + muat ulang otomatis saat file disimpan")
    print(f"  {s} cek {folder}       periksa sebelum dibagikan")
    print(f"  {s} bungkus {folder}   bungkus jadi {nama}.sanagi untuk dikirim ke toko")


if __name__ == "__main__":
    main()
