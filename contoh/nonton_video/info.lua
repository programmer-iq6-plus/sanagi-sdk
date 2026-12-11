-- info.lua: data kartu "Nonton Video" di desktop SanagiOS (hanya data).
return {
  nama      = "Nonton Video",
  deskripsi = "Playlist video: putar, jeda, lompat, dan lanjut ke video berikutnya",
  kategori  = "Contoh SDK",
  jenjang   = "7-11",
  topik     = "sains",
  ikon_emoji = "🎬",
  warna     = 0x2D9CDB,
  versi     = "1.0.0",
  api       = 7,          -- butuh buka_video (API 4) + izin (API 5)
  -- Untuk video https:// di playlist. Orang tua yang menyetujui; tanpa
  -- izin, video internet ditolak dan playlist tetap memutar video lokal.
  izin      = { "internet" },
}
