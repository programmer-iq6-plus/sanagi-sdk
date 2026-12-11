-- =====================================================================
-- Hitung Buah — contoh game lengkap kit pengembang SanagiOS
-- =====================================================================
-- Anak menghitung buah (lingkaran berwarna) lalu memilih jawaban:
-- klik salah satu dari 3 kotak angka, atau tekan tombol angkanya.
-- Satu permainan = 5 soal. Di akhir, skor masuk papan juara.
--
-- Cara kerja (gaya panggung, seperti LÖVE):
--   Layar tidak disimpan sebagai objek. Ada STATUS (variabel di bawah),
--   dan gambar() melukis SELURUH layar dari status itu sekitar 30 kali
--   per detik. Tombol, sentuhan, dan waktu cukup mengubah status.
--
-- Contoh yang dipakai di sini (lihat API_GAME.md):
--   saat_gambar, atur_warna, kotak_di, lingkaran_di, tulis_di   melukis
--   simpan_kamera, geser, skala, pulihkan_kamera                 efek membesar
--   setiap_frame(dt)                                             waktu animasi
--   saat_sentuh, posisi_mouse, atur_kursor, saat_tombol, nanti   masukan + waktu
--   suara("betul.wav") / suara("belum_betul.wav")                suara bawaan
--   simpan.baca/tulis    "bintang" total (berlanjut besok)
--   simpan.tambah/cari   koleksi "skor" = papan juara 5 besar
--   simpan.progres       "sampai mana" untuk Laporan Belajar orang tua
--
-- Alur:
--   ke_judul() -> ENTER/klik "Main" -> soal_baru() x5
--   soal_baru(): acak jumlah buah dan 3 pilihan
--   jawab(n):    benar -> +1 skor, bintang, suara, 1 detik -> soal berikut
--                salah -> kotak itu memudar dan bergoyang, boleh coba lagi
--   selesai():   simpan skor + progres -> layar hasil + papan juara -> ENTER = lagi
-- =====================================================================

-- ---------------------------------------------------------------------
-- Data tetap
-- ---------------------------------------------------------------------
local JUMLAH_SOAL = 5
local MAKS_BUAH   = 9
local WARNA_BUAH  = {0xE74C3C, 0xF39C12, 0x27AE60, 0x8E44AD}  -- apel, jeruk, melon, anggur
local PUJIAN      = {"Betul!", "Pintar!", "Hebat!", "Keren!"}
local TOMBOL_MAIN = {402, 130, 220, 80}                        -- x, y, lebar, tinggi

-- ---------------------------------------------------------------------
-- Status permainan
-- ---------------------------------------------------------------------
local keadaan = "judul"    -- "judul" | "soal" | "jeda" | "selesai"
local skor, nomor, jawaban = 0, 0, 0
local warna_buah = WARNA_BUAH[1]
local pilihan = {}         -- pilihan[i] = {n = angka, salah = true/false, goyang = ms}
local pujian = ""          -- tulisan pujian setelah benar ("" = tidak ada)
local waktu = 0            -- ms sejak soal / pujian muncul (untuk animasi)
local juara = {}           -- papan juara, dibaca SEKALI saat layarnya dibuka
local total_bintang = 0    -- juga dibaca sekali, saat permainan selesai

-- ---------------------------------------------------------------------
-- Bantuan kecil
-- ---------------------------------------------------------------------

-- Acak urutan isi tabel (Fisher-Yates) supaya posisi jawaban benar acak.
local function kocok(t)
  for i = #t, 2, -1 do
    local j = math.random(i)
    t[i], t[j] = t[j], t[i]
  end
  return t
end

-- Tiga angka berbeda: jawaban benar + dua pengecoh di dekatnya.
local function buat_pilihan(benar)
  local ada, hasil = {[benar] = true}, {benar}
  while #hasil < 3 do
    local n = benar + math.random(-3, 3)
    if n >= 1 and n <= MAKS_BUAH and not ada[n] then
      ada[n] = true
      hasil[#hasil + 1] = n
    end
  end
  return kocok(hasil)
end

-- Titik (x, y) ada di dalam kotak {x, y, lebar, tinggi}?
local function di_dalam(x, y, k)
  return x >= k[1] and x < k[1] + k[3] and y >= k[2] and y < k[2] + k[4]
end

-- Kotak pilihan ke-i: {x, y, lebar, tinggi}.
local function kotak_pilihan(i)
  return {232 + (i - 1) * 200, 410, 160, 90}
end

-- Baca 5 skor tertinggi (sekali, bukan setiap frame: membaca penyimpanan lebih lambat).
local function baca_juara()
  juara = simpan.cari("skor", {urut = "nilai", turun = true, batas = 5})
end

-- ---------------------------------------------------------------------
-- Logika (hanya mengubah status)
-- ---------------------------------------------------------------------
local function ke_judul()
  keadaan = "judul"
  atur_latar(0xFFF4E6)
  baca_juara()
end

local function soal_baru()
  keadaan = "soal"
  nomor = nomor + 1
  jawaban = math.random(1, MAKS_BUAH)
  warna_buah = WARNA_BUAH[math.random(#WARNA_BUAH)]
  pilihan = {}
  for _, n in ipairs(buat_pilihan(jawaban)) do
    pilihan[#pilihan + 1] = {n = n, salah = false, goyang = 0}
  end
  pujian, waktu = "", 0
  atur_latar(0xFFF9F0)
end

local function mulai_main()
  skor, nomor = 0, 0
  soal_baru()
end

-- Satu permainan selesai: simpan skor, tampilkan hasil.
local function selesai()
  keadaan = "selesai"
  simpan.tambah("skor", {nilai = skor})
  simpan.pangkas("skor", 200)               -- riwayat secukupnya, hemat kuota
  baca_juara()
  total_bintang = simpan.baca("bintang", 0)
  -- Laporan Belajar orang tua (API 6): teks singkat + persen (bilah).
  simpan.progres("Skor terakhir " .. skor .. " dari " .. JUMLAH_SOAL, skor * 100 // JUMLAH_SOAL)
  atur_latar(0xFFF4E6)
end

-- Anak memilih angka n.
local function jawab(n)
  if keadaan ~= "soal" then return end
  if n == jawaban then
    keadaan = "jeda"
    skor = skor + 1
    simpan.tulis("bintang", simpan.baca("bintang", 0) + 1)
    suara("betul.wav")
    pujian, waktu = PUJIAN[math.random(#PUJIAN)], 0
    nanti(1000, function()
      if nomor >= JUMLAH_SOAL then selesai() else soal_baru() end
    end)
  else
    suara("belum_betul.wav")
    for _, p in ipairs(pilihan) do
      if p.n == n then p.salah, p.goyang = true, 300 end   -- memudar + bergoyang
    end
  end
end

-- ---------------------------------------------------------------------
-- Gambar (dipanggil setiap frame lewat saat_gambar)
-- ---------------------------------------------------------------------

-- Tulisan di tengah layar pada baris y.
local function tengah(teks, y, ukuran, warna)
  atur_huruf(ukuran)
  atur_warna(warna)
  tulis_di(teks, 0, y, LEBAR, "tengah")
end

-- Papan juara mulai dari baris y.
local function gambar_juara(y)
  tengah("Papan Juara", y, 30, 0x333333)
  if #juara == 0 then tengah("Belum ada skor", y + 44, 24, 0x888888) end
  for i, s in ipairs(juara) do
    tengah(i .. ".   " .. s.nilai .. " / " .. JUMLAH_SOAL, y + 8 + i * 36, 24, 0x555555)
  end
end

local function gambar_judul(mx, my)
  tengah("Hitung Buah", 40, 56, 0xD35400)
  local x, y, l, t = table.unpack(TOMBOL_MAIN)
  atur_warna(di_dalam(mx, my, TOMBOL_MAIN) and 0x1E8449 or 0x27AE60)   -- lebih gelap saat ditunjuk
  kotak_di("isi", x, y, l, t, 40)
  atur_huruf(40)
  atur_warna(0xFFFFFF)
  tulis_di("Main", x, y + 15, l, "tengah")
  gambar_juara(250)
  tengah("Klik Main atau tekan ENTER", 520, 24, 0x888888)
end

local function gambar_soal(mx, my)
  atur_huruf(24)
  atur_warna(0x888888)
  tulis_di("Soal " .. nomor .. " / " .. JUMLAH_SOAL .. "    Skor " .. skor, 30, 20)
  tengah("Ada berapa buah?", 60, 40, 0x333333)

  -- Keranjang + buah: maksimal 9, tersusun 3 baris x 3 kolom.
  -- Buah "tumbuh" dari kecil ke ukuran penuh dalam 0,3 detik setelah soal muncul.
  atur_warna(0xF5E1C8)
  kotak_di("isi", 312, 130, 400, 250, 24)
  local tumbuh = math.min(1, waktu / 300)
  atur_warna(warna_buah)
  for i = 0, jawaban - 1 do
    local kol, bar = i % 3, i // 3
    lingkaran_di("isi", 402 + kol * 110, 182 + bar * 75, 32 * tumbuh)
  end

  -- Tiga pilihan. Kotak yang salah memudar dan bergoyang sebentar.
  for i, p in ipairs(pilihan) do
    local k = kotak_pilihan(i)
    local dx = p.goyang > 0 and 12 * math.sin(p.goyang / 300 * 4 * math.pi) or 0
    local tunjuk = keadaan == "soal" and not p.salah and di_dalam(mx, my, k)
    if p.salah then atur_warna(0xBBBBBB, 0.5)
    elseif tunjuk then atur_warna(0x2F6FD6)
    else atur_warna(0x4F8EF7) end
    kotak_di("isi", k[1] + dx, k[2], k[3], k[4], 20)
    atur_huruf(52)
    atur_warna(0xFFFFFF, p.salah and 0.5 or 1)
    tulis_di(tostring(p.n), k[1] + dx, k[2] + 15, k[3], "tengah")
  end

  -- Pujian membesar dari 1x ke 1,25x (kamera: geser ke pusat, perbesar).
  if pujian ~= "" then
    local s = 1 + 0.25 * math.min(1, waktu / 200)
    simpan_kamera()
    geser_kamera(512, 545)
    skala_kamera(s)
    atur_huruf(36)
    atur_warna(0x27AE60)
    tulis_di(pujian, -300, -22, 600, "tengah")
    pulihkan_kamera()
  end
end

local function gambar_selesai()
  tengah("Selesai! Skor kamu " .. skor .. " / " .. JUMLAH_SOAL, 50, 40, 0xD35400)
  tengah("Total bintang: " .. total_bintang, 110, 28, 0xF39C12)
  gambar_juara(180)
  tengah("Tekan ENTER untuk main lagi", 520, 24, 0x888888)
end

-- Satu fungsi gambar untuk semua layar, dipilih menurut keadaan.
-- Kursor jadi tangan di atas sesuatu yang bisa diklik.
local function gambar()
  local mx, my = posisi_mouse()
  local bisa_klik = false
  if keadaan == "judul" then
    gambar_judul(mx, my)
    bisa_klik = di_dalam(mx, my, TOMBOL_MAIN)
  elseif keadaan == "selesai" then
    gambar_selesai()
  else
    gambar_soal(mx, my)
    for i, p in ipairs(pilihan) do
      if keadaan == "soal" and not p.salah and di_dalam(mx, my, kotak_pilihan(i)) then bisa_klik = true end
    end
  end
  atur_kursor(bisa_klik and "tangan" or "panah")
end

-- ---------------------------------------------------------------------
-- Masukan: sentuh/klik, keyboard, waktu
-- ---------------------------------------------------------------------
saat_sentuh(function(x, y, jenis)
  if jenis ~= "lepas" then return end
  if keadaan == "judul" and di_dalam(x, y, TOMBOL_MAIN) then
    mulai_main()
  elseif keadaan == "soal" then
    for i, p in ipairs(pilihan) do
      if di_dalam(x, y, kotak_pilihan(i)) then jawab(p.n) end
    end
  end
end)

-- Keyboard: angka = jawab, ENTER = mulai / main lagi.
saat_tombol(function(t)
  local n = tonumber(t)
  if n and keadaan == "soal" then
    jawab(n)
  elseif t == "ENTER" and (keadaan == "judul" or keadaan == "selesai") then
    mulai_main()
  end
end)

-- Waktu berjalan: animasi buah tumbuh, pujian, dan goyang kotak salah.
setiap_frame(function(dt)
  waktu = waktu + dt
  for _, p in ipairs(pilihan) do
    if p.goyang > 0 then p.goyang = math.max(0, p.goyang - dt) end
  end
end)

saat_gambar(gambar)
ke_judul()
