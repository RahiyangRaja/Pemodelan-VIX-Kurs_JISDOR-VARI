# =====================================================================
# Analisis VAR/VARI: Indeks VIX dan Kurs JISDOR (Rp/USD)
# Data harian 1 Oktober 2024 - 22 September 2026 (470 hari)
#
# Urutan tahapan mengikuti PPT:
#   1. Uji stasioneritas (ADF)        6. Kausalitas Granger
#   2. Uji kointegrasi (Johansen)     7. IRF dan FEVD
#   3. Lag optimum                    8. Uji asumsi residual
#   4. Estimasi VAR                   9. Peramalan
#   5. Stabilitas
# =====================================================================

install.packages(c("readxl", "urca", "vars"))
library(readxl)
library(urca)

# ---------------------------------------------------------------------
# 0. Membaca data
# ---------------------------------------------------------------------
# Akan muncul jendela untuk memilih file Excel
# (Data_VIX_JISDOR_Harian_Okt2024-Sep2026.xlsx, sheet pertama: "Data")
file_data <- file.choose()

raw <- as.data.frame(read_excel(file_data, sheet = 1))
raw <- raw[!is.na(raw[[1]]), ]

# Urutan kolom di file: No | Tanggal | Indeks VIX | Kurs JISDOR
tanggal <- as.Date(raw[[2]])
vix     <- as.numeric(raw[[3]])
kurs    <- as.numeric(raw[[4]])
cat("Jumlah observasi:", length(vix), "| periode:",
    format(min(tanggal), "%d/%m/%Y"), "-", format(max(tanggal), "%d/%m/%Y"), "\n")

# Logaritma natural, supaya selisihnya terbaca sebagai persen perubahan
LVIX  <- log(vix)
LKURS <- log(kurs)

# Differencing pertama (persen perubahan per hari)
dVIX  <- diff(LVIX) * 100
dKURS <- diff(LKURS) * 100

par(mfrow = c(2, 2))
plot(tanggal, vix, type = "l", main = "Indeks VIX - level", xlab = "", ylab = "")
plot(tanggal, kurs, type = "l", main = "Kurs JISDOR - level", xlab = "", ylab = "")
plot(tanggal[-1], dVIX, type = "l", main = "Perubahan VIX (%)", xlab = "", ylab = ""); abline(h = 0, lty = 2)
plot(tanggal[-1], dKURS, type = "l", main = "Perubahan kurs (%)", xlab = "", ylab = ""); abline(h = 0, lty = 2)
par(mfrow = c(1, 1))

# ---------------------------------------------------------------------
# 1. Uji stasioneritas (ADF)
#    H0: ada unit root (tidak stasioner)
#    Tolak H0 jika statistik uji < nilai kritis 5%
# ---------------------------------------------------------------------
uji_adf <- function(x, nama) {
  u <- ur.df(x, type = "drift", lags = 10, selectlags = "AIC")
  cat(sprintf("%-22s tau = %7.3f | nilai kritis 5%% = %5.2f | %s\n",
              nama, u@teststat[1], u@cval[1, 2],
              ifelse(u@teststat[1] < u@cval[1, 2], "STASIONER", "tidak stasioner")))
}
cat("\n== 1. UJI ADF ==\n")
uji_adf(LVIX,  "ln VIX (level)")
uji_adf(LKURS, "ln Kurs (level)")
uji_adf(dVIX,  "ln VIX (diff 1)")
uji_adf(dKURS, "ln Kurs (diff 1)")
# Catatan: kurs tidak stasioner di level, sedangkan VIX cenderung sudah stasioner.
# Supaya kedua variabel diperlakukan sama dan sama-sama stasioner,
# model memakai persen perubahan harian keduanya (differencing pertama).

# ---------------------------------------------------------------------
# 2. Uji kointegrasi Johansen
#    Catatan penting: uji ini mengandaikan kedua variabel tidak stasioner
#    di level. Karena VIX cenderung stasioner di level, statistik trace bisa
#    "menolak r = 0" hanya karena VIX itu sendiri stasioner, bukan karena
#    ada hubungan jangka panjang VIX-kurs. Hasilnya dilaporkan untuk
#    kelengkapan, dan model tetap memakai VAR pada data differencing.
# ---------------------------------------------------------------------
cat("\n== 2. UJI KOINTEGRASI JOHANSEN ==\n")
level <- cbind(LVIX, LKURS)
joh <- ca.jo(level, type = "trace", ecdet = "none", K = 2, spec = "transitory")
print(cbind(statistik = round(joh@teststat, 2), joh@cval))

# ---------------------------------------------------------------------
# Fungsi uji kausalitas Granger dengan regresi biasa (uji F), dipakai di langkah 6
#     H0: lag variabel 'penyebab' tidak membantu menjelaskan variabel 'akibat'
# ---------------------------------------------------------------------
uji_granger <- function(akibat, penyebab, p) {
  n  <- length(akibat)
  y  <- akibat[(p + 1):n]
  Ly <- sapply(1:p, function(i) akibat[(p + 1 - i):(n - i)])
  Lx <- sapply(1:p, function(i) penyebab[(p + 1 - i):(n - i)])
  a  <- anova(lm(y ~ Ly), lm(y ~ Ly + Lx))
  c(F = round(a$F[2], 3), p_value = signif(a$`Pr(>F)`[2], 3))
}

# Menyusun tabel hasil Granger beserta keterangan signifikansinya (alpha = 5%)
tabel_granger <- function(p, alpha = 0.05) {
  h <- rbind(
    "VIX -> Kurs" = uji_granger(dKURS, dVIX, p),
    "Kurs -> VIX" = uji_granger(dVIX, dKURS, p))
  data.frame(
    F          = h[, "F"],
    p_value    = format(h[, "p_value"], scientific = FALSE),
    Keterangan = ifelse(h[, "p_value"] < alpha,
                        "SIGNIFIKAN (tolak H0: ada kausalitas Granger)",
                        "tidak signifikan (gagal tolak H0)"),
    row.names  = rownames(h))
}

# =====================================================================
# Mulai dari sini memakai paket 'vars'
# =====================================================================
library(vars)

d <- cbind(dVIX, dKURS)

# ---------------------------------------------------------------------
# 3. Lag optimum (AIC, HQ, SC/BIC, FPE)
# ---------------------------------------------------------------------
cat("\n== 3. LAG OPTIMUM ==\n")
pilih_lag <- VARselect(d, lag.max = 10, type = "const")
print(pilih_lag$selection)
print(round(pilih_lag$criteria, 4))

# ---------------------------------------------------------------------
# 4. Estimasi VAR(p) pada data differencing
#    p diambil dari lag pilihan AIC di langkah 3.
#    Untuk memakai lag lain, ganti baris di bawah, misalnya: p <- 2
# ---------------------------------------------------------------------
p <- as.integer(pilih_lag$selection["AIC(n)"])
cat("\n== 4. ESTIMASI VAR(", p, ") ==\n")
model <- VAR(d, p = p, type = "const")
print(summary(model))

# ---------------------------------------------------------------------
# 5. Stabilitas: semua modulus akar harus < 1
# ---------------------------------------------------------------------
cat("\n== 5. STABILITAS ==\n")
print(round(roots(model), 3))

# ---------------------------------------------------------------------
# 6. Kausalitas Granger (uji F pada lag yang sama dengan model)
# ---------------------------------------------------------------------
cat("\n== 6. KAUSALITAS GRANGER (lag", p, ") ==\n")
cat("H0: variabel penyebab TIDAK meng-Granger-cause variabel akibat. Taraf nyata 5%.\n\n")
print(tabel_granger(p))

# ---------------------------------------------------------------------
# 7. IRF dan FEVD (10 hari ke depan)
#    Urutan Cholesky: VIX dulu, lalu kurs (VIX dianggap lebih eksogen)
# ---------------------------------------------------------------------
set.seed(123)
irf_model <- irf(model, n.ahead = 10, ortho = TRUE, boot = TRUE, ci = 0.95, runs = 1000)
plot(irf_model)

cat("\n== 7. FEVD ==\n")
fevd_model <- fevd(model, n.ahead = 10)
print(lapply(fevd_model, round, 4))
plot(fevd_model)

# ---------------------------------------------------------------------
# 8. Uji asumsi residual
# ---------------------------------------------------------------------
cat("\n== 8. ASUMSI RESIDUAL ==\n")
# a. Non-autokorelasi (Portmanteau). H0: tidak ada autokorelasi
print(serial.test(model, lags.pt = 12, type = "PT.adjusted"))
# b. Normalitas (Jarque-Bera). H0: residual normal
print(normality.test(model, multivariate.only = TRUE)$jb.mul$JB)
# c. Homoskedastisitas (ARCH-LM). H0: tidak ada efek ARCH
print(arch.test(model, lags.multi = 5, multivariate.only = TRUE))

# ---------------------------------------------------------------------
# 9. Peramalan 5 hari kerja ke depan, dikembalikan ke satuan asli
# ---------------------------------------------------------------------
cat("\n== 9. PERAMALAN ==\n")
h <- 5
ramal <- predict(model, n.ahead = h, ci = 0.95)
plot(ramal)

hasil <- data.frame(
  Hari_ke     = 1:h,
  Indeks_VIX  = round(exp(log(tail(vix, 1))  + cumsum(ramal$fcst$dVIX[, "fcst"])  / 100), 2),
  Kurs_JISDOR = round(exp(log(tail(kurs, 1)) + cumsum(ramal$fcst$dKURS[, "fcst"]) / 100), 0)
)
print(hasil)

