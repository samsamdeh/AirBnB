-- reinigung der tabeellen bei erneuten ausführen via cascade
DROP TABLE IF EXISTS reviews_summary CASCADE;
DROP TABLE IF EXISTS listings CASCADE;
DROP TABLE IF EXISTS hosts CASCADE;
DROP TABLE IF EXISTS neighbourhoods CASCADE;

-- tabelle neighbourhoods
CREATE TABLE neighbourhoods (
    neighbourhoods_id SERIAL PRIMARY KEY,
    neighbourhoods_name VARCHAR(150) unique not null
);

-- tabelle hosts
CREATE TABLE hosts(
    host_id BIGINT PRIMARY KEY,
    host_profile_id BIGINT,
    host_name VARCHAR(255),
    calculated_host_listings_count INTEGER
);

-- tabelle listings (unterkünfte)
CREATE TABLE listings (
    id BIGINT PRIMARY KEY,
    name TEXT,
    host_id BIGINT REFERENCES hosts(host_id),
    neighbourhood_id INTEGER REFERENCES neighbourhoods(neighbourhood_id),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    room_type VARCHAR(100),
    price NUMERIC(10, 2),
    minimum_nights INTEGER,
    availability_365 INTEGER,
    license TEXT
);

CREATE TABLE reviews_summary(
    listing_id BIGINT PRIMARY KEY REFERENCES listings(id),
    number_of_reviews INTEGER,
    last_revies DATA,
    reviews_per_month NUMERIC(6,2),
    number_of_reviews_itm INTEGER
);