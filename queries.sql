-- Query 1: Number of listings, average price & true median price per neighbourhood and room type
SELECT 
    n.neighbourhood_name AS neighbourhood,
    l.room_type,
    COUNT(l.id) AS nr_of_listings,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_price
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY n.neighbourhood_name, l.room_type
ORDER BY nr_of_listings DESC;

-- Query 2: Comparison of Hadern with central Munich neighbourhoods
SELECT 
    n.neighbourhood_name AS neighbourhood,
    COUNT(l.id) AS nr_of_listings,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_price,
    ROUND(AVG(l.availability_365), 1) AS avg_availability
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE n.neighbourhood_name IN ('Hadern', 'Altstadt-Lehel', 'Maxvorstadt', 'Schwabing-West', 'Ludwigsvorstadt-Isarvorstadt')
  AND l.price IS NOT NULL
GROUP BY n.neighbourhood_name
ORDER BY median_price DESC;

-- Query 3 (RQ 1): How strongly do geographical location (city centre vs. outer districts like Hadern)
-- and room type influence price levels and supply density in Munich?
SELECT
    CASE 
        WHEN n.neighbourhood_name IN ('Altstadt-Lehel', 'Ludwigsvorstadt-Isarvorstadt', 'Maxvorstadt', 'Schwabing-West', 'Au-Haidhausen') THEN 'City Centre'
        WHEN n.neighbourhood_name = 'Hadern' THEN 'Outer District (Hadern)'
        ELSE 'Other Outer Districts'
    END AS location_category,
    l.room_type,
    COUNT(l.id) AS nr_of_listings,
    ROUND(COUNT(l.id) * 100.0 / SUM(COUNT(l.id)) OVER (), 1) AS total_supply_share_pct,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_price
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY location_category, l.room_type
ORDER BY location_category, nr_of_listings DESC;

-- Query 4 (RQ 2): Which features (price, room type, location, minimum nights) correlate most strongly
-- with high demand (measured by reviews_per_month and number_of_reviews)?
SELECT 
    l.room_type,
    CASE 
        WHEN l.price < 120 THEN '1_Budget (<120€)'
        WHEN l.price BETWEEN 120 AND 250 THEN '2_Mid-Range (120-250€)'
        ELSE '3_Premium (>250€)'
    END AS price_segment,
    CASE 
        WHEN l.minimum_nights <= 3 THEN 'Short-Term (1-3 nights)'
        WHEN l.minimum_nights BETWEEN 4 AND 29 THEN 'Medium-Term (4-29 nights)'
        ELSE 'Long-Term (30+ nights)'
    END AS min_stay_category,
    COUNT(l.id) AS nr_of_listings,
    ROUND(AVG(r.reviews_per_month), 2) AS avg_reviews_per_month,
    ROUND(AVG(r.number_of_reviews), 1) AS avg_total_reviews
FROM listings l
JOIN reviews_summary r ON l.id = r.listing_id
WHERE l.price IS NOT NULL AND r.number_of_reviews > 0
GROUP BY l.room_type, price_segment, min_stay_category
HAVING COUNT(l.id) >= 5
ORDER BY avg_reviews_per_month DESC;

-- Query 5 (RQ 3): How do commercial multi-listing hosts differ from private occasional hosts
-- regarding availability, minimum stay, and pricing?
SELECT 
    CASE 
        WHEN h.calculated_host_listings_count = 1 THEN 'Private (1 listing)'
        WHEN h.calculated_host_listings_count BETWEEN 2 AND 5 THEN 'Small Commercial (2-5 listings)'
        ELSE 'Commercial / Professional (6+ listings)'
    END AS host_type,
    COUNT(l.id) AS nr_of_listings,
    ROUND(COUNT(l.id) * 100.0 / SUM(COUNT(l.id)) OVER (), 1) AS listing_market_share_pct,
    ROUND(AVG(l.availability_365), 1) AS avg_availability_days,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.minimum_nights)::NUMERIC, 1) AS median_minimum_nights,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_price
FROM listings l
JOIN hosts h ON l.host_id = h.host_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY host_type
ORDER BY nr_of_listings DESC;

-- Query 6: Neighbourhood with the most reviews (Top 5) in direct comparison to Hadern
WITH neighbourhood_reviews AS (
    SELECT 
        n.neighbourhood_name AS neighbourhood,
        COUNT(l.id) AS nr_of_listings,
        SUM(r.number_of_reviews) AS total_reviews,
        SUM(r.number_of_reviews_ltm) AS reviews_last_12_months,
        ROUND(AVG(r.number_of_reviews), 1) AS avg_reviews_per_listing,
        ROUND(AVG(COALESCE(r.reviews_per_month, 0)), 2) AS avg_reviews_per_month,
        RANK() OVER (ORDER BY SUM(r.number_of_reviews) DESC) AS total_reviews_rank
    FROM listings l
    JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
    JOIN reviews_summary r ON l.id = r.listing_id
    GROUP BY n.neighbourhood_name
)
SELECT 
    total_reviews_rank AS rank,
    neighbourhood,
    nr_of_listings,
    total_reviews,
    reviews_last_12_months,
    avg_reviews_per_listing,
    avg_reviews_per_month
FROM neighbourhood_reviews
WHERE total_reviews_rank <= 5 
   OR neighbourhood = 'Hadern'
ORDER BY total_reviews_rank ASC;
