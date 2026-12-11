#!/bin/sh
# =====================================================================
# pasang.sh — Pemasang satu-baris Kit Pengembang SanagiOS (Linux/macOS)
# =====================================================================
# Jalankan cukup satu baris di terminal:
#   curl -fsSL https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.sh | sh
#
# Yang dilakukan:
#   1. unduh alat `sanagi` (dari repo) + simulator (dari GitHub Releases)
#   2. periksa SHA-256 simulator (tolak bila tak cocok)
#   3. pasang ke folder pengguna (~/.sanagi-sdk) + simulator di dalamnya
#   4. buat perintah `sanagi` di ~/.local/bin dan tambahkan ke PATH
# Sesudahnya: `sanagi baru game-pertamaku`
#
# Pengaturan opsional lewat env:
#   SANAGI_HOME    folder pemasangan (bawaan: ~/.sanagi-sdk)
#   SANAGI_BIN     folder perintah   (bawaan: ~/.local/bin)
#   SANAGI_NO_PATH 1 = jangan ubah PATH (atur sendiri)
# =====================================================================
set -eu

REPO="programmer-iq6-plus/sanagi-sdk"
SIM_TAG="simulator-api7"
# SHA-256 bundel simulator Linux (perbarui bila simulator dirilis ulang).
SIM_SHA256="d32564c0644b9c43163ab25d770bd92b169f4293a383078e2100f6f717efaf7d"
DIR="${SANAGI_HOME:-$HOME/.sanagi-sdk}"
BIN="${SANAGI_BIN:-$HOME/.local/bin}"

# --- alat wajib ---
command -v python3 >/dev/null 2>&1 || {
  echo "Perlu Python 3. Pasang dulu python3, lalu ulangi." >&2; exit 1; }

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

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

echo "SanagiOS SDK: mengunduh alat..."
unduh "https://github.com/$REPO/archive/refs/heads/main.tar.gz" "$TMP/sdk.tar.gz"

echo "Mengunduh simulator ($SIM_TAG)..."
unduh "https://github.com/$REPO/releases/download/$SIM_TAG/sanagi-simulator-linux.tar.gz" "$TMP/sim.tar.gz"

echo "Memeriksa SHA-256 simulator..."
GOT="$(hitung_sha256 "$TMP/sim.tar.gz")"
[ -n "$GOT" ] || { echo "Tak ada sha256sum/shasum untuk verifikasi." >&2; exit 1; }
if [ "$GOT" != "$SIM_SHA256" ]; then
  echo "GAGAL: SHA-256 simulator tak cocok (unduhan rusak atau diubah)." >&2
  echo "  diharapkan: $SIM_SHA256" >&2
  echo "  didapat   : $GOT" >&2
  exit 1
fi
echo "  OK."

echo "Memasang ke $DIR ..."
rm -rf "$DIR"; mkdir -p "$DIR"
tar -xzf "$TMP/sdk.tar.gz" -C "$TMP"
SRC="$(find "$TMP" -maxdepth 1 -type d -name 'sanagi-sdk-*' | head -n1)"
[ -n "$SRC" ] || { echo "Isi alat tak ditemukan dalam unduhan." >&2; exit 1; }
cp -R "$SRC"/. "$DIR"/
mkdir -p "$DIR/simulator"
tar -xzf "$TMP/sim.tar.gz" -C "$DIR/simulator"
chmod +x "$DIR/simulator/sanagi-simulator" 2>/dev/null || true

# --- perintah `sanagi` di PATH ---
mkdir -p "$BIN"
cat > "$BIN/sanagi" <<EOF
#!/bin/sh
exec python3 "$DIR/sanagi.py" "\$@"
EOF
chmod +x "$BIN/sanagi"

echo ""
echo "Selesai! Alat terpasang: $BIN/sanagi (kit di $DIR)"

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
