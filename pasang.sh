#!/bin/sh
# =====================================================================
# pasang.sh — Pemasang satu-baris Kit Pengembang SanagiOS (Linux/WSL; macOS belum didukung)
# =====================================================================
# Jalankan cukup satu baris di terminal:
#   curl -fsSL https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.sh | sh
#
# Yang dilakukan:
#   1. unduh alat `sanagi` (BINER mandiri) + simulator dari GitHub Releases
#   2. periksa SHA-256 keduanya (tolak bila tak cocok)
#   3. pasang ke folder pengguna (~/.sanagi-sdk): simulator, contoh, dokumen
#   4. pasang perintah `sanagi` ke ~/.local/bin dan tambahkan ke PATH
# Sesudahnya: `sanagi baru game-pertamaku`
#
# Alat `sanagi` sudah berupa biner mandiri (dikompilasi dengan Nuitka, membawa
# Python mini sendiri) — developer TIDAK perlu memasang Python.
#
# Pengaturan opsional lewat env:
#   SANAGI_HOME    folder pemasangan (bawaan: ~/.sanagi-sdk)
#   SANAGI_BIN     folder perintah   (bawaan: ~/.local/bin)
#   SANAGI_NO_PATH 1 = jangan ubah PATH (atur sendiri)
# =====================================================================
set -eu

REPO="programmer-iq6-plus/sanagi-sdk"
TAG="simulator-api7"
# SHA-256 (perbarui bila biner/simulator dirilis ulang).
SANAGI_SHA256="ee0e8bb0af23e60d4076cac046c63d708b07c25380d03e3750b965031683f085"  # sanagi-linux
SIM_SHA256="94d942da691bf200190690693e37109f6f1c5e601ac1978137b68ff4354a4b56"     # sanagi-simulator-linux.tar.gz
DIR="${SANAGI_HOME:-$HOME/.sanagi-sdk}"
BIN="${SANAGI_BIN:-$HOME/.local/bin}"
DL="https://github.com/$REPO/releases/download/$TAG"

unduh() {  # unduh <url> <tujuan>
  if command -v curl >/dev/null 2>&1; then curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then wget -qO "$2" "$1"
  else echo "Perlu curl atau wget." >&2; exit 1; fi
}

hitung_sha256() {  # hitung_sha256 <berkas> -> cetak hash
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1
  else echo ""; fi
}

periksa_sha() {  # periksa_sha <berkas> <harapan> <nama>
  got="$(hitung_sha256 "$1")"
  [ -n "$got" ] || { echo "Tak ada sha256sum/shasum untuk verifikasi." >&2; exit 1; }
  if [ "$got" != "$2" ]; then
    echo "GAGAL: SHA-256 $3 tak cocok (unduhan rusak atau diubah)." >&2
    echo "  diharapkan: $2" >&2
    echo "  didapat   : $got" >&2
    exit 1
  fi
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "SanagiOS SDK: mengunduh alat sanagi..."
unduh "$DL/sanagi-linux" "$TMP/sanagi"
periksa_sha "$TMP/sanagi" "$SANAGI_SHA256" "alat sanagi"

echo "Mengunduh simulator..."
unduh "$DL/sanagi-simulator-linux.tar.gz" "$TMP/sim.tar.gz"
periksa_sha "$TMP/sim.tar.gz" "$SIM_SHA256" "simulator"

echo "Mengunduh contoh & dokumen..."
unduh "https://github.com/$REPO/archive/refs/heads/main.tar.gz" "$TMP/sdk.tar.gz"

echo "Memasang ke $DIR ..."
rm -rf "$DIR"; mkdir -p "$DIR/simulator"
tar -xzf "$TMP/sim.tar.gz" -C "$DIR/simulator"
chmod +x "$DIR/simulator/sanagi-simulator" 2>/dev/null || true
tar -xzf "$TMP/sdk.tar.gz" -C "$TMP"
SRC="$(find "$TMP" -maxdepth 1 -type d -name 'sanagi-sdk-*' | head -n1)"
if [ -n "$SRC" ]; then
  for d in contoh dokumen; do [ -d "$SRC/$d" ] && cp -R "$SRC/$d" "$DIR/"; done
fi

mkdir -p "$BIN"
cp "$TMP/sanagi" "$BIN/sanagi"
chmod +x "$BIN/sanagi"

echo ""
echo "Selesai! Alat terpasang: $BIN/sanagi (simulator & contoh di $DIR)"

if [ "${SANAGI_NO_PATH:-0}" = "1" ]; then
  echo "PATH tidak diubah. Jalankan langsung: $BIN/sanagi baru game-pertamaku"
else
  case ":$PATH:" in
    *":$BIN:"*)
      echo "Coba sekarang: sanagi baru game-pertamaku"
      ;;
    *)
      for RC in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
        if [ -f "$RC" ]; then
          if ! grep -q 'SanagiOS SDK PATH' "$RC" 2>/dev/null; then
            printf '\n# SanagiOS SDK PATH\nexport PATH="%s:$PATH"\n' "$BIN" >> "$RC"
          fi
        fi
      done
      echo "Folder $BIN sudah ditambahkan ke PATH-mu."
      echo "Buka terminal baru (atau jalankan: export PATH=\"$BIN:\$PATH\"), lalu:"
      echo "  sanagi baru game-pertamaku"
      ;;
  esac
fi
