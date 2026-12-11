# =====================================================================
# pasang.ps1 - Pemasang satu-baris Kit Pengembang SanagiOS (Windows)
# =====================================================================
# Jalankan cukup satu baris di PowerShell:
#   irm https://raw.githubusercontent.com/programmer-iq6-plus/sanagi-sdk/main/pasang.ps1 | iex
#
# Yang dilakukan:
#   1. unduh alat `sanagi` (BINER .exe mandiri) + simulator dari GitHub Releases
#   2. periksa SHA-256 keduanya (tolak bila tak cocok)
#   3. pasang ke folder pengguna (%LOCALAPPDATA%\sanagi-sdk): simulator, contoh, dokumen
#   4. tambahkan folder itu ke PATH pengguna supaya `sanagi` dikenali
# Sesudahnya: sanagi baru game-pertamaku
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
$SanagiSha256 = '10b88ca337d36c16e308a351b45c09b9e8f13937edda5802f0a44064d6e770d7'  # sanagi-windows.exe
$SimSha256 = '5a6b3becd9e3dba05696ecd051cf20f0c34fdf84c182231993b24ab08a56f49f'     # sanagi-simulator-windows.zip
$Dir = if ($env:SANAGI_HOME) { $env:SANAGI_HOME } else { Join-Path $env:LOCALAPPDATA 'sanagi-sdk' }
$DL = "https://github.com/$Repo/releases/download/$Tag"

function Periksa-Sha($berkas, $harapan, $nama) {
  $got = (Get-FileHash $berkas -Algorithm SHA256).Hash.ToLower()
  if ($got -ne $harapan.ToLower()) {
    throw "SHA-256 $nama tak cocok (unduhan rusak atau diubah). diharapkan $harapan, didapat $got"
  }
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('sanagi_' + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
  Write-Host 'SanagiOS SDK: mengunduh alat sanagi...'
  Invoke-WebRequest "$DL/sanagi-windows.exe" -OutFile "$tmp\sanagi.exe"
  Periksa-Sha "$tmp\sanagi.exe" $SanagiSha256 'alat sanagi'

  Write-Host 'Mengunduh simulator...'
  Invoke-WebRequest "$DL/sanagi-simulator-windows.zip" -OutFile "$tmp\sim.zip"
  Periksa-Sha "$tmp\sim.zip" $SimSha256 'simulator'

  Write-Host 'Mengunduh contoh & dokumen...'
  Invoke-WebRequest "https://github.com/$Repo/archive/refs/heads/main.zip" -OutFile "$tmp\sdk.zip"

  Write-Host "Memasang ke $Dir ..."
  if (Test-Path $Dir) { Remove-Item -Recurse -Force $Dir }
  $simDir = Join-Path $Dir 'simulator'
  New-Item -ItemType Directory -Force -Path $simDir | Out-Null
  Expand-Archive "$tmp\sim.zip" -DestinationPath $simDir -Force
  Expand-Archive "$tmp\sdk.zip" -DestinationPath $tmp -Force
  $src = Get-ChildItem -Directory $tmp | Where-Object { $_.Name -like 'sanagi-sdk-*' } | Select-Object -First 1
  if ($src) {
    foreach ($d in 'contoh', 'dokumen') {
      $p = Join-Path $src.FullName $d
      if (Test-Path $p) { Copy-Item -Recurse -Force $p (Join-Path $Dir $d) }
    }
  }
  Copy-Item "$tmp\sanagi.exe" (Join-Path $Dir 'sanagi.exe') -Force

  Write-Host ''
  Write-Host "Selesai! Kit terpasang di $Dir"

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
