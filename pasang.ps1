# =====================================================================
# pasang.ps1 - Pemasang satu-baris Kit Pengembang SanagiOS (Windows)
# =====================================================================
# Jalankan cukup satu baris di PowerShell:
#   irm https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.ps1 | iex
#
# Yang dilakukan:
#   1. unduh alat `sanagi` (BINER .exe mandiri) + simulator dari GitHub Releases
#   2. periksa SHA-256 keduanya (tolak bila tak cocok)
#   3. siapkan semua berkas baru di folder sementara (folder kit belum disentuh)
#   4. pasang ke folder pengguna (%LOCALAPPDATA%\sanagi-sdk): simulator, contoh, dokumen
#   5. tambahkan folder itu ke PATH pengguna supaya `sanagi` dikenali
# Sesudahnya: sanagi baru game-pertamaku
#
# Pasang ulang itu AMAN: pemasang hanya menimpa berkas milik kit dan tidak
# menghapus apa pun di folder kit.
#   - Game atau berkas lain buatanmu tidak disentuh.
#   - Data simpanan simulator (simulator\data, simulator\log) tetap ada.
#   - Contoh/dokumen bawaan yang kamu edit disalin dulu ke cadangan\<waktu>\.
#   Sidik jari berkas kit dicatat di .berkas-kit, supaya editanmu dikenali.
#   Gagal unduh atau SHA-256 tak cocok = kit lama tetap utuh.
#
# Alat `sanagi` sudah berupa biner .exe mandiri (dikompilasi dengan Nuitka,
# membawa Python mini sendiri) - developer TIDAK perlu memasang Python.
#
# Pengaturan opsional lewat env:
#   SANAGI_HOME     folder pemasangan (bawaan: %LOCALAPPDATA%\sanagi-sdk)
#   SANAGI_NO_PATH  1 = jangan ubah PATH (atur sendiri)
# =====================================================================
$ErrorActionPreference = 'Stop'

$Repo = 'programmer-iq6-plus/sanagi-sdk'
$Tag = 'simulator-api7'
# SHA-256 (perbarui bila biner/simulator dirilis ulang).
$SanagiSha256 = '302940a618308530e3059c792e47d22d45ce29fa9f0a5a9ff00a74e58f9159cd'  # sanagi-windows.exe
$SimSha256 = '570af29a381cf87242210ae80c66fe427c3c5729f7c86f721be66dd8b096e6e8'     # sanagi-simulator-windows.zip
$Dir = if ($env:SANAGI_HOME) { $env:SANAGI_HOME } else { Join-Path $env:LOCALAPPDATA 'sanagi-sdk' }
$DL = "https://github.com/$Repo/releases/download/$Tag"

function Hitung-Sha($berkas) {
  (Get-FileHash -LiteralPath $berkas -Algorithm SHA256).Hash.ToLower()
}

function Periksa-Sha($berkas, $harapan, $nama) {
  $got = Hitung-Sha $berkas
  if ($got -ne $harapan.ToLower()) {
    throw "SHA-256 $nama tak cocok (unduhan rusak atau diubah). diharapkan $harapan, didapat $got"
  }
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('sanagi_' + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
  Write-Host 'SanagiOS SDK: mengunduh alat sanagi...'
  Invoke-WebRequest -UseBasicParsing "$DL/sanagi-windows.exe" -OutFile "$tmp\sanagi.exe"
  Periksa-Sha "$tmp\sanagi.exe" $SanagiSha256 'alat sanagi'

  Write-Host 'Mengunduh simulator...'
  Invoke-WebRequest -UseBasicParsing "$DL/sanagi-simulator-windows.zip" -OutFile "$tmp\sim.zip"
  Periksa-Sha "$tmp\sim.zip" $SimSha256 'simulator'

  Write-Host 'Mengunduh contoh & dokumen...'
  Invoke-WebRequest -UseBasicParsing "https://github.com/$Repo/archive/refs/heads/main.zip" -OutFile "$tmp\sdk.zip"

  # --- Siapkan semua berkas baru di folder sementara dulu ---
  $baru = Join-Path $tmp 'baru'
  New-Item -ItemType Directory -Force -Path "$baru\simulator" | Out-Null
  Expand-Archive "$tmp\sim.zip" -DestinationPath "$baru\simulator" -Force
  Expand-Archive "$tmp\sdk.zip" -DestinationPath $tmp -Force
  $src = Get-ChildItem -Directory $tmp | Where-Object { $_.Name -like 'sanagi-sdk-*' } | Select-Object -First 1
  foreach ($d in 'contoh', 'dokumen') {
    if (-not $src -or -not (Test-Path (Join-Path $src.FullName $d))) {
      throw 'Contoh & dokumen tidak lengkap. Kit lama tidak diubah.'
    }
    Copy-Item -Recurse -Force (Join-Path $src.FullName $d) (Join-Path $baru $d)
  }
  Copy-Item "$tmp\sanagi.exe" "$baru\sanagi.exe"

  # Program yang sedang berjalan tidak bisa ditimpa: periksa SEBELUM mengubah apa pun.
  foreach ($f in 'sanagi.exe', 'simulator\sanagi-simulator.exe') {
    $p = Join-Path $Dir $f
    if (Test-Path -LiteralPath $p) {
      try { [System.IO.File]::Open($p, 'Open', 'ReadWrite', 'None').Close() }
      catch { throw "$f sedang dipakai. Tutup simulator, lalu jalankan pemasang lagi. Kit lama tidak diubah." }
    }
  }

  # --- Timpa berkas milik kit satu per satu ---
  Write-Host "Memasang ke $Dir ..."
  New-Item -ItemType Directory -Force -Path $Dir | Out-Null
  $catatan = Join-Path $Dir '.berkas-kit'           # isi: <sha256> <jalur>
  $cadangan = Join-Path $Dir ('cadangan\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  $adaCadangan = $false
  $lama = @{}
  if (Test-Path -LiteralPath $catatan) {
    foreach ($b in [System.IO.File]::ReadAllLines($catatan)) {
      $h, $f = $b -split ' ', 2
      if ($f) { $lama[$f] = $h }
    }
  }
  $isi = @()
  $akar = (Get-Item -LiteralPath $baru).FullName.Length + 1
  foreach ($b in Get-ChildItem -LiteralPath $baru -Recurse -File -Force) {
    $f = $b.FullName.Substring($akar)
    if ($f -match '^simulator\\(data|log)\\') { continue }                 # milik pengguna
    $hBaru = Hitung-Sha $b.FullName
    $isi += "$hBaru $f"
    $tujuan = Join-Path $Dir $f
    if (Test-Path -LiteralPath $tujuan) {
      $hKini = Hitung-Sha $tujuan
      if ($hKini -eq $hBaru) { continue }
      if ($f -match '^(contoh|dokumen)\\' -and $hKini -ne $lama[$f]) {     # diedit kreator
        $c = Join-Path $cadangan $f
        New-Item -ItemType Directory -Force -Path (Split-Path $c) | Out-Null
        Copy-Item -LiteralPath $tujuan $c
        $adaCadangan = $true
      }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $tujuan) | Out-Null
    Copy-Item -LiteralPath $b.FullName "$tujuan.baru-kit" -Force           # salin lalu ganti nama:
    Move-Item -LiteralPath "$tujuan.baru-kit" $tujuan -Force               # tak ada berkas setengah jadi
  }
  [System.IO.File]::WriteAllLines($catatan, [string[]]$isi)

  Write-Host ''
  Write-Host "Selesai! Kit terpasang di $Dir"
  if ($adaCadangan) { Write-Host "Contoh/dokumen yang berbeda dari bawaan disimpan di: $cadangan" }
  Write-Host 'Simpan game-mu di folder sendiri (mis. Documents\game-sanagi), bukan di folder kit.'

  if ($env:SANAGI_NO_PATH -eq '1') {
    Write-Host "PATH tidak diubah. Jalankan langsung: $Dir\sanagi.exe baru game-pertamaku"
  } else {
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($userPath -split ';') -notcontains $Dir) {
      $newPath = if ([string]::IsNullOrEmpty($userPath)) { $Dir } else { "$userPath;$Dir" }
      [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    }
    $env:Path = "$env:Path;$Dir"
    Write-Host "Folder kit ditambahkan ke PATH-mu."
    Write-Host "Buka PowerShell baru agar 'sanagi' dikenali di mana saja, lalu:"
    Write-Host "  sanagi baru game-pertamaku"
  }
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
