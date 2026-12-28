# Hubungan Dinamis Indeks VIX dan Kurs JISDOR: Pendekatan VARI

Apakah gejolak pasar global hari ini ikut menggerakkan Rupiah besok? Proyek ini memodelkan hubungan harian antara Indeks VIX dan Kurs JISDOR (Rp/USD) dengan Vector Autoregression Integrated (VARI). Data mencakup 470 hari, dari 1 Oktober 2024 sampai 22 September 2026. Hasilnya disajikan dalam dashboard interaktif **VIX & JISDOR**.

- **Dashboard interaktif:** https://rahiyangraja.github.io/vix-jisdor-vari/Dashboard_Pemodelan_VIX_Kurs_JISDOR_VARI.html
- **Analisis:** [Analysis_Pemodelan_VIX_Kurs_JISDOR_VARI.R](Analysis_Pemodelan_VIX_Kurs_JISDOR_VARI.R)
  
## Temuan utama

- **VIX membantu memprediksi kurs, tetapi tidak sebaliknya.** Hasil uji kausalitas Granger pada lag 1:

  | Arah | F | p-value | Keputusan (5%) |
  |---|---:|---:|---|
  | VIX → Kurs | 29,921 | 7,36 × 10⁻⁸ | Signifikan |
  | Kurs → VIX | 1,961 | 0,162 | Tidak signifikan |

- **Rupiah cenderung melemah sehari setelah VIX naik.** Kenaikan VIX sebesar 10 poin persen log menambah perubahan kurs sekitar **0,085%**, atau sekitar Rp15 per USD pada kurs Rp17.883.
- **Pengaruhnya kecil.** Persamaan kurs hanya menjelaskan **6,95%** variasi perubahan harian kurs. Guncangan VIX menyumbang 3,79% ragam galat ramalan kurs pada hari ke-1 dan **10,07%** mulai hari ke-3.
- **Efeknya cepat hilang.** Respons kurs terhadap guncangan VIX sudah mendekati nol mulai hari ke-2.
- **Kurs diproyeksikan naik tipis.** Ramalan lima hari kerja setelah 22 September 2026:

  | Hari ke- | VIX | Kurs JISDOR (Rp/USD) |
  |---:|---:|---:|
  | 1 | 14,23 | 17.887 |
  | 2 | 14,22 | 17.893 |
  | 3 | 14,21 | 17.899 |
  | 4 | 14,20 | 17.905 |
  | 5 | 14,19 | 17.911 |

Kausalitas Granger menunjukkan kemampuan memprediksi, bukan bukti sebab-akibat.

## Cara membaca dashboard

Arahkan kursor ke grafik untuk melihat nilainya, dan pakai tombol **Ganti tema** di kanan atas untuk mengganti tema terang atau gelap. Pada semua grafik, merah berarti VIX dan biru berarti kurs. Kurs yang naik berarti Rupiah melemah.

| Bagian | Isi |
|---|---|
| **Data** | Grafik VIX dan kurs dengan pilihan rentang waktu, dalam nilai asli atau perubahan harian, beserta tabel datanya. |
| **Hubungan** | Sebaran perubahan VIX dan kurs, serta simulasi perubahan kurs dari perubahan VIX. |
| **IRF dan FEVD** | Respons tiap variabel terhadap guncangan dan asal ragam galat ramalan, sampai 10 hari. |
| **Ramalan** | Ramalan lima hari kerja beserta selang 95%. |
| **Hasil uji** | Tabel ADF, Johansen, lag optimum, koefisien, stabilitas, dan asumsi residual. |
| **Catatan** | Hal yang perlu diperhatikan saat membaca hasil. |

## Data

Data harian, 1 Oktober 2024 sampai 22 September 2026. Hanya hari yang memiliki data VIX dan JISDOR sekaligus yang dipakai, dan tidak ada nilai yang diisi sendiri.

**Data asli**

| Kode | Keterangan | Satuan | Sumber |
|---|---|---|---|
| `VIX` | Indeks volatilitas Cboe, nilai penutupan | Poin | [Cboe](https://www.cboe.com/tradable_products/vix/vix_historical_data/), melalui [datasets/finance-vix](https://github.com/datasets/finance-vix) |
| `KURS` | Jakarta Interbank Spot Dollar Rate (JISDOR) | Rp/USD | [Bank Indonesia](https://www.bi.go.id/id/statistik/informasi-kurs/jisdor/Default.aspx) |

**Variabel model**

| Kode | Keterangan | Perhitungan |
|---|---|---|
| `dVIX` | Perubahan harian VIX, persen | Δ ln(VIX) × 100 |
| `dKURS` | Perubahan harian kurs, persen | Δ ln(KURS) × 100 |

Nilai `dKURS` positif berarti Rupiah melemah terhadap dolar AS.

## Metode

1. **Stasioneritas.** Uji ADF dengan drift, lag dipilih AIC sampai maksimum 10. ln VIX stasioner di level (τ = −4,570), sedangkan ln Kurs baru stasioner setelah differencing (τ = −16,418).
2. **Kointegrasi.** Uji trace Johansen menolak r = 0 pada taraf 5% (22,82 > 17,95). Penolakan ini bisa dipengaruhi ln VIX yang sudah stasioner, sehingga model tetap memakai data differencing.
3. **Lag optimum.** AIC, HQ, SC, dan FPE sama-sama memilih lag 1 dari 10 lag yang diuji.
4. **Estimasi dan stabilitas.** VARI(1) stabil, dengan modulus akar 0,086 dan 0,037.
5. **Analisis dinamis.** Kausalitas Granger dengan uji F, lalu IRF dan FEVD sampai 10 hari dengan urutan Cholesky VIX lalu kurs. Pita IRF memakai 1.000 replikasi bootstrap dengan seed 123.
6. **Peramalan.** Ramalan perubahan harian diakumulasikan, lalu dikembalikan ke satuan asli.

**Model yang diestimasi**

```text
dKURS(t) =  0,0323 + 0,0085 dVIX(t-1) + 0,0664 dKURS(t-1)
dVIX(t)  = -0,0086 - 0,1898 dVIX(t-1) - 1,8583 dKURS(t-1)
```

**Uji asumsi residual**

| Uji | Statistik | df | p-value | Kesimpulan |
|---|---:|---:|---:|---|
| Portmanteau (autokorelasi) | 50,586 | 44 | 0,2296 | Terpenuhi, tidak ada autokorelasi |
| Jarque-Bera (normalitas) | 24.818 | 4 | < 2,2 × 10⁻¹⁶ | Tidak terpenuhi |
| ARCH-LM (ragam konstan) | 64,027 | 45 | 0,0325 | Tidak terpenuhi, ada efek ARCH |

## Kesimpulan

Dalam periode ini, hubungan jangka pendek berjalan satu arah: perubahan VIX membantu memprediksi perubahan kurs pada hari data berikutnya, tetapi perubahan kurs tidak membantu memprediksi VIX. Arahnya sesuai dugaan, yaitu Rupiah cenderung melemah ketika ketidakpastian global meningkat.

Pengaruh itu signifikan, tetapi kecil dan cepat hilang. VIX berguna sebagai sinyal awal tekanan terhadap Rupiah, tetapi tidak cukup untuk meramalkan kurs harian bila dipakai sendirian. Arah naik pada ramalan juga belum meyakinkan, karena selang 95% hari kelima membentang dari Rp17.640 sampai Rp18.186.

## Menjalankan di komputer sendiri

### Dashboard

Unduh [dashboard](Dashboard_Pemodelan_VIX_Kurs_JISDOR_VARI.html), lalu buka di browser. Semua data dan kodenya sudah ada di satu berkas, jadi tidak perlu memasang apa pun atau tersambung ke internet.

### Analisis

1. Pasang [R](https://www.r-project.org/), dan RStudio bila perlu.
2. Buka [kode R](Analysis_Pemodelan_VIX_Kurs_JISDOR_VARI.R), lalu jalankan seluruh isinya.
3. Saat jendela pemilihan berkas muncul, pilih `Data_Pemodelan_VIX_Kurs_JISDOR_VARI.xlsx`.
4. Hasil uji tampil di konsol, dan grafik tampil di panel Plots.

Pustaka yang dipakai: `readxl`, `urca`, dan `vars`. Ketiganya dipasang otomatis oleh baris pertama kode.

Dashboard tidak ikut berubah bila data atau kode R diubah.

## Struktur berkas

| Berkas | Isi |
|---|---|
| [`Dashboard_Pemodelan_VIX_Kurs_JISDOR_VARI.html`](Dashboard_Pemodelan_VIX_Kurs_JISDOR_VARI.html) | Dashboard interaktif dalam satu berkas |
| [`Analysis_Pemodelan_VIX_Kurs_JISDOR_VARI.R`](Analysis_Pemodelan_VIX_Kurs_JISDOR_VARI.R) | Analisis lengkap, dari uji stasioneritas sampai peramalan |
| [`Data_Pemodelan_VIX_Kurs_JISDOR_VARI.xlsx`](Data_Pemodelan_VIX_Kurs_JISDOR_VARI.xlsx) | Data harian dan keterangan sumber |
| `README.md` | Penjelasan proyek |

## Keterbatasan

- **Hanya dua variabel.** Faktor lain, seperti suku bunga dan harga komoditas, tidak dimasukkan ke model.
- **Jam penutupan berbeda.** VIX tanggal t ditutup setelah JISDOR tanggal t terbit, sehingga urutan Cholesky memengaruhi IRF dan FEVD. Bila kurs ditempatkan lebih dulu, porsi VIX dalam FEVD kurs menjadi 5,69%, bukan 10,07%.
- **Asumsi residual tidak semuanya terpenuhi.** Residual tidak normal dan mengandung efek ARCH, sehingga selang ramalan hanya perkiraan. VAR-GARCH bisa menjadi langkah lanjutan.
- **Ada jeda hari libur.** Perubahan antara dua hari data bisa mencakup beberapa hari kalender. Contoh terbesarnya 27 Maret ke 8 April 2025, saat VIX naik 103% (log).
- **Sebagian angka dihitung terpisah.** Pita IRF di dashboard, selang ramalan, dan pemeriksaan urutan Cholesky dihitung dengan Python dari data yang sama. Pita IRF bisa sedikit berbeda dari grafik R.

## Tim

- Rahiyang Raja Niskala Prabasmoro
- Yumna Mauroi Fahrezi

## Referensi metode

- Dickey, D. A., & Fuller, W. A. (1979). Distribution of the estimators for autoregressive time series with a unit root. *Journal of the American Statistical Association, 74*(366), 427–431.
- Engle, R. F. (1982). Autoregressive conditional heteroscedasticity with estimates of the variance of United Kingdom inflation. *Econometrica, 50*(4), 987–1007.
- Granger, C. W. J. (1969). Investigating causal relations by econometric models and cross-spectral methods. *Econometrica, 37*(3), 424–438.
- Hosking, J. R. M. (1980). The multivariate portmanteau statistic. *Journal of the American Statistical Association, 75*(371), 602–608.
- Johansen, S. (1995). *Likelihood-Based Inference in Cointegrated Vector Autoregressive Models*. Oxford University Press.
- Lütkepohl, H. (2005). *New Introduction to Multiple Time Series Analysis*. Springer-Verlag.

## Sumber data pihak lain

- **Indeks VIX:** Cboe Global Markets, melalui [datasets/finance-vix](https://github.com/datasets/finance-vix).
- **Kurs JISDOR:** Bank Indonesia.

Proyek ini bukan saran investasi dan tidak berafiliasi dengan Cboe atau Bank Indonesia.
