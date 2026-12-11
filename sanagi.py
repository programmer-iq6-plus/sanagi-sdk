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
# baru & bungkus hanya butuh Python 3 (tanpa pustaka tambahan). jalan & cek
# memakai simulator (sanagi-simulator) yang diunduh dari GitHub Releases dan
# diletakkan di folder simulator/ (atau tunjuk lewat env SANAGI_SIM).
#
# Alur:
#   main() -> baca perintah -> dispatch:
#     baru/bungkus -> jalankan alat/*.py (subprocess python yang sama)
#     jalan/cek     -> cari simulator -> jalankan dari foldernya (agar aset/
#                      ketemu), game diberikan sebagai jalur absolut
# =====================================================================
import os
import subprocess
import sys

AKAR = os.path.dirname(os.path.abspath(__file__))
ALAT = os.path.join(AKAR, "alat")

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

Simulator (untuk 'jalan' & 'cek') diunduh dari GitHub Releases, lalu
diletakkan di folder simulator/ (atau tunjuk dengan env SANAGI_SIM).
Baca dokumen/PANDUAN_KREATOR.md untuk langkah lengkap."""


def cari_simulator():
    """Cari program simulator: env SANAGI_SIM, lalu folder simulator/."""
    s = os.environ.get("SANAGI_SIM")
    if s and os.path.isfile(s):
        return s
    for nama in ("sanagi-simulator", "sanagi-simulator.exe"):
        p = os.path.join(AKAR, "simulator", nama)
        if os.path.isfile(p):
            return p
    return None


def jalankan_alat(skrip, args):
    """Jalankan alat/<skrip> dengan Python yang sama (baru/bungkus)."""
    return subprocess.call([sys.executable, os.path.join(ALAT, skrip), *args])


def jalankan_simulator(mode, args):
    """Jalankan simulator (jalan/cek). Game diberikan sebagai jalur absolut,
    simulator dijalankan DARI foldernya sendiri supaya aset/ ditemukan."""
    if not args:
        sys.exit("pakai: sanagi %s <folder>" % ("jalan" if mode == "--kreator" else "cek"))
    sim = cari_simulator()
    if not sim:
        sys.exit(
            "Simulator belum ada.\n"
            "Unduh 'sanagi-simulator' (Linux) atau 'sanagi-simulator.exe' (Windows)\n"
            "beserta folder aset/ dari GitHub Releases sanagi-sdk, lalu letakkan di:\n"
            "  %s\n"
            "atau tunjuk dengan: SANAGI_SIM=/jalur/ke/sanagi-simulator" % os.path.join(AKAR, "simulator")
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
        return jalankan_alat("game_baru.py", args)
    if perintah == "bungkus":
        return jalankan_alat("buat_paket.py", args)
    if perintah == "jalan":
        return jalankan_simulator("--kreator", args)
    if perintah == "cek":
        return jalankan_simulator("--periksa", args)
    print("Perintah tidak dikenal: %s\n" % perintah)
    print(BANTUAN)
    return 2


if __name__ == "__main__":
    sys.exit(main())
