# Olist E-Commerce Retention Analysis

**Mengapa pelanggan Olist jarang kembali?**  
Analisis retensi pelanggan dan dampak keterlambatan pengiriman pada marketplace Olist, Brasil (2016–2018).

![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=flat-square&logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Tableau](https://img.shields.io/badge/Tableau-Public-E97627?style=flat-square&logo=tableau&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?style=flat-square&logo=jupyter&logoColor=white)

**[Buka dashboard interaktif →](https://public.tableau.com/app/profile/yanuar.arifin.ilham/viz/OlistEcommerceAnalysis_17973353996430/RingkasanEksekutif)**

---

## Ringkasan

Olist mencatat **96.470 order delivered** dari 99.441 order (97,01%). Namun hanya **2.801 dari 93.350 pelanggan (3,00%)** yang pernah membeli lebih dari sekali — artinya 97% pelanggan hanya bertransaksi sekali selama periode data.

Proyek ini mengukur seberapa besar masalah tersebut, menguji apakah keterlambatan pengiriman berkaitan dengan kepuasan dan pembelian ulang, lalu menyajikannya dalam dashboard empat halaman. Seluruh angka dihitung dari basis data dan output notebook, bukan estimasi manual.

## Pertanyaan analisis

1. Seberapa rendah tingkat pembelian ulang pelanggan Olist?
2. Apakah order yang terlambat menerima review lebih rendah?
3. Apakah keterlambatan pada order pertama berkaitan dengan peluang pelanggan kembali?

## Temuan utama

| Metrik | Nilai |
|---|---|
| Order delivered | 96.470 dari 99.441 (97,01%) |
| Pelanggan unik | 93.350 |
| Pelanggan repeat | 2.801 (3,00%) |
| Revenue (`SUM(price)`, tanpa ongkir) | R$ 13.220.248,93 |
| Average Order Value | R$ 137,04 |
| Order terlambat | 6.534 (6,77%), median 7 hari |
| Review rata-rata | 4,16 |
| Review order telat vs tepat waktu | 2,27 vs 4,29 |
| Repeat rate order pertama tepat waktu vs telat | 3,04% vs 2,52% |
| OR telat terhadap repeat (adjusted) | 0,852 (95% CI 0,715–1,016; p = 0,0747) |
| Retensi cohort bulan ke-1 / 2 / 3 | 0,47% / 0,34% / 0,25% |

**Insight utama**

- **Retensi adalah masalah struktural.** Repeat rate 3,00% jauh di bawah ekspektasi marketplace; 90.549 pelanggan hanya bertransaksi sekali.
- **Keterlambatan berkaitan kuat dengan kepuasan yang lebih rendah.** Review turun dari 4,29 menjadi 2,27 dan semakin rendah seiring bertambahnya hari keterlambatan (1,70 untuk keterlambatan >7 hari).
- **Keterlambatan bukan penjelas utama retensi.** Secara bivariat, order pertama yang telat berasosiasi dengan repeat rate lebih rendah (2,52% vs 3,04%; p = 0,0215), tetapi setelah disesuaikan dengan kovariat, OR = 0,852 dan tidak signifikan pada α = 5% (p = 0,0747). Arah asosiasi konsisten, namun efeknya kecil dan tidak stabil.
- **Keterlambatan terkonsentrasi secara geografis.** Late rate tertinggi berada di AL (21,41%), MA (17,43%), dan SE (15,22%); SP tetap menjadi pasar terbesar dengan 40.494 order.
- **Nilai terkonsentrasi pada pelanggan yang sudah tidak aktif.** Segmen *Lapsed Bernilai Tinggi* mencakup 23,29% pelanggan tetapi menyumbang 37,26% revenue.

## Dashboard

Dashboard terdiri atas empat halaman dengan definisi metrik yang sama dengan notebook:

1. **Ringkasan Eksekutif** — KPI repeat/late/review, tren order bulanan, revenue per kategori, peta late rate.
2. **Operasional Pengiriman** — review per tingkat keterlambatan dan late rate per state.
3. **Retensi Pelanggan** — repeat rate order pertama tepat waktu vs telat, dilengkapi KPI.
4. **Drivers & Impact** — forest plot odds ratio dengan interval kepercayaan 95%, repeat rate per kategori/kelompok, dan skenario perbaikan review.

Halaman 1–3 dilengkapi filter **Tahun**, **State**, dan **Payment Type** (dropdown di kanan atas) yang berlaku untuk seluruh visual di halaman tersebut. Halaman Drivers & Impact dilengkapi filter **Model** (baseline dan dua model sensitivitas), **Jenis** (kelompok vs kategori), dan **Skenario** review.

<p align="center">
  <img src="03_Data_Analysis/screenshot_dashboard/dash_overview.png" width="49%" alt="Ringkasan Eksekutif">
  <img src="03_Data_Analysis/screenshot_dashboard/dash_shipping.png" width="49%" alt="Operasional Pengiriman">
</p>
<p align="center">
  <img src="03_Data_Analysis/screenshot_dashboard/dash_retention.png" width="49%" alt="Retensi Pelanggan">
  <img src="03_Data_Analysis/screenshot_dashboard/dash_drivers.png" width="49%" alt="Drivers & Impact">
</p>

Workbook siap pakai tersedia di [`03_Data_Analysis/dashboard.twbx`](03_Data_Analysis/dashboard.twbx) (data ter-ekstrak dan filter interaktif sudah termasuk di dalamnya).

## Alur kerja

```text
CSV Olist  →  MySQL (olist_db)  →  Python (pandas, statsmodels)  →  Tableau Public  →  Laporan
```

## Metodologi

**Sumber data.** Sembilan CSV publik Olist; delapan tabel dimuat ke MySQL. Tabel `geolocation` (1.000.163 baris) tidak dimuat karena tidak diperlukan untuk storyline dan memperbesar ukuran berkas secara signifikan.

**Pembersihan.** Deduplikasi review per order (mengambil review terbaru berdasarkan `review_answer_timestamp`), normalisasi zip code menjadi lima digit, standardisasi nama kota, dan validasi 27 kode UF. Hasilnya berupa `cleaned_dataset.csv` dengan 96.470 baris × 31 kolom (satu baris = satu order).

**Definisi metrik.**

- Populasi: order berstatus `delivered` yang memiliki tanggal diterima pelanggan.
- Revenue: `SUM(price)` dari item, tanpa ongkir, dalam BRL (R$).
- Keterlambatan: `DATE(delivered_customer_date) > DATE(estimated_delivery_date)`, dihitung pada level tanggal.
- Pelanggan: `customer_unique_id`; repeat = pelanggan dengan minimal dua order.
- Repeat rate: pelanggan repeat ÷ total pelanggan unik.

**Analisis statistik.** Interval kepercayaan Wilson untuk proporsi, uji chi-square dan Cramér's V untuk asosiasi, regresi logistik dengan kovariat (jumlah item, rasio ongkir, kategori, metode pembayaran, status pelanggan baru, bulan order), pemeriksaan VIF, pseudo-R², serta analisis sensitivitas terhadap spesifikasi model.

**Validasi.** Notebook dijalankan tanpa error; hasil agregat SQL dan Python dibandingkan pada `sql_vs_python_check.csv` dengan selisih maksimum 0,000; 49 kunci statistik pada `stats_processing.json` identik setelah proses rebuild.

## Struktur repositori

```text
.
├── 01_Database/
│   ├── database.sql                  # struktur + data (8 tabel)
│   ├── queries.sql                   # 12 query analitik
│   ├── dokumentasi_database.pdf      # ERD dan kamus data
│   └── erd_olist.png
├── 02_Data_Processing/
│   ├── data_processing.ipynb         # cleaning dan feature engineering
│   ├── cleaned_dataset.csv           # 96.470 order × 31 kolom
│   ├── cleaned_order_items.csv
│   └── stats_processing.json
├── 03_Data_Analysis/
│   ├── data_analysis.ipynb           # EDA, statistik, cohort, RFM
│   ├── dashboard.twbx                # workbook Tableau (4 halaman)
│   ├── tableau_data/                 # CSV sumber Dashboard 4
│   ├── figures/                      # 11 visual analisis
│   ├── screenshot_dashboard/         # 4 screenshot dashboard
│   └── *.csv                         # output agregat dan model
├── 04_Laporan/
│   └── laporan analisis (PDF)
├── requirements.txt
└── README.md
```

## Menjalankan ulang

1. **Clone repositori**
   ```bash
   git clone https://github.com/Pluuvv/olist-ecommerce-analysis.git
   cd olist-ecommerce-analysis
   ```

2. **Siapkan basis data**
   ```bash
   mysql -u root -p < 01_Database/database.sql
   ```

3. **Siapkan environment Python**
   ```bash
   python -m venv .venv
   .venv\Scripts\activate        # Windows
   pip install -r requirements.txt
   ```

4. **Buat file `.env`** di root proyek:
   ```text
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASS=
   DB_NAME=olist_db
   ```

5. **Jalankan notebook** secara berurutan:
   - `02_Data_Processing/data_processing.ipynb`
   - `03_Data_Analysis/data_analysis.ipynb`

6. **Buka dashboard**
   - Interaktif: [Tableau Public](https://public.tableau.com/app/profile/yanuar.arifin.ilham/viz/OlistEcommerceAnalysis_17973353996430/RingkasanEksekutif)
   - Offline: buka `03_Data_Analysis/dashboard.twbx` di Tableau Public Desktop.

## Keterbatasan

- Data historis 2016–2018 dan bersifat observasional; tidak ada kelompok kontrol, sehingga hubungan ditafsirkan sebagai asosiasi, bukan kausalitas.
- Hanya order `delivered` yang dianalisis (97,01%); order batal atau gagal tidak tercakup.
- Jendela pengamatan repeat relatif pendek, sehingga pelanggan yang kembali setelah periode data tidak terhitung.
- Dataset tidak memuat biaya, margin, stok, atau data kampanye, sehingga analisis berhenti pada level revenue.

## Data dan lisensi

Dataset: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), lisensi CC BY-NC-SA 4.0. Kode analisis dalam repositori ini bebas digunakan untuk keperluan pembelajaran dan portofolio.

---

**Yanuar Arifin Ilham**  
GitHub: [@Pluuvv](https://github.com/Pluuvv)
