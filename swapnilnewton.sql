-- Table 1. Album
-- Columns: album_id, title, artist_Id
-- Check for NULLs:
use chinook;

SELECT * FROM Album
WHERE title IS NULL OR album_id IS NULL;
-- Check for duplicates:
SELECT title, artist_Id, COUNT(*) 
FROM Album 
GROUP BY title, artist_Id 
HAVING COUNT(*) > 1;

-- Table 2. Artist
-- Columns: artist_Id, name
-- Check for NULLs:
SELECT * FROM Artist 
WHERE name IS NULL OR artist_Id  IS NULL;
-- Check for duplicates:
SELECT name, COUNT(*) 
FROM Artist 
GROUP BY Name 
HAVING COUNT(*) > 1;

-- Table 3. Customer
-- Columns: customer_id, first_name, last_name, company, address, city, state, country, postal_code, phone	fax, nemail, support_rep_id
-- Check for NULLs:
SELECT * FROM Customer 
WHERE first_name IS NULL OR last_name IS NULL OR email IS NULL;
-- Check for duplicates:
SELECT email, COUNT(*) 
FROM Customer 
GROUP BY email;

-- Table 4. Employee
-- Columns: employee_id, last_name, first_name, title, reports_to, birthdate, hire_date, 
-- address, city, state, country, postal_code, phone, fax, email
-- Check for NULLs:
SELECT * FROM Employee
WHERE last_name IS NULL OR first_name IS NULL OR title IS NULL;
-- Check for duplicates:
SELECT first_name, last_name, title, hire_date, COUNT(*) 
FROM Employee 
GROUP BY first_name, last_name, title, hire_date 
HAVING COUNT(*) > 1;

-- Table 5. Genre
-- Columns: genre_Id, name
-- Check for NULLs:
SELECT * FROM Genre
WHERE genre_Id IS NULL OR name IS NULL;
-- Check for duplicates:
SELECT name, COUNT(*) FROM Genre GROUP BY name HAVING COUNT(*) > 1;

-- Table 6. Invoice
-- Columns: invoice_id, customer_id, invoice_date, billing_address, billing_city, billing_state, billing_country, billing_postal_code,total
-- Check for NULLs:
SELECT * FROM Invoice 
WHERE invoice_id IS NULL OR  customer_id IS NULL OR invoice_date IS NULL OR total IS NULL;
-- Check for duplicates:
SELECT invoice_id,customer_id, invoice_date, total, COUNT(*) 
FROM Invoice 
GROUP BY invoice_id,customer_id, invoice_date, total
HAVING COUNT(*) > 1;

-- Table 7. Invoice_Line ******
-- Columns: invoice_line_id, invoice_id, track_id, unit_price, quantity
-- Check for NULLs:
SELECT * FROM Invoice_Line 
WHERE invoice_id IS NULL OR invoice_line_id IS NULL OR track_id IS NULL OR unit_price IS NULL OR quantity IS NULL;
-- Check for duplicates: ********
SELECT invoice_id, track_id, unit_price, quantity, COUNT(*) as duplicate_count
FROM Invoice_Line
GROUP BY invoice_id, track_id, unit_price, quantity
HAVING COUNT(*) > 1;

-- Table 8. Media_Type
-- Columns: media_type_id, name
-- Check for NULLs:
SELECT * FROM Media_Type WHERE name IS NULL;
-- Check for duplicates: 
SELECT name, COUNT(*) FROM Media_Type GROUP BY name HAVING COUNT(*) > 1;

-- Table 9. playlist *******
-- Columns: playlist_id, name
-- Check for NULLs:
 SELECT * FROM Playlist WHERE Name IS NULL;
 -- Check for duplicates:  ******
 SELECT name, COUNT(*) FROM Playlist GROUP BY name HAVING COUNT(*) > 1;
 
-- Table 10. Playlist_Track
-- Columns: playlist_id, track_id
-- Check for NULLs:
 SELECT * FROM Playlist_Track 
 WHERE playlist_id IS NULL OR track_id IS NULL;
  -- Check for duplicates: 
SELECT playlist_id, track_id, COUNT(*)  FROM Playlist_Track 
GROUP BY playlist_id, track_id
HAVING COUNT(*) > 1;

-- Table 11. Track
-- Columns: track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price
-- Check for NULLs:
SELECT * FROM Track
WHERE name IS NULL OR media_type_id IS NULL OR milliseconds IS NULL OR unit_price IS NULL;
-- Check for duplicates: 
SELECT name, album_id, media_type_id, milliseconds, COUNT(*) 
FROM Track 
GROUP BY name, album_id, media_type_id, milliseconds
HAVING COUNT(*) > 1;

-- 2. Find the top-selling tracks and top artist in the USA and identify their most famous genres.
with top_selling_tracks_artists as (select 
t.name as track_name, art.name as artist_name, g.name as genre_name, 
sum(i.total) as total_sales, 
rank() over (order by sum(i.total) desc) as sales_rank
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join album alb on t.album_id = alb.album_id
join artist art on alb.artist_id = art.artist_id
join genre g on t.genre_id = g.genre_id
where i.billing_country = 'USA'
group by t.name, art.name, g.name)
select * from top_selling_tracks_artists
order by total_sales desc,track_name asc
limit 10;

-- 3.	What is the customer demographic breakdown (age, gender, location) of Chinook's customer base?
select country, coalesce(state, 'None') as state, city, count(*) as customer_count	
from customer
group by country, state, city
order by country;

-- 4. Calculate the total revenue and number of invoices for each country, state, and city:
select billing_country, billing_state, billing_city, sum(total) as total_revenue, count(invoice_id) as total_invoices
from invoice
group by billing_country, billing_state, billing_city
order by billing_country;

-- 5.	Find the top 5 customers by total revenue in each country
with customer_data as (
                       select c.customer_id, c.first_name, c.last_name, c.country, sum(il.unit_price * il.quantity) as total_revenue
                       from customer c
                       join invoice i on c.customer_id = i.customer_id
                       join invoice_line il on i.invoice_id = il.invoice_id
                       group by c.customer_id, c.first_name, c.last_name, c.country
                       )
select customer_id, first_name, last_name, country, total_revenue
from customer_data
order by customer_id desc, total_revenue desc
limit 5;                   

-- 6. Identify the top-selling track for each customer
with customer_data as (
                       select c.customer_id, c.first_name, c.last_name, t.track_id, t.name as track_name, count(il.quantity) as total_track, sum(i.total) as total_cost
                       from customer c
                       join invoice i on c.customer_id = i.customer_id
                       join invoice_line il on i.invoice_id = il.invoice_line_id
                       join track t on il.track_id = t.track_id
                       group by c.customer_id, c.first_name, c.last_name, t.track_id, t.name
                       ),
ranked_tracks as (
                  select *, rank() over(partition by customer_id order by track_id desc) as track_rank
                  from customer_data
                  )
select customer_id, first_name, last_name, track_id, track_name
from ranked_tracks
where track_rank = 1
order by total_track desc, customer_id;     

-- 7. Are there any patterns or trends in customer purchasing behavior (e.g., frequency of purchases, preferred payment methods, average order value)?               
select c.customer_id, c.first_name, c.last_name, min(i.invoice_date) first_purchase, max(i.invoice_date) as last_purchase_date,
round(datediff(max(i.invoice_date), min(i.invoice_date))/ count(i.invoice_id) - 1,0) avg_days, count(i.invoice_id) as total_purchases, sum(i.total) as total_amount,
round(avg(i.total),2) as avg_purchase_amount
from customer c
join invoice i on c.customer_id = i.invoice_id 
group by c.customer_id, c.first_name, c.last_name
order by c.customer_id;
                       
-- 8. What is the customer churn rate?
select max(invoice_date)
from invoice;                       
                       
with filter_data as(
                    select distinct customer_id
                    from invoice
                    where invoice_date >= '2020-12-30' - interval 6 month
                    ),
chunk_customer as(
                  select customer_id
                  from customer
                  where customer_id not in (select customer_id from filter_data)
                  )
select (select count(distinct customer_id) from invoice ) as total_customers,
       (select count(*) from chunk_customer) as total_chunk_customers,
       round(
			(select count(*) from chunk_customer) * 100 / (select count(distinct customer_id) from invoice ), 2) as churn_rate;
                       
-- 9.Calculate the percentage of total sales contributed by each genre in the USA and identify the best-selling genres and artists.                   
with genre_data as (
                    select g.name as genre_name, sum(il.unit_price * il.quantity) as revenue 
                    from invoice i 
                    join invoice_line il on i.invoice_id = il.invoice_line_id
                    join track t on il.track_id = t.track_id
                    join genre g on t.genre_id = g.genre_id
                    group by g.name
                    ),
country_data_sales as (
					   select sum(il.unit_price * il.quantity) as total_revenue 
                       from invoice i
                       join invoice_line il on i.invoice_id = il.invoice_line_id
					   where billing_country = 'USA'
                       )
select  genre_name, ROUND( revenue * 100 / (SELECT total_revenue FROM country_data_sales), 2) AS percentage_sales 
from genre_data
order by percentage_sales  desc;    

-- Top best-selling genres and artists 
select g.name as genre_name, an.name as artist_name, sum(il.unit_price * il.quantity) as total_revenue
from invoice_line il
join track t on il.track_id = t.track_id
join genre g on t.genre_id = g.genre_id
join album a on t.album_id = a.album_id
join artist an on a.artist_id = an.artist_id
group by g.name, an.name
order by total_revenue desc
limit 5;     
					
-- 10.Find customers who have purchased tracks from at least 3 different+ genres
select c.customer_id, c.first_name, c.last_name, count(t.genre_id) as differnet_genre_purchased
from customer c
join invoice i on c.customer_id = i.customer_id 
join invoice_line il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
group by c.customer_id, c.first_name, c.last_name
having count(distinct t.genre_id) >= 3
order by differnet_genre_purchased desc, c.customer_id;

-- 11.Rank genres based on their sales performance in the USA
SELECT g.genre_id, g.name AS genre_name, SUM(il.quantity * il.unit_price) AS total_sales,
    	RANK() OVER(ORDER BY SUM(il.quantity * il.unit_price) DESC) AS genre_rank
from invoice i
join invoice_line il ON i.invoice_id = il.invoice_id
join track t ON il.track_id = t.track_id
join genre g ON t.genre_id = g.genre_id
where i.billing_country = "USA"
group by g.genre_id, g.name
order by genre_rank;

-- 12.Identify customers who have not made a purchase in the last 3 months
select c.customer_id, concat(c.first_name, ' ', c.last_name) as customer_name, max(date(i.invoice_date)) last_purchase_date
from customer c
left join invoice i on c.customer_id = i.customer_id
where not exists(
                 select 1
                 from invoice i1
                 where i1.customer_id = c.customer_id and i1.invoice_date >= '2020-12-30' - interval 3 month
                 )
group by c.customer_id, c.first_name, c.last_name
order by c.customer_id;


-- SUBJECTIVE QUESTIONS
-- 1.Recommend the three albums from the new record label that should be prioritised for advertising and promotion in the USA based on genre sales analysis
select al.album_id, al.title AS album_title, ar.name AS artist_name, g.name AS genre_name, sum(il.unit_price * il.quantity) as total_sales
from invoice i
join invoice_line il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join genre g on t.genre_id = g.genre_id
join album al on t.album_id = al.album_id
join artist ar on al.artist_id = ar.artist_id
group by al.album_id, al.title, ar.name, g.name
order by total_sales desc
limit 5;

use chinook;

-- 2.Determine the top-selling genres in countries other than the USA and identify any commonalities or differences.
select g.genre_id, g.name AS genre_name, SUM(il.unit_price * il.quantity) AS total_sales
from invoice i
join invoice_line il ON i.invoice_id = il.invoice_id
join track t ON il.track_id = t.track_id
join genre g ON t.genre_id = g.genre_id
where i.billing_country != "USA"
group by g.genre_id, g.name
order by total_sales desc, genre_name
limit 5;

-- 3.Customer Purchasing Behavior Analysis: How do the purchasing habits (frequency, basket size, spending amount) of long-term customers differ from those of new customers? What insights can these patterns provide about customer loyalty and retention strategies?
with cus_data as (
    select
        case 
            when year(invoice_date) <= 2019 then 'Long-Term'
            else 'New'
        end as customer_category,
        COUNT(DISTINCT i.invoice_id) AS purchase_frequency,
        SUM(il.quantity) / COUNT(DISTINCT i.invoice_id) AS avg_basket_size,
        SUM(i.total) AS total_amount
    from invoice i
    join invoice_line il ON i.invoice_id = il.invoice_id
    group by customer_category
)
select 
    customer_category,
    ROUND(AVG(purchase_frequency), 2) AS avg_purchase_frequency,
    ROUND(AVG(avg_basket_size), 2) AS avg_basket_size,
    ROUND(AVG(total_amount), 2) AS avg_total_amount
from cus_data
group by customer_category;

-- 4.Product Affinity Analysis: Which music genres, artists, or albums are frequently purchased together by customers? How can this information guide product recommendations and cross-selling initiatives?
-- Genre
WITH genre_data AS (
	SELECT
		i.invoice_id,
        g.name
	FROM invoice i
	JOIN invoice_line il ON i.invoice_id = il.invoice_id
	JOIN track t ON il.track_id = t.track_id
	JOIN genre g ON t.genre_id = g.genre_id
)
SELECT
	g1.name AS genre_1, g2.name AS genre_2, COUNT(*) AS genre_frequent_purchases
FROM genre_data g1
JOIN genre_data g2 ON g1.invoice_id = g2.invoice_id AND g1.name < g2.name
GROUP BY g1.name, g2.name
ORDER BY genre_frequent_purchases DESC
LIMIT 5;

-- Artist 
WITH artist_data AS (
	SELECT
		i.invoice_id, ar.name
	FROM invoice i
	JOIN invoice_line il ON i.invoice_id = il.invoice_id
	JOIN track t ON il.track_id = t.track_id
	JOIN album al ON t.album_id = al.album_id
    JOIN artist ar ON al.artist_id = ar.artist_id
)
SELECT
	ar1.name AS artist_1, ar2.name AS artist_2, COUNT(*) AS artist_frequent_purchases
FROM artist_data ar1
JOIN artist_data ar2 ON ar1.invoice_id = ar2.invoice_id AND ar1.name < ar2.name
GROUP BY ar1.name, ar2.name
ORDER BY artist_frequent_purchases DESC
LIMIT 5;
-- Album 
WITH album_data AS (
	SELECT
		i.invoice_id, al.title
	FROM invoice i
	JOIN invoice_line il ON i.invoice_id = il.invoice_id
	JOIN track t ON il.track_id = t.track_id
	JOIN album al ON t.album_id = al.album_id
)
SELECT
	al1.title AS album_1, al2.title AS album_2, COUNT(*) AS album_frequent_purchases
FROM album_data al1
JOIN album_data al2 ON al1.invoice_id = al2.invoice_id AND al1.title < al2.title
GROUP BY al1.title, al2.title
ORDER BY album_frequent_purchases DESC
LIMIT 5;

-- 5.Regional Market Analysis: Do customer purchasing behaviors and churn rates vary across different geographic regions or store locations? How might these correlate with local demographic or economic factors?
WITH latest_sales AS (
	SELECT 
		customer_id, MAX(invoice_date) AS latest_purchase
	FROM invoice
    GROUP BY customer_id
),
churn_data AS (
	SELECT customer_id, latest_purchase,
        CASE
			WHEN latest_purchase < '2020-12-30' - INTERVAL 3 MONTH THEN "churned_user"
            ELSE "Active_user"
		END as customer_category
	FROM latest_sales
),
country_data AS (
	SELECT
		billing_country AS country,
        COUNT(DISTINCT customer_id) AS total_customers,
        SUM(total) AS revenue,
        AVG(total) AS avg_order_amount,
        COUNT(invoice_id) AS total_orders
	FROM invoice
    GROUP BY billing_country
),
chunk_calculations AS (
	SELECT
		i.billing_country AS country,
        c.customer_category,
        COUNT(DISTINCT c.customer_id) AS total_customers
	FROM invoice i
	JOIN churn_data c ON i.customer_id = c.customer_id AND c.customer_category = "churned_user"
	GROUP BY country, c.customer_category
)
SELECT
	cd.country,
    cd.revenue,
    cd.avg_order_amount,
    cd.total_orders,
    cd.total_customers,
    ROUND(
		COALESCE(CASE WHEN cc.customer_category = "churned_user" THEN cc.total_customers END, 0) * 100
        /
        cd.total_customers
    , 2) AS churn_percentage
FROM country_data cd
LEFT JOIN chunk_calculations cc ON cd.country = cc.country
ORDER BY cd.country;

-- 6.Customer Risk Profiling: Based on customer profiles (age, gender, location, purchase history), which customer segments are more likely to churn or pose a higher risk of reduced spending? What factors contribute to this risk?
WITH cus_data AS (
	SELECT
		DISTINCT customer_id,
        COUNT(*) AS total_latest_orders
	FROM invoice 
    WHERE invoice_date > '2020-12-30' - INTERVAL 1 YEAR
	GROUP BY customer_id
),
summary AS (
	SELECT
		customer_id,
        billing_country AS country,
        SUM(total) AS total_spent,
        COUNT(*) AS total_orders,
        AVG(total) AS avg_order_amount
	FROM invoice
    GROUP BY customer_id, billing_country
)
SELECT
	s.*,
    CASE
		WHEN c.total_latest_orders < 2 OR s.total_orders < 5 OR s.total_spent < 20 THEN "High Risk"
		ELSE "Low Risk"
	END customer_status
FROM summary s
JOIN cus_data c ON s.customer_id = c.customer_id
ORDER BY customer_status, s.customer_id;

-- 7.Customer Lifetime Value Modeling: How can you leverage customer data (tenure, purchase history, engagement) to predict the lifetime value of different customer segments? This could inform targeted marketing and loyalty program strategies. Can you observe any common characteristics or purchase patterns among customers who have stopped purchasing?
SELECT
	c.customer_id,
    CONCAT(c.first_name, " ", c.last_name) AS customer_full_name,
    MIN(DATE(i.invoice_date)) AS first_purchase,
	MAX(DATE(i.invoice_date)) AS latest_purchase,
    DATEDIFF(MAX(DATE(i.invoice_date)), MIN(DATE(i.invoice_date))) AS tenure,
    SUM(i.total) AS total_spent,
    COUNT(i.invoice_id) AS total_orders,
    ROUND(AVG(i.total), 2) AS avg_order_amount,
    CASE
		WHEN MAX(DATE(i.invoice_date)) < '2020-12-30' - INTERVAL 6 MONTH THEN "churned customer"
        ELSE "Active customer"
	END AS customer_category
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY c.customer_id;

-- 8.If data on promotional campaigns (discounts, events, email marketing) is available, how could you measure their impact on customer acquisition, retention, and overall sales?
-- Sales Impact before and after campaign
SELECT 
	CASE 
		WHEN invoice_date < '2019-01-01' THEN 'Before Campaign'
		ELSE 'After Campaign'
	END AS period,
	COUNT(DISTINCT invoice_id) AS total_orders,
	SUM(total) AS total_revenue
FROM invoice
GROUP BY period;

-- Retention rate
SELECT 
    COUNT(DISTINCT customer_id) AS retained_customers
FROM invoice
WHERE invoice_date > '2019-03-31'
  AND customer_id IN (
      SELECT DISTINCT customer_id
      FROM invoice
      WHERE invoice_date BETWEEN '2019-01-01' AND '2019-03-31'
);

-- 10.How can you alter the "Albums" table to add a new column named "ReleaseYear" of type INTEGER to store the release year of each album?
ALTER TABLE album
ADD ReleaseYear INT;

SELECT * FROM album;

-- 11.Chinook is interested in understanding the purchasing behavior of customers based on their geographical location. They want to know the average total amount spent by customers from each country, along with the number of customers and the average number of tracks purchased per customer. Write a SQL query to provide this information.
WITH cus_data AS (
	SELECT
		customer_id,
        billing_country AS country,
        SUM(total) AS total_spent,
        COUNT(invoice_id) AS total_tracks
	FROM invoice
    GROUP BY customer_id, billing_country
)

SELECT
	country,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_tracks),2) AS avg_tracks_per_customer,
    SUM(total_spent) AS total_spent,
    ROUND(AVG(total_spent), 2) AS avg_amount_spent_per_customer
FROM cus_data
GROUP BY country
ORDER BY country;

