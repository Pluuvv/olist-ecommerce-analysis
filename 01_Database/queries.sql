-- ============================================================
-- queries.sql - 8 query analisis Olist
-- Yanuar Arifin Ilham | 2410512124
-- Jalankan di database olist_db
-- ============================================================
USE olist_db;

-- Q1 (SELECT): melihat contoh data order
SELECT order_id, customer_id, order_status, order_purchase_timestamp
FROM orders
LIMIT 10;

-- Q2 (WHERE): order delivered yang terlambat
SELECT order_id, order_delivered_customer_date, order_estimated_delivery_date,
       DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) AS delay_days
FROM orders
WHERE order_status = 'delivered'
  AND DATE(order_delivered_customer_date) > order_estimated_delivery_date
LIMIT 20;

-- Q3 (ORDER BY): 10 item termahal
SELECT order_id, product_id, price, freight_value
FROM order_items
ORDER BY price DESC
LIMIT 10;

-- Q4 (GROUP BY): jumlah order per status
SELECT order_status, COUNT(*) AS total_order
FROM orders
GROUP BY order_status
ORDER BY total_order DESC;

-- Q5 (JOIN + GROUP BY): revenue per kategori produk
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS kategori,
       COUNT(DISTINCT i.order_id) AS total_order,
       ROUND(SUM(i.price), 2) AS revenue
FROM order_items i
JOIN products p ON p.product_id = i.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
JOIN orders o ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY kategori
ORDER BY revenue DESC
LIMIT 10;

-- Q6 (JOIN + agregasi): review score on-time vs telat
SELECT CASE WHEN DATE(o.order_delivered_customer_date) > o.order_estimated_delivery_date
            THEN 'Telat' ELSE 'Tepat waktu' END AS status_pengiriman,
       COUNT(*) AS jumlah_order,
       ROUND(AVG(r.review_score), 2) AS avg_review
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY status_pengiriman;

-- Q7 (GROUP BY + HAVING): pelanggan yang repeat order
SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS total_order
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_order DESC
LIMIT 20;

-- Q8 (tren bulanan): jumlah order delivered per bulan
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS bulan,
       COUNT(*) AS total_order
FROM orders
WHERE order_status = 'delivered'
GROUP BY bulan
ORDER BY bulan;
