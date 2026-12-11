# Taruh simulator di sini

Binary simulator tidak disimpan di Git — diunduh dari **GitHub Releases**:

**https://github.com/programmer-iq6-plus/sanagi-sdk/releases**

Pilih sesuai sistemmu, lalu **ekstrak isinya ke folder ini** (`simulator/`):

- **Windows** — `sanagi-simulator-windows.zip`
  → menghasilkan `simulator/sanagi-simulator.exe` + `simulator/aset/`
- **Linux** — `sanagi-simulator-linux.tar.gz`
  → menghasilkan `simulator/sanagi-simulator` + `simulator/aset/`
  (beri izin jalan bila perlu: `chmod +x simulator/sanagi-simulator`)

Setelah itu, dari folder utama kit:

```
sanagi jalan contoh/hitung_buah
```

Alternatif: tunjuk lokasi simulator lewat env `SANAGI_SIM=/jalur/ke/sanagi-simulator`.
