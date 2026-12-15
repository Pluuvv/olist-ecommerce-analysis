# UAS Business Intelligence — Mengapa Pelanggan Olist Jarang Kembali?

Analisis retensi pelanggan dan dampak keterlambatan pengiriman pada e-commerce Olist (Brazil, 2016–2018).

**Nama:** Yanuar Arifin Ilham · **NIM:** 2410512124

## Pertanyaan analisis

1. Seberapa rendah tingkat pelanggan yang kembali (repeat rate) di Olist?
2. Apakah order yang terlambat menerima review lebih rendah?
3. Apakah keterlambatan pada order pertama menurunkan peluang pelanggan kembali?

## Alur pengerjaan

```
Database MySQL (olist_db)  ->  Python (pandas)  ->  Tableau Public  ->  Laporan PDF
```

Seluruh angka pada laporan berasal dari query SQL dan output notebook, bukan asumsi.

## Temuan utama

| Metrik | Nilai |
|---|---|
| Order delivered | 96.470 dari 99.441 (97,01%) |
| Pelanggan unik | 93.350 |
| Pelanggan repeat | 2.801 (3,00%) |
| Revenue (SUM price, tanpa ongkir) | R$ 13.220.248,93 |
| Average Order Value | R$ 137,04 |
| Order terlambat | 6.534 (6,77%), median 7 hari |
| Review rata-rata | 4,16 |
| Review order telat vs tepat waktu | 2,27 vs 4,29 |
| Repeat rate order pertama tepat waktu vs telat | 3,04% vs 2,52% (chi-square p = 0,0215, V = 0,0075) |
| OR telat terhadap repeat (adjusted) | 0,852 (95% CI 0,715–1,016; p = 0,0747) |
| Retensi cohort bulan ke-1 / 2 / 3 | 0,47% / 0,34% / 0,25% |

## Struktur folder

```
01_Database/          dump MySQL (database.sql), ERD, dokumentasi database
02_Data_Processing/   notebook cleaning, dataset bersih, statistik processing
03_Data_Analysis/     queries.sql, notebook analisis, dashboard.twbx, figure, screenshot
04_Laporan/           laporan_uas.pdf (7 bab)
```

## Dashboard Tableau

Empat halaman interaktif: **Ringkasan Eksekutif**, **Operasional Pengiriman**,
**Retensi Pelanggan**, dan **Drivers & Impact** (forest plot OR + CI, repeat per
kategori, skenario review).

- Tableau Public: <https://public.tableau.com/app/profile/yanuar.arifin.ilham/viz/OlistEcommerceAnalysis_17973353996430/RingkasanEksekutif>
- Workbook: `03_Data_Analysis/dashboard.twbx` (data ter-ekstrak)
- Screenshot: `03_Data_Analysis/screenshot_dashboard/` (4 halaman)
- Sumber data halaman 4: `03_Data_Analysis/tableau_data/d4_*.csv`

## Catatan metodologi

- Order yang dianalisis hanya berstatus `delivered` (97,01%).
- Keterlambatan dihitung pada level tanggal: `DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)`.
- Repeat rate = pelanggan dengan ≥2 order ÷ total pelanggan unik.
- Penelitian bersifat observasional; semua hubungan dilaporkan sebagai asosiasi, bukan kausalitas.
- Data tidak memuat biaya/margin, sehingga analisis berhenti pada level revenue.

## Keterbatasan

Rentang data 2016–2018 dengan jendela pengamatan repeat yang pendek, hanya order delivered yang dianalisis, serta tidak tersedianya data biaya, margin, dan kompetitor.
