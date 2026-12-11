#!/usr/bin/env python3
# =====================================================================
# sanagi — Alat tunggal kit pengembang game SanagiOS
# =====================================================================
# Satu perintah untuk semua langkah membuat game:
#
#   sanagi baru <nama> ["Judul"]   buat folder game baru dari templat
#   sanagi jalan <folder>          jalankan game di simulator (muat ulang
#                                  otomatis saat file disimpan)
#   sanagi cek <folder>            periksa game (aman & sesuai aturan)
#   sanagi bungkus <folder>        bungkus jadi paket <nama>.sanagi untuk
#                                  dikirim ke toko (lewat Pull Request)
#
# Analogi: ini "pisau lipat" kreator. "baru" = buku bergaris siap tulis,
# "jalan" = panggung latihan, "cek" = juri yang memeriksa aturan, "bungkus"
# = kardus kiriman. Paket yang kamu bungkus BELUM bertanda tangan; yang
# menandatangani adalah pengelola toko setelah kirimanmu diterima.
#
# DUA MODE menjalankan alat ini:
#   1. Biner mandiri (sanagi / sanagi.exe) — dikompilasi dengan Nuitka,
#      membawa Python mini sendiri. Developer TIDAK perlu memasang Python.
#   2. Naskah (python3 sanagi.py) — untuk pemasangan manual/sumber.
# Dalam kedua mode, `baru` dan `bungkus` dijalankan DI DALAM proses ini
# (mengimpor alat/, tanpa memanggil "python" dari luar), supaya biner
# mandiri tetap bekerja walau Python tidak terpasang di PC.
#
# `jalan` & `cek` memakai simulator (sanagi-simulator) yang diunduh dari
# GitHub Releases dan diletakkan di folder simulator/ oleh pemasang.
#
# Alur:
#   main() -> baca perintah -> dispatch:
#     baru/bungkus -> panggil alat.game_baru.main / alat.buat_paket.main
#     jalan/cek     -> cari simulator -> jalankan dari foldernya (agar aset/
#                      ketemu), game diberikan sebagai jalur absolut
# =====================================================================
import os
import subprocess
import sys

# AKAR = folder tempat berkas ini berada. Untuk biner Nuitka, __file__ berada
# di folder sementara hasil ekstraksi; pencarian simulator di bawah TIDAK
# bergantung padanya (lihat _folder_simulator).
AKAR = os.path.dirname(os.path.abspath(__file__))
if AKAR not in sys.path:
    sys.path.insert(0, AKAR)

from alat import game_baru, buat_paket  # noqa: E402  (setelah sys.path diatur)

BANTUAN = """sanagi — kit pengembang game SanagiOS

Perintah:
  sanagi baru <nama> ["Judul Game"]   buat folder game baru dari templat
  sanagi jalan <folder>               jalankan game di simulator
  sanagi cek <folder>                 periksa game (aman & sesuai aturan)
  sanagi bungkus <folder> [keluaran]  bungkus jadi paket .sanagi

Contoh:
  sanagi baru hitung_apel "Hitung Apel"
  sanagi jalan hitung_apel
  sanagi cek hitung_apel
  sanagi bungkus hitung_apel

Simulator (untuk 'jalan' & 'cek') dipasang oleh pemasang di folder sanagi-sdk
milikmu. Untuk menunjuk lokasi lain, pakai env SANAGI_SIM.
Baca PANDUAN_KREATOR.md untuk langkah lengkap."""


def _folder_simulator():
    """Daftar folder tempat simulator mungkin berada, urut prioritas.
    Tidak bergantung pada __file__ supaya biner mandiri tetap menemukannya."""
    dirs = []
    rumah = os.environ.get("SANAGI_HOME")
    if rumah:
        dirs.append(os.path.join(rumah, "simulator"))
    if os.name == "nt":
        la = os.environ.get("LOCALAPPDATA")
        if la:
            dirs.append(os.path.join(la, "sanagi-sdk", "simulator"))
    else:
        dirs.append(os.path.join(os.path.expanduser("~"), ".sanagi-sdk", "simulator"))
    dirs.append(os.path.join(AKAR, "simulator"))  # mode sumber (naskah di repo)
    return dirs


def cari_simulator():
    """Cari program simulator: env SANAGI_SIM, lalu folder-folder standar."""
    s = os.environ.get("SANAGI_SIM")
    if s and os.path.isfile(s):
        return s
    for d in _folder_simulator():
        for nama in ("sanagi-simulator", "sanagi-simulator.exe"):
            p = os.path.join(d, nama)
            if os.path.isfile(p):
                return p
    return None


def jalankan_simulator(mode, args):
    """Jalankan simulator (jalan/cek). Game diberikan sebagai jalur absolut,
    simulator dijalankan DARI foldernya sendiri supaya aset/ ditemukan."""
    if not args:
        sys.exit("pakai: sanagi %s <folder>" % ("jalan" if mode == "--kreator" else "cek"))
    sim = cari_simulator()
    if not sim:
        sys.exit(
            "Simulator tidak ditemukan.\n"
            "Pasang ulang kit (pemasang menaruh simulator otomatis), atau tunjuk lokasinya:\n"
            "  SANAGI_SIM=/jalur/ke/sanagi-simulator"
        )
    game = os.path.abspath(args[0])
    return subprocess.call([sim, mode, game], cwd=os.path.dirname(sim))


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help", "bantuan"):
        print(BANTUAN)
        return 0
    perintah = sys.argv[1]
    args = sys.argv[2:]
    if perintah == "baru":
        return game_baru.main(args)
    if perintah == "bungkus":
        return buat_paket.main(args)
    if perintah == "jalan":
        return jalankan_simulator("--kreator", args)
    if perintah == "cek":
        return jalankan_simulator("--periksa", args)
    print("Perintah tidak dikenal: %s\n" % perintah)
    print(BANTUAN)
    return 2


if __name__ == "__main__":
    sys.exit(main())
