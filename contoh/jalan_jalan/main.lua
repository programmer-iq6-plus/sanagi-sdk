-- =====================================================================
-- Jalan-jalan di Taman — contoh game panggung (gaya LÖVE) kit SanagiOS
-- =====================================================================
-- Seorang anak berjalan di taman yang lebih lebar dari layar. Klik tanah
-- untuk menyuruhnya berjalan ke sana (atau tekan KIRI / KANAN). Klik
-- anaknya (atau SPASI) supaya ia bicara. Tekan tombol "Malam" (atau L)
-- untuk menyalakan lampu taman.
--
-- Yang ditunjukkan contoh ini (semua dibuat GAME, bukan platform):
--   sprite sheet   muat_gambar + potongan: 4 pose berjalan dari 1 PNG,
--                  lalu lembar aslinya dilepas (lepas_gambar)
--   karakter       gambar_di dengan skala, dan skala -1 = menghadap kiri
--   kamera         simpan_kamera / geser / pulihkan_kamera mengikuti anak
--   kanvas         buat_kanvas + gambar_ke: latar taman dilukis SEKALI,
--                  lalu ditempel setiap frame (jauh lebih ringan)
--   pencahayaan    campur "kali" menggelapkan layar, campur "tambah"
--                  menyalakan cahaya lampu (gambar cahaya juga dari kanvas)
--   balon kata     pustaka sendiri, dimuat dengan pakai("pustaka/balon")
--   masukan        saat_sentuh, saat_tombol, posisi_mouse, atur_kursor
--
-- Alur:
--   1. main.lua dibaca: muat sprite sheet, lukis kanvas latar/cahaya/malam
--   2. setiap frame: setiap_frame(dt) menggerakkan anak, kamera, waktu
--      balon, dan peralihan siang-malam; lalu gambar() melukis semuanya
--   3. sentuhan dan tombol hanya mengubah status (tujuan, balon, malam)
--
-- Gambar: gambar/anak.png = 4 pose 64 x 96 berjajar (lembar 256 x 96).
-- =====================================================================

local balon = pakai("pustaka/balon")          -- pustaka balon kata milik game ini

-- ---------------------------------------------------------------------
-- Data tetap
-- ---------------------------------------------------------------------
local DUNIA = 2048                -- lebar taman (layar hanya 1024)
local TANAH = 505                 -- garis kaki anak
local SKALA = 1.3                 -- anak digambar 1,3x ukuran sprite
local LAJU = 190                  -- piksel per detik
local POHON = {260, 820, 1380, 1900}
local LAMPU = {540, 1100, 1650}
local TOMBOL_MALAM = {874, 18, 130, 48}       -- x, y, lebar, tinggi (layar)
local KATA = {"Halo!", "Taman ini indah ya", "Ayo jalan-jalan!",
              "Aku suka pohon besar", "Lihat, ada matahari!"}

-- ---------------------------------------------------------------------
-- Gambar: sprite sheet dipotong jadi 4 pose
-- ---------------------------------------------------------------------
local lembar = muat_gambar("anak.png")        -- dicari juga di folder gambar/
local POSE = {}
for i = 0, 3 do POSE[i + 1] = potongan(lembar, i * 64, 0, 64, 96) end
lepas_gambar(lembar)                          -- potongan = salinan, lembarnya tidak dipakai lagi

-- Kanvas latar taman selebar DUNIA, dilukis sekali saja.
local latar = buat_kanvas(DUNIA, TINGGI)
gambar_ke(latar, function()
  -- langit: 20 pita warna, dari biru tua (atas) ke biru muda (bawah)
  for i = 0, 19 do
    local t = i / 19
    local r = math.floor(0x8E + (0xDF - 0x8E) * t)
    local g = math.floor(0xD6 + (0xF5 - 0xD6) * t)
    atur_warna(r * 0x10000 + g * 0x100 + 0xFF)
    kotak_di("isi", 0, i * 22, DUNIA, 23)
  end
  atur_warna(0xFFD54F)
  lingkaran_di("isi", 300, 110, 50)                 -- matahari
  for i, x in ipairs({200, 700, 1300, 1800}) do     -- bukit
    atur_warna(i % 2 == 0 and 0x7CB342 or 0x8BC34A)
    lingkaran_di("isi", x, 600, 300)
  end
  atur_warna(0x6D9F3A)
  kotak_di("isi", 0, 440, DUNIA, 160)               -- rumput
  atur_warna(0xD7B98E)
  kotak_di("isi", 0, 478, DUNIA, 40)                -- jalan setapak
  for _, x in ipairs(POHON) do
    atur_warna(0x795548)
    kotak_di("isi", x - 12, 330, 24, 130, 6)        -- batang
    atur_warna(0x388E3C)
    lingkaran_di("isi", x, 300, 70)                 -- daun
    lingkaran_di("isi", x - 50, 340, 45)
    lingkaran_di("isi", x + 50, 340, 45)
  end
  for _, x in ipairs(LAMPU) do
    atur_warna(0x455A64)
    kotak_di("isi", x - 4, 320, 8, 160, 3)          -- tiang
    atur_warna(0xFFF3C4)
    lingkaran_di("isi", x, 315, 14)                 -- bola lampu
  end
end)

-- Kanvas cahaya: lingkaran bertumpuk yang makin terang ke tengah
-- (ditempel dengan campur "tambah" = cahaya menambah terang layar).
local cahaya = buat_kanvas(320, 320)
gambar_ke(cahaya, function()
  for r = 160, 5, -5 do
    atur_warna(0xFFA040, 0.035)
    lingkaran_di("isi", 160, 160, r)
  end
end)

-- Kanvas malam: satu warna biru tua selayar penuh (ditempel dengan
-- campur "kali" = layar digelapkan dan dibuat kebiruan).
local malam = buat_kanvas(LEBAR, TINGGI)
gambar_ke(malam, function()
  atur_warna(0x27305A)
  kotak_di("isi", 0, 0, LEBAR, TINGGI)
end)

-- ---------------------------------------------------------------------
-- Status
-- ---------------------------------------------------------------------
local x, tujuan = 400, 400        -- posisi anak dan tujuannya (koordinat taman)
local arah = 1                    -- 1 = menghadap kanan, -1 = kiri
local jarak = 0                   -- jarak total berjalan (untuk memilih pose)
local kamera = 0                  -- x taman yang tampil di tepi kiri layar
local kata, sisa_kata = "Halo! Klik tanah untuk berjalan", 3500
local gelap, mau_malam = 0, false -- 0 = siang .. 1 = malam penuh
local sudah_lihat = {}            -- pohon yang sudah dikomentari

-- ---------------------------------------------------------------------
-- Pembantu
-- ---------------------------------------------------------------------
local function batasi(v, a, b) return math.max(a, math.min(b, v)) end

local function di_dalam(px, py, k)
  return px >= k[1] and px < k[1] + k[3] and py >= k[2] and py < k[2] + k[4]
end

-- Kotak anak di layar (untuk klik).
local function kotak_anak()
  return {x - kamera - 42, TANAH - 96 * SKALA, 84, 96 * SKALA}
end

local function bicara(teks)
  kata, sisa_kata = teks, 2500
end

local function ganti_malam()
  mau_malam = not mau_malam
  bicara(mau_malam and "Sudah malam, lampunya menyala!" or "Selamat pagi!")
end

-- ---------------------------------------------------------------------
-- Gerak (seperti love.update)
-- ---------------------------------------------------------------------
setiap_frame(function(dt)
  local d = dt / 1000
  -- anak berjalan menuju tujuan
  local beda = tujuan - x
  if math.abs(beda) > 2 then
    local langkah = math.min(math.abs(beda), LAJU * d)
    arah = beda > 0 and 1 or -1
    x = x + arah * langkah
    jarak = jarak + langkah
  else
    jarak = 0
    -- berhenti dekat pohon yang belum dikomentari: bicara sekali
    for i, px in ipairs(POHON) do
      if math.abs(px - x) < 70 and not sudah_lihat[i] then
        sudah_lihat[i] = true
        bicara("Pohon ini tinggi sekali!")
      end
    end
  end
  -- kamera mengikuti anak dengan lembut (mendekat 10% jaraknya tiap frame)
  local mau = batasi(x - LEBAR / 2, 0, DUNIA - LEBAR)
  kamera = kamera + (mau - kamera) * math.min(1, d * 6)
  if math.abs(mau - kamera) < 0.5 then kamera = mau end
  -- balon kata hilang setelah waktunya habis
  if sisa_kata > 0 then sisa_kata = math.max(0, sisa_kata - dt) end
  -- siang <-> malam berganti pelan dalam 1 detik
  local arah_gelap = mau_malam and 1 or -1
  gelap = batasi(gelap + arah_gelap * d, 0, 1)
end)

-- ---------------------------------------------------------------------
-- Gambar (seperti love.draw)
-- ---------------------------------------------------------------------
local function gambar()
  local kx = math.floor(kamera + 0.5)       -- bulatkan supaya gambar tidak bergetar

  -- 1. Dunia taman, digeser kamera
  simpan_kamera()
  geser_kamera(-kx, 0)
  atur_warna(0xFFFFFF)                      -- putih = warna asli gambar
  gambar_di(latar, 0, 0)
  local pose = jarak > 0 and POSE[1 + (jarak // 14) % 4] or POSE[1]
  -- titik pusat (32, 96) = tengah bawah sprite, jadi skala -1 membalik di tempat
  gambar_di(pose, x, TANAH, 0, arah * SKALA, SKALA, 32, 96)
  pulihkan_kamera()

  -- 2. Pencahayaan malam (koordinat layar)
  if gelap > 0 then
    atur_campur("kali")
    atur_warna(0xFFFFFF, gelap)
    gambar_di(malam, 0, 0)
    atur_campur("tambah")
    for _, lx in ipairs(LAMPU) do
      gambar_di(cahaya, lx - kx, 315, 0, 1, 1, 160, 160)
    end
    atur_warna(0xFFFFFF, gelap * 0.6)
    gambar_di(cahaya, x - kx, TANAH - 60, 0, 0.7, 0.7, 160, 160)   -- cahaya lembut di sekitar anak
    atur_campur("normal")
    atur_warna(0xFFFFFF, gelap)
    for i = 1, 12 do                        -- bintang
      lingkaran_di("isi", (i * 197 - kx * 0.3) % LEBAR, 30 + (i * 53) % 160, 2)
    end
  end

  -- 3. Balon kata di atas kepala anak
  if sisa_kata > 0 then balon(kata, x - kx, TANAH - 96 * SKALA - 6) end

  -- 4. Tampilan atas: judul + tombol siang/malam
  atur_huruf(24)
  atur_warna(gelap > 0.5 and 0xFFFFFF or 0x1F2937)
  tulis_di("Jalan-jalan di Taman", 24, 24)
  local mx, my = posisi_mouse()
  local tx, ty, tl, tt = table.unpack(TOMBOL_MALAM)
  atur_warna(di_dalam(mx, my, TOMBOL_MALAM) and 0x3949AB or 0x5C6BC0)
  kotak_di("isi", tx, ty, tl, tt, 24)
  atur_huruf(22)
  atur_warna(0xFFFFFF)
  tulis_di(mau_malam and "Siang" or "Malam", tx, ty + 11, tl, "tengah")
  atur_huruf(16)
  atur_warna(gelap > 0.5 and 0xE0E7FF or 0x334155)
  tulis_di("Klik tanah = berjalan   Klik anak = bicara   L = siang/malam   Esc = rumah",
           0, 574, LEBAR, "tengah")

  -- kursor tangan di atas yang bisa diklik
  local bisa = di_dalam(mx, my, TOMBOL_MALAM) or di_dalam(mx, my, kotak_anak()) or my > 430
  atur_kursor(bisa and "tangan" or "panah")
end

-- ---------------------------------------------------------------------
-- Masukan
-- ---------------------------------------------------------------------
saat_sentuh(function(sx, sy, jenis)
  if jenis ~= "tekan" then return end
  if di_dalam(sx, sy, TOMBOL_MALAM) then
    ganti_malam()
  elseif di_dalam(sx, sy, kotak_anak()) then
    bicara(KATA[math.random(#KATA)])
  elseif sy > 430 then
    tujuan = batasi(sx + kamera, 40, DUNIA - 40)   -- layar -> koordinat taman
  end
end)

saat_tombol(function(t)
  if t == "KIRI" then tujuan = batasi(x - 160, 40, DUNIA - 40)
  elseif t == "KANAN" then tujuan = batasi(x + 160, 40, DUNIA - 40)
  elseif t == "SPASI" then bicara(KATA[math.random(#KATA)])
  elseif t == "L" then ganti_malam() end
end)

saat_gambar(gambar)
