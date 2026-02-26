-- Objective Question 1
use chinook;
SELECT 'album' AS table_name, 'title' AS column_name, COUNT(*) AS null_count 
FROM album WHERE title IS NULL
UNION ALL
SELECT 'artist', 'name', COUNT(*) FROM artist WHERE name IS NULL
UNION ALL
SELECT 'customer', 'company', COUNT(*) FROM customer WHERE company IS NULL
UNION ALL
SELECT 'customer', 'address', COUNT(*) FROM customer WHERE address IS NULL
UNION ALL
SELECT 'customer', 'city', COUNT(*) FROM customer WHERE city IS NULL
UNION ALL
SELECT 'customer', 'state', COUNT(*) FROM customer WHERE state IS NULL
UNION ALL
SELECT 'customer', 'country', COUNT(*) FROM customer WHERE country IS NULL
UNION ALL
SELECT 'customer', 'postal_code', COUNT(*) FROM customer WHERE postal_code IS NULL
UNION ALL
SELECT 'customer', 'phone', COUNT(*) FROM customer WHERE phone IS NULL
UNION ALL
SELECT 'customer', 'fax', COUNT(*) FROM customer WHERE fax IS NULL
UNION ALL
SELECT 'employee', 'title', COUNT(*) FROM employee WHERE title IS NULL
UNION ALL
SELECT 'employee', 'reports_to', COUNT(*) FROM employee WHERE reports_to IS NULL
UNION ALL
SELECT 'employee', 'birthdate', COUNT(*) FROM employee WHERE birthdate IS NULL
UNION ALL
SELECT 'employee', 'hire_date', COUNT(*) FROM employee WHERE hire_date IS NULL
UNION ALL
SELECT 'employee', 'address', COUNT(*) FROM employee WHERE address IS NULL
UNION ALL
SELECT 'genre', 'name', COUNT(*) FROM genre WHERE name IS NULL
UNION ALL
SELECT 'invoice', 'billing_address', COUNT(*) FROM invoice WHERE billing_address IS NULL
UNION ALL
SELECT 'invoice', 'billing_city', COUNT(*) FROM invoice WHERE billing_city IS NULL
UNION ALL
SELECT 'invoice', 'billing_state', COUNT(*) FROM invoice WHERE billing_state IS NULL
UNION ALL
SELECT 'invoice', 'billing_country', COUNT(*) FROM invoice WHERE billing_country IS NULL
UNION ALL
SELECT 'invoice', 'billing_postal_code', COUNT(*) FROM invoice WHERE billing_postal_code IS NULL
UNION ALL
SELECT 'track', 'album_id', COUNT(*) FROM track WHERE album_id IS NULL
UNION ALL
SELECT 'track', 'genre_id', COUNT(*) FROM track WHERE genre_id IS NULL
UNION ALL
SELECT 'track', 'composer', COUNT(*) FROM track WHERE composer IS NULL
UNION ALL
SELECT 'media_type', 'name', COUNT(*) FROM media_type WHERE name IS NULL
UNION ALL
SELECT 'playlist', 'name', COUNT(*) FROM playlist WHERE name IS NULL;

SET SQL_SAFE_UPDATES = 0;


UPDATE customer SET company='Unknown' WHERE company is NULL;
UPDATE customer SET state='Unknown' WHERE state IS NULL;
UPDATE customer SET postal_code='Unknown' WHERE postal_code IS NULL;
UPDATE customer SET phone='Unknown' WHERE phone IS NULL;
UPDATE customer SET fax='Unknown' WHERE fax IS NULL;
UPDATE track SET composer='Unknown' WHERE composer is NULL;

SET SQL_SAFE_UPDATES = 1;

SELECT title, artist_id, COUNT(*)
FROM album
GROUP BY title, artist_id
HAVING COUNT(*)>1;


SELECT phone, email, COUNT(*)
FROM employee
GROUP BY phone, email
HAVING COUNT(*)>1;

SELECT name, COUNT(*)
FROM genre
GROUP BY name
HAVING COUNT(*)>1;


SELECT invoice_id, track_id, unit_price, quantity, COUNT(*) 
FROM invoice_line
GROUP BY invoice_id, track_id, unit_price, quantity
HAVING COUNT(*) > 1;

SELECT name, COUNT(*)
FROM media_type
GROUP BY name
HAVING COUNT(*) > 1;

SELECT name, COUNT(*)
FROM playlist
GROUP BY name
HAVING COUNT(*) > 1;

SELECT name, album_id, media_type_id, genre_id, composer, milliseconds, bytes,
       unit_price, COUNT(*)
FROM track
GROUP BY name, album_id, media_type_id, genre_id, composer, milliseconds, bytes,
       unit_price
HAVING COUNT(*) > 1;

WITH duplicates AS (
    SELECT invoice_line_id,
           ROW_NUMBER() OVER (PARTITION BY invoice_id, track_id, unit_price, quantity ORDER BY invoice_line_id) AS row_num
    FROM invoice_line
)
DELETE FROM invoice_line WHERE invoice_line_id IN (
    SELECT invoice_line_id FROM duplicates WHERE row_num > 1
);


WITH duplicates as(
    SELECT
        playlist_id,
        ROW_NUMBER() OVER (PARTITION BY name ORDER BY playlist_id) as row_num
    FROM playlist
)
DELETE FROM playlist WHERE playlist_id IN(
    SELECT playlist_id
    FROM duplicates
    WHERE row_num>1
);

-- Objective Question 2

SELECT
    t.name,
    COUNT(*) as track_count
FROM invoice_line il
JOIN invoice i on il.invoice_id=i.invoice_id
JOIN customer c on c.customer_id=i.customer_id
JOIN track t on t.track_id=il.track_id
WHERE c.country='USA'
GROUP BY t.name
ORDER BY track_count DESC;

SELECT 
    ar.name AS artist_name,
    COUNT(*) AS total_sales
FROM invoice_line il
JOIN invoice i ON il.invoice_id = i.invoice_id
JOIN customer c ON c.customer_id = i.customer_id
JOIN track t ON t.track_id = il.track_id
JOIN album al ON al.album_id = t.album_id
JOIN artist ar ON ar.artist_id = al.artist_id
WHERE c.country = 'USA'
GROUP BY ar.name
ORDER BY total_sales DESC;

SELECT 
    g.name AS genre,
    COUNT(*) AS total_sales
FROM invoice_line il
JOIN invoice i ON il.invoice_id = i.invoice_id
JOIN customer c ON c.customer_id = i.customer_id
JOIN track t ON t.track_id = il.track_id
JOIN genre g ON g.genre_id = t.genre_id
WHERE c.country = 'USA'
GROUP BY g.name
ORDER BY total_sales DESC;

-- Objective Question 3


SELECT 
    country,
    COUNT(*) AS total_customers
FROM customer
GROUP BY country
ORDER BY total_customers DESC;

SELECT 
    city,
    country,
    COUNT(*) AS total_customers
FROM customer
GROUP BY city, country
ORDER BY total_customers DESC;


-- Objective Question 4


SELECT 
    country,
    COUNT(*) AS total_customers
FROM customer
GROUP BY country
ORDER BY total_customers DESC;

SELECT 
    city,
    country,
    COUNT(*) AS total_customers
FROM customer
GROUP BY city, country
ORDER BY total_customers DESC;


-- Objective Question 5


WITH ranked_customers AS (
    SELECT
        c.customer_id,
        c.country,
        SUM(i.total) AS total_revenue,
        RANK() OVER (PARTITION BY c.country ORDER BY SUM(i.total) DESC) AS rnk
    FROM invoice i
    JOIN customer c ON i.customer_id = c.customer_id
    GROUP BY c.customer_id, c.country
)
SELECT customer_id, country, total_revenue, rnk
FROM ranked_customers
WHERE rnk <= 5
ORDER BY country, total_revenue DESC;


-- Objective Question 6


WITH track_sales AS (
    SELECT
        i.customer_id,
        il.track_id,
        t.name AS track_name,
        SUM(il.quantity) AS total_quantity
    FROM invoice_line il
    JOIN invoice i ON il.invoice_id = i.invoice_id
    JOIN track t ON il.track_id = t.track_id
    GROUP BY i.customer_id, il.track_id, t.name
),
ranking AS (
    SELECT
        customer_id,
        track_id,
        track_name,
        total_quantity,
        RANK() OVER(PARTITION BY customer_id ORDER BY total_quantity DESC) AS rnk
    FROM track_sales
)
SELECT
    customer_id,
    track_id,
    track_name,
    total_quantity
FROM ranking
WHERE rnk = 1
ORDER BY customer_id;


-- Objective Question 7


WITH purchase_gaps AS (
    SELECT 
        customer_id, 
        invoice_date,
        LEAD(invoice_date) OVER(PARTITION BY customer_id ORDER BY invoice_date) AS next_purchase_date,
        DATEDIFF(LEAD(invoice_date) OVER(PARTITION BY customer_id ORDER BY invoice_date), invoice_date) AS days_between_purchases
    FROM invoice
)
SELECT 
    customer_id, 
    COUNT(*) AS total_purchases,
    ROUND(AVG(days_between_purchases), 2) AS avg_days_between_purchases
FROM purchase_gaps
GROUP BY customer_id
ORDER BY total_purchases DESC;


SELECT 
    customer_id,
    COUNT(invoice_id) as total_purchases,
    ROUND(AVG(total), 2) AS avg_order_value
FROM invoice
GROUP BY customer_id
ORDER BY avg_order_value DESC;


-- Objective Question 8


WITH last_purchase AS (
    SELECT 
        customer_id, 
        MAX(invoice_date) AS last_order_date
    FROM invoice
    GROUP BY customer_id
),
churned_customers AS (
    SELECT 
        COUNT(customer_id) AS churned_count
    FROM last_purchase
    WHERE last_order_date < DATE_SUB('2020-12-30', INTERVAL 6 MONTH)
),
total_customers AS (
    SELECT COUNT(DISTINCT customer_id) AS total_count FROM customer
)
SELECT 
    (c.churned_count / t.total_count) * 100 AS churn_rate
FROM churned_customers c, total_customers t;


-- Objective Question 9


WITH genre_sales AS (
    SELECT 
        g.name AS genre_name,
        SUM(il.unit_price * il.quantity) AS genre_revenue
    FROM invoice i
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN genre g ON t.genre_id = g.genre_id
    WHERE i.billing_country = 'USA'
    GROUP BY g.name
),
total_sales AS (
    SELECT SUM(genre_revenue) AS total_revenue FROM genre_sales
)
SELECT 
    gs.genre_name, 
    gs.genre_revenue,
    ROUND((gs.genre_revenue / ts.total_revenue) * 100, 2) AS sales_percentage
FROM genre_sales gs, total_sales ts
ORDER BY gs.genre_revenue DESC;

WITH artist_sales AS (
    SELECT 
        a.name AS artist_name,
        SUM(il.unit_price * il.quantity) AS artist_revenue
    FROM invoice i
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN album al ON t.album_id = al.album_id
    JOIN artist a ON al.artist_id = a.artist_id
    WHERE i.billing_country = 'USA'
    GROUP BY a.name
)
SELECT artist_name, artist_revenue
FROM artist_sales
ORDER BY artist_revenue DESC
LIMIT 5;


-- Objective Question 10


SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT g.genre_id) AS genre_count
FROM 
    invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN genre g ON t.genre_id = g.genre_id
JOIN customer c ON i.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(DISTINCT g.genre_id) >= 3
ORDER BY c.customer_id;
    

-- Objective Question 11


WITH genre_sales as(
    SELECT
        g.name,
        SUM(il.unit_price*il.quantity) as total_sales
    FROM
        invoice_line il
	JOIN track t ON il.track_id=t.track_id
    JOIN invoice i on i.invoice_id=il.invoice_id
    JOIN genre g on g.genre_id=t.genre_id
	WHERE billing_country='USA'
    GROUP BY g.name
)
SELECT
    name,
    total_sales,
    RANK() OVER(ORDER BY total_sales DESC) as genre_rank
FROM genre_sales;


-- Objective Question 12 


WITH inactive_customers as(
    SELECT
        i.customer_id,
        first_name,
        last_name,
        MAX(invoice_date) as latest_order_date
    FROM 
        invoice i
	JOIN customer c on i.customer_id=c.customer_id
    GROUP BY i.customer_id, first_name, last_name
    HAVING latest_order_date < DATE_SUB('2020-12-30',INTERVAL 3 MONTH)
)
    SELECT
        customer_id,
        first_name,
        last_name
	FROM inactive_customers
    ORDER BY customer_id


-- Subjective Question 1


SELECT
    g.name,
    SUM(il.unit_price*il.quantity) as total_sales
FROM invoice_line il
JOIN track t on t.track_id=il.track_id
JOIN genre g on g.genre_id=t.genre_id
JOIN invoice i on i.invoice_id=il.invoice_id
WHERE billing_country='USA'
GROUP BY g.name
ORDER BY total_sales DESC;


SELECT
    a.title,
    SUM(il.unit_price*quantity) as total_sales,
    COUNT(DISTINCT customer_id) as reach
FROM album a
JOIN track t on a.album_id=t.album_id
JOIN invoice_line il on il.track_id=t.track_id
JOIN invoice i on i.invoice_id=il.invoice_id
JOIN genre g on g.genre_id=t.genre_id
WHERE billing_country= 'USA' and g.name='Rock'
GROUP BY a.title
ORDER BY total_sales DESC, reach ASC;


-- Subjective Question 2


SELECT
    g.name,
    SUM(il.unit_price*il.quantity) as total_sales
FROM
    invoice_line il
JOIN track t on t.track_id=il.track_id
JOIN genre g on g.genre_id=t.genre_id
JOIN invoice i on i.invoice_id=il.invoice_id
WHERE billing_country != 'USA'
GROUP BY g.name
ORDER BY total_sales DESC;


-- Subjective Question 3


SELECT 
    COUNT(DISTINCT i.customer_id) AS total_customers,
    COUNT(i.invoice_id) AS total_purchases,
    SUM(i.total) AS total_revenue,
    ROUND(SUM(i.total) / COUNT(DISTINCT i.customer_id), 2) AS avg_lifetime_spending,
    ROUND(SUM(i.total) / COUNT(i.invoice_id), 2) AS avg_order_value,
    ROUND(SUM(il.quantity) / COUNT(i.invoice_id), 2) AS avg_basket_size,
    ROUND(COUNT(i.invoice_id) / COUNT(DISTINCT i.customer_id), 2) AS avg_purchase_frequency
FROM invoice i
JOIN invoice_line il ON i.invoice_id = il.invoice_id;


-- Subjective Question 4


SELECT 
    g1.name AS genre_1, 
    g2.name AS genre_2, 
    COUNT(*) AS times_bought_together
FROM invoice_line il1
JOIN invoice_line il2 ON il1.invoice_id = il2.invoice_id AND il1.track_id <> il2.track_id
JOIN track t1 ON il1.track_id = t1.track_id
JOIN track t2 ON il2.track_id = t2.track_id
JOIN genre g1 ON t1.genre_id = g1.genre_id
JOIN genre g2 ON t2.genre_id = g2.genre_id
GROUP BY genre_1, genre_2
ORDER BY times_bought_together DESC
LIMIT 10;

SELECT 
    ar1.name AS artist_1, 
    ar2.name AS artist_2, 
    COUNT(*) AS times_bought_together
FROM invoice_line il1
JOIN invoice_line il2 ON il1.invoice_id = il2.invoice_id AND il1.track_id <> il2.track_id
JOIN track t1 ON il1.track_id = t1.track_id
JOIN track t2 ON il2.track_id = t2.track_id
JOIN album al1 ON t1.album_id = al1.album_id
JOIN album al2 ON t2.album_id = al2.album_id
JOIN artist ar1 ON al1.artist_id = ar1.artist_id
JOIN artist ar2 ON al2.artist_id = ar2.artist_id
GROUP BY artist_1, artist_2
ORDER BY times_bought_together DESC
LIMIT 10;

SELECT 
    al1.title AS album_1, 
    al2.title AS album_2, 
    COUNT(*) AS times_bought_together
FROM invoice_line il1
JOIN invoice_line il2 ON il1.invoice_id = il2.invoice_id AND il1.track_id <> il2.track_id
JOIN track t1 ON il1.track_id = t1.track_id
JOIN track t2 ON il2.track_id = t2.track_id
JOIN album al1 ON t1.album_id = al1.album_id
JOIN album al2 ON t2.album_id = al2.album_id
GROUP BY album_1, album_2
ORDER BY times_bought_together DESC
LIMIT 10;


-- Subjective Question 5


SELECT
    i.billing_country AS region,
    COUNT(DISTINCT i.customer_id) AS total_customers,
    COUNT(i.invoice_id) AS total_orders,
    SUM(i.total) AS total_revenue,
    ROUND(SUM(i.total) / COUNT(i.invoice_id), 2) AS avg_order_value,
    ROUND(COUNT(i.invoice_id) / COUNT(DISTINCT i.customer_id), 2) AS avg_purchase_frequency
FROM invoice i
GROUP BY i.billing_country
ORDER BY total_revenue DESC;


WITH last_purchase AS (
    SELECT
        customer_id,
        billing_country AS region,
        MAX(invoice_date) AS last_order_date
    FROM invoice
    GROUP BY customer_id, billing_country
),
churned_customers AS (
    SELECT 
        region,
        COUNT(customer_id) AS churned_count  
    FROM last_purchase
    WHERE last_order_date < DATE_SUB('2020-12-30', INTERVAL 6 MONTH)
    GROUP BY region
)
SELECT 
    l.region, 
    COUNT(DISTINCT l.customer_id) AS total_customers,  
    COALESCE((SELECT churned_count FROM churned_customers c WHERE c.region = l.region),0) AS churned_customers,
    ROUND((COALESCE((SELECT churned_count FROM churned_customers c WHERE c.region = l.region),0)/COUNT(DISTINCT l.customer_id))*100,2) AS churn_rate
FROM last_purchase l
GROUP BY l.region
ORDER BY churned_customers DESC;
    
    
-- Subjective Question 6'


WITH last_purchase AS (
    SELECT
        customer_id,
        billing_country AS region,
        MAX(invoice_date) AS last_order_date,
        SUM(total) AS total_spent
    FROM invoice
    GROUP BY customer_id, billing_country
),
churned_customers AS (
    SELECT 
        region,
        COUNT(DISTINCT customer_id) AS churned_count  
    FROM last_purchase
    WHERE last_order_date < DATE_SUB('2020-12-30', INTERVAL 6 MONTH)
    GROUP BY region
)
SELECT 
    l.region,
    COUNT(DISTINCT l.customer_id) AS total_customers,
    COALESCE((SELECT churned_count FROM churned_customers c WHERE c.region = l.region), 0) AS churned_customers,
    ROUND((COALESCE((SELECT churned_count FROM churned_customers c WHERE c.region = l.region), 0) / COUNT(DISTINCT l.customer_id)) * 100, 2) AS churn_rate,
    SUM(l.total_spent) AS total_revenue,
    ROUND(SUM(l.total_spent) / COUNT(DISTINCT l.customer_id), 2) AS avg_spending_per_customer
FROM last_purchase l
GROUP BY l.region
ORDER BY churn_rate DESC, avg_spending_per_customer ASC;


WITH purchase_data AS (
    SELECT
        customer_id,
        COUNT(invoice_id) AS total_purchases,
        DATEDIFF(MAX(invoice_date), MIN(invoice_date)) AS total_days_between_first_last,
        NULLIF(COUNT(invoice_id) - 1, 0) AS purchase_intervals,
        SUM(total) AS total_spent,
        ROUND(DATEDIFF(MAX(invoice_date), MIN(invoice_date)) / NULLIF(COUNT(invoice_id) - 1, 1), 2) AS avg_days_between_purchases,
        MAX(invoice_date) AS last_order_date
    FROM invoice
    GROUP BY customer_id
),
customer_segments AS (
    SELECT
        p.customer_id,
        p.total_purchases,
        p.avg_days_between_purchases,
        CASE 
            WHEN p.avg_days_between_purchases <= 180 THEN 'High Frequency'
            WHEN p.avg_days_between_purchases BETWEEN 181 AND 280 THEN 'Moderate Frequency'
            ELSE 'Low Frequency'
        END AS purchase_frequency_segment,
        p.total_spent,
        CASE 
            WHEN p.total_spent >= 106.00 OR p.total_purchases >= 13 THEN 'High Value'
            WHEN p.total_spent BETWEEN 68.00 AND 106.00 OR p.total_purchases BETWEEN 9 AND 13 THEN 'Moderate Value'
            ELSE 'Low Value'
        END AS spending_segment,
        p.last_order_date,
        CASE 
            WHEN p.last_order_date < DATE_SUB('2020-12-30', INTERVAL 6 MONTH) THEN 'Churned'
            WHEN p.last_order_date BETWEEN DATE_SUB('2020-12-30', INTERVAL 6 MONTH) AND DATE_SUB('2020-12-30', INTERVAL 3 MONTH) THEN 'At Risk'
            ELSE 'Active'
        END AS churn_status
    FROM purchase_data p
)
SELECT 
    customer_id,
    total_purchases,
    avg_days_between_purchases,
    purchase_frequency_segment,
    total_spent,
    spending_segment,
    last_order_date,
    churn_status
FROM customer_segments;


-- Subjective Question 7 


WITH purchase_data AS (
    SELECT
        customer_id,
        COUNT(invoice_id) AS total_purchases,
        DATEDIFF(MAX(invoice_date), MIN(invoice_date)) AS total_days_between_first_last,
        NULLIF(COUNT(invoice_id) - 1, 0) AS purchase_intervals,
        SUM(total) AS total_spent,
        ROUND(DATEDIFF(MAX(invoice_date), MIN(invoice_date)) / NULLIF(COUNT(invoice_id) - 1, 1), 2) AS avg_days_between_purchases,
        MAX(invoice_date) AS last_order_date
    FROM invoice
    GROUP BY customer_id
),
customer_segments AS (
    SELECT
        p.customer_id,
        p.total_purchases,
        p.avg_days_between_purchases,
        CASE 
            WHEN p.avg_days_between_purchases <= 180 THEN 'High Frequency'
            WHEN p.avg_days_between_purchases BETWEEN 181 AND 280 THEN 'Moderate Frequency'
            ELSE 'Low Frequency'
        END AS purchase_frequency_segment,
        p.total_spent,
        CASE 
            WHEN p.total_spent >= 106.00 OR p.total_purchases >= 13 THEN 'High Value'
            WHEN p.total_spent BETWEEN 68.00 AND 106.00 OR p.total_purchases BETWEEN 9 AND 13 THEN 'Moderate Value'
            ELSE 'Low Value'
        END AS spending_segment,
        p.last_order_date,
        CASE 
            WHEN p.last_order_date < DATE_SUB('2020-12-30', INTERVAL 6 MONTH) THEN 'Churned'
            WHEN p.last_order_date BETWEEN DATE_SUB('2020-12-30', INTERVAL 6 MONTH) AND DATE_SUB('2020-12-30', INTERVAL 3 MONTH) THEN 'At Risk'
            ELSE 'Active'
        END AS churn_status
    FROM purchase_data p
)
SELECT 
    customer_id,
    total_purchases,
    avg_days_between_purchases,
    purchase_frequency_segment,
    total_spent,
    spending_segment,
    last_order_date,
    churn_status
FROM customer_segments;


-- Subjective Question 10


ALTER TABLE album
ADD COLUMN ReleaseYear INTEGER;


DESCRIBE album;

-- Subjective Question 11 


WITH customer_spending AS (
    SELECT 
        i.customer_id,
        c.country,
        SUM(i.total) AS total_spent_by_customer
    FROM invoice i
    JOIN customer c ON i.customer_id = c.customer_id
    GROUP BY i.customer_id, c.country
),
country_inf AS (
    SELECT 
        country,
        COUNT(DISTINCT customer_id) AS total_customers,
        AVG(total_spent_by_customer) AS avg_spent_per_customer
    FROM customer_spending
    GROUP BY country
)
SELECT 
    ci.country,
    ci.total_customers,
    (COUNT(il.track_id) / ci.total_customers) AS avg_tracks_purchased_per_customer,
    ci.avg_spent_per_customer
FROM country_inf ci
JOIN invoice i ON ci.country = i.billing_country
JOIN invoice_line il ON i.invoice_id = il.invoice_id
GROUP BY ci.country, ci.total_customers, ci.avg_spent_per_customer;