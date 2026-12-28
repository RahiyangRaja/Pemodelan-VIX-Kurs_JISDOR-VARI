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

## Kesimpulan
 
1. **VIX membantu memprediksi kurs, tetapi tidak sebaliknya.** Kenaikan VIX diikuti pelemahan Rupiah pada hari data berikutnya (F = 29,921; p = 7,36 × 10⁻⁸). Perubahan kurs tidak terbukti membantu memprediksi VIX (p = 0,162).
2. **Pengaruhnya signifikan, tetapi kecil.** Kenaikan VIX sebesar 10 poin persen log menambah perubahan kurs sekitar 0,085% sehari kemudian, atau sekitar Rp15 per USD pada kurs Rp17.883. Guncangan VIX menyumbang sekitar 10,07% ragam galat ramalan kurs; sisanya berasal dari guncangan kurs sendiri.
3. **Efeknya cepat hilang.** Respons kurs terhadap guncangan VIX mendekati nol mulai hari ke-2, sejalan dengan model yang stabil.
4. **Ramalan hanya cocok untuk jangka sangat pendek.** Kurs diproyeksikan naik tipis dari Rp17.887 ke Rp17.911 dalam lima hari kerja, tetapi selang 95% pada hari kelima membentang dari Rp17.640 sampai Rp18.186. Arah naik ini belum meyakinkan.
5. **Model masih bisa diperbaiki.** Residual bebas autokorelasi, tetapi tidak normal dan mengandung efek ARCH. VAR-GARCH dapat dipakai untuk menangkap volatilitas yang berubah-ubah.
 
Secara praktis, VIX berguna sebagai sinyal awal tekanan terhadap Rupiah, tetapi tidak cukup untuk meramalkan kurs harian bila dipakai sendirian.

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

- Rahiyang Raja Niskala Prabasmoro
- Yumna Mauroi Fahrezi
