-- -- Query 1: Anzahl Inserate, Øspreis & echter Median-Preis pro Stadtteil und Zimmertyp
SELECT 
    n.neighbourhood_name AS stadtteil,
    l.room_type,
    COUNT(l.id) AS anzahl_inserate,
    ROUND(AVG(l.price), 2) AS avg_preis,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_preis
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY n.neighbourhood_name, l.room_type
ORDER BY anzahl_inserate DESC;

-- Query 2: Vergleich Hadern mit zentralen Münchner Neighbourhoods
SELECT 
    n.neighbourhood_name AS stadtteil,
    COUNT(l.id) AS anzahl_inserate,
    ROUND(AVG(l.price), 2) AS avg_preis,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_preis,
    ROUND(AVG(l.availability_365), 1) AS avg_verfuegbarkeit
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE n.neighbourhood_name IN ('Hadern', 'Altstadt-Lehel', 'Maxvorstadt', 'Schwabing-West', 'Ludwigsvorstadt-Isarvorstadt')
  AND l.price IS NOT NULL
GROUP BY n.neighbourhood_name
ORDER BY median_preis DESC;

-- Query 3 (RQ 1): Wie stark beeinflussen geografische Lage (Innenstadt vs. Außenbezirke wie Hadern)
-- und Zimmertyp (room_type) das Preisniveau und die Angebotsdichte in München?
SELECT
    CASE 
        WHEN n.neighbourhood_name IN ('Altstadt-Lehel', 'Ludwigsvorstadt-Isarvorstadt', 'Maxvorstadt', 'Schwabing-West', 'Au-Haidhausen') THEN 'Innenstadt'
        WHEN n.neighbourhood_name = 'Hadern' THEN 'Außenbezirk (Hadern)'
        ELSE 'Übrige Außenbezirke'
    END AS lage_kategorie,
    l.room_type,
    COUNT(l.id) AS anzahl_inserate,
    ROUND(COUNT(l.id) * 100.0 / SUM(COUNT(l.id)) OVER (), 1) AS anteil_am_gesamtangebot_pct,
    ROUND(AVG(l.price), 2) AS avg_preis,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_preis
FROM listings l
JOIN neighbourhoods n ON l.neighbourhood_id = n.neighbourhood_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY lage_kategorie, l.room_type
ORDER BY lage_kategorie, anzahl_inserate DESC;

-- Query 4 (RQ 2): Welche Merkmale (Preis, Zimmertyp, Lage, Mindestnächte) hängen am stärksten
-- mit einer hohen Nachfrage (reviews_per_month und number_of_reviews) zusammen?
SELECT 
    l.room_type,
    CASE 
        WHEN l.price < 120 THEN '1_Budget (<120€)'
        WHEN l.price BETWEEN 120 AND 250 THEN '2_Mittel (120-250€)'
        ELSE '3_Premium (>250€)'
    END AS preissegment,
    CASE 
        WHEN l.minimum_nights <= 3 THEN 'Kurzzeit (1-3 Nächte)'
        WHEN l.minimum_nights BETWEEN 4 AND 29 THEN 'Mittel (4-29 Nächte)'
        ELSE 'Langzeit (30+ Nächte)'
    END AS mindestaufenthalt_kategorie,
    COUNT(l.id) AS anzahl_inserate,
    ROUND(AVG(r.reviews_per_month), 2) AS avg_reviews_pro_monat,
    ROUND(AVG(r.number_of_reviews), 1) AS avg_gesamt_bewertungen
FROM listings l
JOIN reviews_summary r ON l.id = r.listing_id
WHERE l.price IS NOT NULL AND r.number_of_reviews > 0
GROUP BY l.room_type, preissegment, mindestaufenthalt_kategorie
HAVING COUNT(l.id) >= 5
ORDER BY avg_reviews_pro_monat DESC;

-- Query 5 (RQ 3): Inwiefern unterscheiden sich gewerbliche Multi-Listing-Hosts von privaten
-- Gelegenheits-Gastgebern hinsichtlich Verfügbarkeit, Mindestaufenthalt und Preisgestaltung?
SELECT 
    CASE 
        WHEN h.calculated_host_listings_count = 1 THEN 'Privat (1 Inserat)'
        WHEN h.calculated_host_listings_count BETWEEN 2 AND 5 THEN 'Klein-Gewerblich (2-5 Inserate)'
        ELSE 'Gewerblich / Professionell (6+ Inserate)'
    END AS host_typ,
    COUNT(l.id) AS anzahl_inserate,
    ROUND(COUNT(l.id) * 100.0 / SUM(COUNT(l.id)) OVER (), 1) AS marktanteil_inserate_pct,
    ROUND(AVG(l.availability_365), 1) AS avg_verfuegbarkeit_tage,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.minimum_nights)::NUMERIC, 1) AS median_mindestnaechte,
    ROUND(AVG(l.price), 2) AS avg_preis,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY l.price)::NUMERIC, 2) AS median_preis
FROM listings l
JOIN hosts h ON l.host_id = h.host_id
WHERE l.price IS NOT NULL AND l.price <= 1000
GROUP BY host_typ
ORDER BY anzahl_inserate DESC;