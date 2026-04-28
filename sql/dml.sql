

DROP TABLE IF EXISTS imp_reviews;
CREATE TABLE imp_reviews(
	id INT,
	listing_id INT,
	date_review DATE,
	reviewer_id INT,
	reviewer_name VARCHAR(255),
	comments TEXT,
	rating FLOAT
);



\copy imp_reviews FROM 'data/processed/splitted/reviews.csv' DELIMITER ',' CSV HEADER;

DROP TABLE IF EXISTS imp_hosts;
CREATE TABLE imp_hosts(
	listing_url VARCHAR(255),
	name VARCHAR(255),
	description TEXT,
	picture_url VARCHAR(255),
	host_id INT,
	host_url VARCHAR(255),
	host_name VARCHAR(255),
	host_since DATE,
	host_about TEXT,
	host_response_time VARCHAR(255),
	host_response_rate VARCHAR(255),
	host_is_superhost CHAR(1),
	host_picture_url VARCHAR(255),
	host_listings_count FLOAT,
	host_verifications VARCHAR(255),
	host_identity_verified VARCHAR(255)
);

\copy imp_hosts FROM 'data/processed/splitted/hosts.csv' DELIMITER ',' CSV HEADER;

DROP TABLE IF EXISTS imp_apartments;
CREATE TABLE imp_apartments(
	id INT,
	listing_url VARCHAR(255),
	name VARCHAR(255),
	description TEXT,
	picture_url VARCHAR(255),
	street VARCHAR(255),
	neighbourhood_cleansed VARCHAR(255),
	city VARCHAR(255),
	state VARCHAR(255),
	zipcode VARCHAR(255),
	country_code VARCHAR(255),
	country VARCHAR(255),
	property_type VARCHAR(255),
	accommodates INT,
	bathrooms FLOAT,
	bedrooms FLOAT,
	beds FLOAT,
	amenities TEXT,
	square_feet FLOAT,
	price VARCHAR(255),
	weekly_price VARCHAR(255),
	monthly_price VARCHAR(255),
	security_deposit VARCHAR(255),
	cleaning_fee VARCHAR(255),
	minimum_nights INT,
	maximum_nights INT
);

\copy imp_apartments FROM 'data/processed/splitted/apartments.csv' DELIMITER ',' CSV HEADER;


DELETE FROM imp_apartments WHERE state IS NULL;

UPDATE imp_apartments
SET price = RIGHT(TRANSLATE(price, ',', ''),-1);

UPDATE imp_apartments
SET price = RIGHT(TRANSLATE(price, '$', ''),-1);

UPDATE imp_apartments
SET weekly_price = RIGHT(TRANSLATE(weekly_price, ',', ''),-1);

UPDATE imp_apartments
SET monthly_price = RIGHT(TRANSLATE(monthly_price, ',', ''),-1);

UPDATE imp_apartments
SET security_deposit = RIGHT(TRANSLATE(security_deposit, ',', ''),-1);

UPDATE imp_apartments
SET cleaning_fee = RIGHT(TRANSLATE(cleaning_fee, ',', ''),-1);

ALTER TABLE imp_apartments
ALTER COLUMN price TYPE FLOAT USING price::FLOAT;

ALTER TABLE imp_apartments
ALTER COLUMN weekly_price TYPE FLOAT USING weekly_price::FLOAT;

ALTER TABLE imp_apartments
ALTER COLUMN monthly_price TYPE FLOAT USING monthly_price::FLOAT;

ALTER TABLE imp_apartments
ALTER COLUMN security_deposit TYPE FLOAT USING security_deposit::FLOAT;

ALTER TABLE imp_apartments
ALTER COLUMN cleaning_fee TYPE FLOAT USING cleaning_fee::FLOAT;


-- Insert Country table
INSERT INTO Country (Country_code, Country_name)
SELECT DISTINCT country_code, country
FROM imp_apartments;



-- Insert Stato table
INSERT INTO Stato (State_code,Country_code)
SELECT DISTINCT state,country_code
FROM imp_apartments;



-- Insert Location table
INSERT INTO Location (street_name, neighbourhood_name, city_name, state_code)
SELECT DISTINCT street, neighbourhood_cleansed, city, state
FROM imp_apartments;



-- Insert Image table
INSERT INTO Image(Url_image)
SELECT DISTINCT picture_url
FROM imp_hosts;

INSERT INTO Image (Url_image)
SELECT DISTINCT picture_url
FROM imp_apartments
WHERE picture_url NOT IN (SELECT Url_image FROM Image);

/*
INSERT INTO Image (Url_image)
SELECT DISTINCT host_picture_url
FROM imp_hosts
WHERE host_picture_url NOT IN (SELECT Url_image FROM Image);
*/



-- Insert User table
INSERT INTO "User" (ID_user, User_name)
SELECT DISTINCT host_id, host_name
FROM imp_hosts;

INSERT INTO "User" (ID_user, User_name)
SELECT DISTINCT ir.reviewer_id, ir.reviewer_name
FROM imp_reviews AS ir
WHERE ir.reviewer_id NOT IN (SELECT ID_user FROM "User");

UPDATE "User"
SET ID_image = i.id_image
FROM Image AS i, imp_hosts AS ih
WHERE i.url_image = ih.host_picture_url AND ih.host_id = ID_user;



-- Insert Host table
INSERT INTO Host (ID_host, Host_url, Host_since, Host_about, Host_response_time, Host_response_rate, Host_is_superhost, Host_listings_count, Host_identity_verified)
SELECT DISTINCT host_id, h.host_url, h.host_since, h.host_about, h.host_response_time, h.host_response_rate, h.host_is_superhost, h.host_listings_count, h.host_identity_verified
FROM imp_hosts AS h;




DROP TABLE IF EXISTS Verifications_aux CASCADE;
CREATE TABLE Verifications_aux (
	ID_verification SERIAL,
	Verification_name VARCHAR(255),
  Host_url VARCHAR(255),
	PRIMARY KEY (ID_verification)
);

INSERT INTO Verifications_aux (Verification_name, Host_url)
SELECT regexp_split_to_table(h.host_verifications, ','), h.host_url
FROM imp_hosts AS h;

UPDATE Verifications_aux
SET Verification_name = REPLACE(Verification_name, ' ', '');

UPDATE Verifications_aux
SET Verification_name = REPLACE(Verification_name, '''', '');

UPDATE Verifications_aux
SET Verification_name = REPLACE(Verification_name, '[', '');

UPDATE Verifications_aux
SET Verification_name = REPLACE(Verification_name, ']', '');

INSERT INTO Verifications (Verification_name)
SELECT DISTINCT Verification_name
FROM Verifications_aux;




INSERT INTO hostVerifications (ID_host, ID_verification)
SELECT h.ID_host, v.ID_verification
FROM Host AS h, Verifications AS v, Verifications_aux AS va
WHERE h.host_url = va.Host_url AND v.Verification_name = va.Verification_name
GROUP BY h.ID_host, v.ID_verification;

DROP TABLE IF EXISTS Verifications_aux CASCADE;



INSERT INTO Apartment (id_apartment, Apartment_name, Description, Property_type, Accomodities, Bathroom, Bedroom, Beds, Square_feet, Advertisement_url, Daily_price, Weekly_price, Monthly_price, Minimum_nights, Maximum_nights, Security_deposit, Cleaning_fee)
SELECT DISTINCT a.id, a.name, a.description, a.property_type, a.accommodates, a.bathrooms, a.bedrooms, a.beds, a.square_feet, a.listing_url, a.price, a.weekly_price, a.monthly_price, a.minimum_nights, a.maximum_nights, a.security_deposit, a.cleaning_fee
FROM imp_apartments AS a;

UPDATE Apartment
SET ID_image = i.ID_image
FROM imp_apartments AS ia, Image AS i
WHERE ia.listing_url = advertisement_url AND i.Url_image = ia.picture_url;

UPDATE Apartment
SET ID_host = ih.host_id
FROM imp_hosts AS ih
WHERE ih.listing_url = advertisement_url;

UPDATE Apartment
SET ID_location = l.ID_location
FROM imp_apartments AS ia, Location AS l
WHERE id_apartment = ia.id
	AND l.street_name = ia.street
	AND l.neighbourhood_name = ia.neighbourhood_cleansed
	AND l.city_name = ia.city
	AND l.state_code = ia.state;


DROP TABLE IF EXISTS Amenities_aux CASCADE;
CREATE TABLE Amenities_aux (
	ID_amenity SERIAL,
	Amenity_name VARCHAR(255),
  Listing_url VARCHAR(255),
	PRIMARY KEY (ID_amenity)
);

INSERT INTO Amenities_aux (Amenity_name, Listing_url)
SELECT regexp_split_to_table(a.amenities, ','), a.listing_url
FROM imp_apartments AS a;

UPDATE Amenities_aux
SET Amenity_name = REPLACE(Amenity_name, '"', '');

UPDATE Amenities_aux
SET Amenity_name = REPLACE(Amenity_name, '{', '');

UPDATE Amenities_aux
SET Amenity_name = REPLACE(Amenity_name, '}', '');

INSERT INTO Amenities (Amenity_name)
SELECT DISTINCT Amenity_name
FROM Amenities_aux;



INSERT INTO apartmentAmenities (ID_apartment, ID_amenity)
SELECT ap.ID_apartment, am.ID_amenity
FROM Apartment AS ap, Amenities AS am, Amenities_aux AS aa
WHERE ap.advertisement_url = aa.Listing_url AND am.Amenity_name = aa.Amenity_name
GROUP BY ap.ID_apartment, am.ID_amenity;

DROP TABLE IF EXISTS Amenities_aux CASCADE;



---Delete values not in apartment (unique ids)
DELETE FROM imp_reviews
WHERE listing_id IN (SELECT listing_id FROM imp_reviews WHERE listing_id NOT IN (select id_apartment FROM apartment));


INSERT INTO Review (ID_user, ID_apartment, Comments, Data_review, rating)
SELECT r.reviewer_id, r.listing_id, r.comments, r.date_review,r.rating
FROM imp_reviews AS r;



---Reinsert record for clustering task 
\copy imp_reviews FROM 'data/processed/splitted/reviews.csv' DELIMITER ',' CSV HEADER;


-- Delete temporary table

DROP TABLE IF EXISTS imp_apartments;
DROP TABLE IF EXISTS imp_hosts;


