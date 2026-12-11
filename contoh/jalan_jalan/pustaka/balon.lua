-- =====================================================================
-- pustaka/balon.lua — balon kata buatan game sendiri
-- =====================================================================
-- Platform SanagiOS tidak punya balon kata bawaan: game yang membuatnya.
-- File ini contoh "pustaka" kecil yang dimuat dengan:
--     local balon = pakai("pustaka/balon")
-- pakai() menjalankan file ini SEKALI dan mengembalikan nilai `return`
-- di bawah (di sini: satu fungsi). Pakai kedua kalinya = nilai yang sama.
--
-- Cara kerja balon(teks, x, y):
--   1. ukur tulisan (ukur_tulisan) supaya kotak pas dengan teksnya
--   2. gambar bayangan, kotak putih bersudut bulat, bingkai, lalu ekor
--      segitiga (dibuat dari garis-garis pendek) yang menunjuk ke (x, y)
--   3. tulis teksnya di dalam kotak
-- (x, y) = ujung ekor, misalnya di atas kepala karakter.
-- =====================================================================

local LEBAR_MAKS = 360     -- teks lebih panjang dipecah jadi beberapa baris
local TEPI = 14            -- jarak teks ke tepi kotak
local EKOR = 18            -- tinggi ekor segitiga

local function balon(teks, x, y)
  atur_huruf(22)
  local l, t = ukur_tulisan(teks, LEBAR_MAKS)
  local kl, kt = l + TEPI * 2, t + TEPI * 2
  local kx, ky = x - kl // 2, y - EKOR - kt

  -- bayangan lembut, lalu kotak putih + bingkai
  atur_warna(0x000000, 0.15)
  kotak_di("isi", kx + 4, ky + 5, kl, kt, 16)
  atur_warna(0xFFFFFF)
  kotak_di("isi", kx, ky, kl, kt, 16)
  atur_tebal_garis(3)
  atur_warna(0x334155)
  kotak_di("garis", kx, ky, kl, kt, 16)

  -- ekor: segitiga diisi dengan garis mendatar yang makin pendek ke bawah
  atur_tebal_garis(2)
  atur_warna(0xFFFFFF)
  for i = 0, EKOR do
    local setengah = 12 * (1 - i / EKOR)
    garis_di(x - setengah, y - EKOR + i - 2, x + setengah, y - EKOR + i - 2)
  end
  atur_warna(0x334155)
  garis_di(x - 12, y - EKOR - 1, x, y)
  garis_di(x + 12, y - EKOR - 1, x, y)

  atur_warna(0x1F2937)
  tulis_di(teks, kx + TEPI, ky + TEPI, l + 1, "tengah")
end

return balon
