-- =====================================================================
-- Nonton Video — contoh playlist video kit pengembang SanagiOS
-- =====================================================================
-- Memutar beberapa video berurutan. Anak (atau guru) bisa menjeda,
-- melompat 5 detik, dan memilih video lain. Video habis = lanjut ke
-- video berikutnya otomatis.
--
-- Video adalah GAMBAR yang isinya berganti: buka sekali dengan
-- buka_video(), lalu lukis dengan gambar_di() di saat_gambar seperti
-- gambar biasa. Platform hanya memutar; tombol, judul, dan playlist
-- dibuat game sendiri (seperti di bawah), jadi bebas ditata sesuka hati.
--
-- Contoh yang dipakai (lihat API_GAME.md bagian Video):
--   buka_video(file_atau_alamat)          .mpg (ringan), .mp4, atau https://
--   v:putar() v:jeda() v:ke_detik(t)      kendali
--   v:posisi() v:durasi() v:selesai()     keadaan
--   v:sedang_memuat() v:galat() v:ukuran()       memuat dari internet / pesan galat
--   v:tutup()                             lepaskan memori sebelum video berikutnya
--
-- Tombol: SPASI = putar/jeda, KIRI/KANAN = mundur/maju 5 detik,
--         ATAS/BAWAH = pilih video, ENTER = putar video terpilih.
--         Klik video = putar/jeda, klik judul di daftar = putar video itu.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Data tetap: playlist. `sumber` boleh nama file di folder video/ atau
-- alamat https:// (butuh internet dan izin = { "internet" } di info.lua
-- yang disetujui orang tua).
-- ---------------------------------------------------------------------
local PLAYLIST = {
  { judul = "Pembuka: Mandelbrot", sumber = "1_pembuka.mpg" },
  { judul = "Permainan Kehidupan",      sumber = "2_kehidupan.mp4" },
  -- Contoh video dari internet (hapus tanda "--" untuk mencoba):
  -- { judul = "Dari internet", sumber = "https://contoh.sekolah.id/video/belajar.mp4" },
}
local LAYAR = { x = 40, y = 70, w = 640, h = 360 }     -- kotak tempat video
local DAFTAR_X = 710                                    -- kolom daftar video

-- ---------------------------------------------------------------------
-- Status
-- ---------------------------------------------------------------------
local nomor = 1          -- video yang sedang dibuka
local pilih = 1          -- video yang disorot di daftar
local video = nil        -- objek video yang sedang dibuka
local pesan = nil        -- pesan galat untuk ditampilkan

-- ---------------------------------------------------------------------
-- Bantuan
-- ---------------------------------------------------------------------

-- Detik -> "m:ss"
local function jam(d)
  d = math.floor(d or 0)
  return string.format("%d:%02d", d // 60, d % 60)
end

-- Buka video nomor n (video lama ditutup dulu supaya memorinya kembali).
local function buka(n)
  if video then video:tutup() end
  nomor, pilih = n, n
  local galat
  video, galat = buka_video(PLAYLIST[n].sumber)
  pesan = galat
  if video then video:putar() end
end

local function putar_jeda()
  if not video then return end
  if video:sedang_putar() then video:jeda() else video:putar() end
end

local function lompat(detik)
  if video then video:ke_detik(math.max(0, video:posisi() + detik)) end
end

-- ---------------------------------------------------------------------
-- Waktu: video habis -> lanjut ke berikutnya (kembali ke awal di akhir)
-- ---------------------------------------------------------------------
setiap_frame(function(dt)
  if video and video:selesai() then
    buka(nomor % #PLAYLIST + 1)
  end
  if video and video:galat() then pesan = video:galat() end
end)

-- ---------------------------------------------------------------------
-- Gambar
-- ---------------------------------------------------------------------
saat_gambar(function()
  atur_latar(0x10233D)

  atur_warna(0xFFFFFF)
  atur_huruf(34)
  tulis_di("Nonton Video", LAYAR.x, 18)

  -- Bingkai hitam, lalu video diperbesar/diperkecil supaya pas (rasio tetap).
  atur_warna(0x000000)
  kotak_di("isi", LAYAR.x, LAYAR.y, LAYAR.w, LAYAR.h, 12)
  local w, h = 0, 0
  if video then w, h = video:ukuran() end
  if w > 0 then
    local s = math.min(LAYAR.w / w, LAYAR.h / h)
    local x = LAYAR.x + (LAYAR.w - w * s) / 2
    local y = LAYAR.y + (LAYAR.h - h * s) / 2
    atur_warna(0xFFFFFF)
    gambar_di(video, x, y, 0, s, s)
  end

  -- Tulisan di atas video: memuat / galat / jeda.
  atur_warna(0xFFFFFF)
  atur_huruf(28)
  local tengah = LAYAR.y + LAYAR.h / 2 - 18
  if pesan then
    atur_warna(0xFF8A80)
    tulis_di(pesan, LAYAR.x + 20, tengah, LAYAR.w - 40, "tengah")
  elseif video and video:sedang_memuat() then
    tulis_di("Memuat...", LAYAR.x, tengah, LAYAR.w, "tengah")
  elseif video and not video:sedang_putar() then
    tulis_di("Jeda (SPASI)", LAYAR.x, tengah, LAYAR.w, "tengah")
  end

  -- Garis waktu: posisi / durasi.
  local pos, dur = 0, nil
  if video then pos, dur = video:posisi(), video:durasi() end
  local gy = LAYAR.y + LAYAR.h + 24
  atur_warna(0x3A5A80)
  kotak_di("isi", LAYAR.x, gy, LAYAR.w, 10, 5)
  if dur then
    atur_warna(0xFFD166)
    kotak_di("isi", LAYAR.x, gy, LAYAR.w * math.min(1, pos / dur), 10, 5)
  end
  atur_warna(0xC8D6E5)
  atur_huruf(22)
  tulis_di(jam(pos) .. " / " .. (dur and jam(dur) or "--:--"), LAYAR.x, gy + 20)
  tulis_di("SPASI jeda   KIRI/KANAN 5 detik   ATAS/BAWAH pilih   ENTER putar",
           LAYAR.x, gy + 56, LAYAR.w + 300)

  -- Daftar video.
  atur_huruf(24)
  atur_warna(0xFFFFFF)
  tulis_di("Daftar", DAFTAR_X, LAYAR.y)
  for i, item in ipairs(PLAYLIST) do
    local y = LAYAR.y + 40 + (i - 1) * 56
    atur_warna(i == pilih and 0x2D9CDB or 0x1B3A5C)
    kotak_di("isi", DAFTAR_X, y, 280, 46, 10)
    atur_warna(i == nomor and 0xFFD166 or 0xFFFFFF)
    atur_huruf(20)
    tulis_di(i .. ". " .. item.judul, DAFTAR_X + 12, y + 11, 260)
  end
end)

-- ---------------------------------------------------------------------
-- Masukan
-- ---------------------------------------------------------------------
saat_tombol(function(t)
  if t == "SPASI" then putar_jeda()
  elseif t == "KIRI" then lompat(-5)
  elseif t == "KANAN" then lompat(5)
  elseif t == "ATAS" then pilih = (pilih - 2) % #PLAYLIST + 1
  elseif t == "BAWAH" then pilih = pilih % #PLAYLIST + 1
  elseif t == "ENTER" then buka(pilih)
  end
end)

saat_sentuh(function(x, y, jenis)
  if jenis ~= "tekan" then return end
  if x >= LAYAR.x and x < LAYAR.x + LAYAR.w and y >= LAYAR.y and y < LAYAR.y + LAYAR.h then
    putar_jeda()
    return
  end
  for i = 1, #PLAYLIST do
    local ky = LAYAR.y + 40 + (i - 1) * 56
    if x >= DAFTAR_X and x < DAFTAR_X + 280 and y >= ky and y < ky + 46 then buka(i) end
  end
end)

-- Mulai dari video pertama.
buka(1)
