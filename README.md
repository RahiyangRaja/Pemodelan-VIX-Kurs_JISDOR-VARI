# Hubungan Dinamis Indeks VIX dan Kurs JISDOR dengan VARI(1)

Proyek ini memodelkan hubungan harian antara volatilitas pasar global (Indeks VIX) dan nilai tukar Rupiah (Kurs JISDOR) dengan Vector Autoregression Integrated (VARI). Data mencakup 470 hari, dari 1 Oktober 2024 sampai 22 September 2026.

**Temuan utama:** kenaikan VIX membantu memprediksi pelemahan Rupiah pada hari data berikutnya, tetapi tidak sebaliknya. Pengaruhnya signifikan namun kecil: persamaan kurs hanya menjelaskan 6,95% variasi perubahan harian kurs.

Dashboard: https://rahiyangraja.github.io/Pemodelan-VIX-Kurs_JISDOR-VARI/

## Dashboard

Buka `Dashboard_Pemodelan_VIX_Kurs_JISDOR_VARI` di browser. Semua data sudah ada di dalam file, jadi dashboard berjalan tanpa server dan tanpa internet. Isinya:

- grafik VIX dan kurs dengan pilihan rentang waktu
- simulasi perubahan kurs dari perubahan VIX
- IRF, FEVD, dan ramalan lima hari kerja
- tabel seluruh hasil uji

Untuk menayangkannya lewat GitHub Pages, buka **Settings → Pages**, pilih **Deploy from a branch**, lalu pilih branch `main` dan folder `/ (root)`.

## Hasil

| Tahap | Hasil |
|---|---|
| Stasioneritas (ADF) | ln VIX stasioner di level (τ = −4,570); ln Kurs baru stasioner setelah differencing (τ = −16,418) |
| Kointegrasi (Johansen) | r = 0 ditolak pada 5% (trace 22,82 > 17,95), tetapi bisa dipengaruhi ln VIX yang sudah stasioner |
| Lag optimum | 1, menurut AIC, HQ, SC, dan FPE |
| Stabilitas | Stabil, modulus akar 0,086 dan 0,037 |
| Granger VIX → Kurs | Signifikan (F = 29,921; p = 7,36 × 10⁻⁸) |
| Granger Kurs → VIX | Tidak signifikan (F = 1,961; p = 0,162) |
| FEVD kurs | Guncangan VIX menyumbang 3,79% pada hari ke-1 dan 10,07% mulai hari ke-3 |
| Autokorelasi residual | Tidak ada (p = 0,2296) |
| Normalitas residual | Tidak terpenuhi (p < 2,2 × 10⁻¹⁶) |
| Ragam residual konstan | Tidak terpenuhi, ada efek ARCH (p = 0,0325) |

Model yang diestimasi, dengan `dX = Δ ln(X) × 100`:

```text
dKURS(t) =  0,0323 + 0,0085 dVIX(t-1) + 0,0664 dKURS(t-1)
dVIX(t)  = -0,0086 - 0,1898 dVIX(t-1) - 1,8583 dKURS(t-1)
```

Ramalan lima hari kerja setelah 22 September 2026:

| Hari ke- | VIX | Kurs JISDOR (Rp/USD) |
|---:|---:|---:|
| 1 | 14,23 | 17.887 |
| 2 | 14,22 | 17.893 |
| 3 | 14,21 | 17.899 |
| 4 | 14,20 | 17.905 |
| 5 | 14,19 | 17.911 |

## Struktur repository

```text
├── index.html                      dashboard
├── README.md
├── data/Data_ADW2.xlsx             data harian dan keterangan sumber
├── R/Analisis_VIX_Jurs_ADW2.R      kode analisis lengkap
├── laporan/ADW_2A_Kelompok_16.pdf  laporan
└── docs/preview.png                gambar untuk README
```

## Menjalankan analisis

1. Pasang R, dan RStudio bila perlu.
2. Buka `R/Analisis_VIX_Jurs_ADW2.R`, lalu jalankan seluruh kode. Baris pertama memasang paket `readxl`, `urca`, dan `vars`; beri tanda komentar bila ketiganya sudah terpasang.
3. Saat jendela pemilihan file muncul, pilih `data/Data_ADW2.xlsx`.

Hasil uji tampil di konsol dan grafik tampil di panel Plots. Dashboard tidak ikut berubah bila data atau kode R diubah.

## Data

| Variabel | Sumber |
|---|---|
| Indeks VIX, penutupan harian | [Cboe Global Markets](https://www.cboe.com/tradable_products/vix/vix_historical_data/), diambil melalui [datasets/finance-vix](https://github.com/datasets/finance-vix) |
| Kurs JISDOR (Rp/USD) | [Bank Indonesia](https://www.bi.go.id/id/statistik/informasi-kurs/jisdor/Default.aspx) |

Hanya hari yang memiliki kedua data yang dipakai. Tidak ada nilai yang diisi sendiri.

## Keterbatasan

- Kausalitas Granger menunjukkan kemampuan memprediksi, bukan bukti sebab-akibat.
- VIX tanggal t ditutup setelah JISDOR tanggal t terbit, sehingga urutan Cholesky memengaruhi IRF dan FEVD. Bila kurs ditempatkan lebih dulu, porsi VIX dalam FEVD kurs menjadi 5,69%.
- Residual tidak normal dan mengandung efek ARCH, sehingga selang ramalan hanya perkiraan. VAR-GARCH bisa menjadi langkah lanjutan.
- Pita IRF, selang ramalan pada level, dan pemeriksaan urutan Cholesky di dashboard dihitung terpisah dengan Python dari data yang sama. Pita bootstrap bisa sedikit berbeda dari grafik R.

## Penyusun

Kelompok 16, Universitas Padjadjaran

- Rahiyang Raja Niskala Prabasmoro
- Yumna Mauroi Fahrezi

Proyek ini dibuat untuk keperluan akademik dan bukan saran investasi.
