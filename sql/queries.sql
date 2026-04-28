---1	InsertHost/User
INSERT INTO "User" (ID_user, User_name, ID_image)
VALUES (10001, 'RandomHost', 1); -- Assuming the image ID is 1

INSERT INTO Host (ID_host, Host_url, Host_since, Host_about, Host_response_time, Host_response_rate, Host_is_superhost, Host_listings_count, Host_identity_verified)
VALUES (10001, 'http://randomhost.com', '2023-09-10', 'About the random host', 'Within an hour', '100%', 'Y', 10, 'Verified');
---2	InsertAparment
INSERT INTO Apartment (
    ID_apartment,
    Apartment_name,
    Description,
    Property_type,
    Accomodities,
    Bathroom,
    Bedroom,
    Beds,
    Square_feet,
    ID_location,
    ID_image,
    ID_host,
    Advertisement_url,
    Daily_price,
    Weekly_price,
    Monthly_price,
    Minimum_nights,
    Maximum_nights,
    Security_deposit,
    Cleaning_fee
)
VALUES (
    10000,
    'Random Apartment',
    'Description of the random apartment',
    'Apartment',
    'Wi-Fi, TV, Kitchen',
    1.5, 
    2,   
    3,   
    1000,
    1,   
    1,   
    10001,  
    'http://randomapartment.com',
    100, 
    600, 
    2000,
    1,   
    7,   
    200, 
    50   
);

---3	InsertReview
INSERT INTO Review (
    ID_review,
    ID_user,
    ID_apartment,
    Comments,
    Data_review
)
VALUES (
    180,
    10001,    
    10001,    
    'Great place to stay!', 
    '2023-09-10' 
);
---4	getMostPopularAmenitiesInCity
SELECT a.Amenity_name AS AmenityName, COUNT(*) AS Count
FROM Amenities a
JOIN apartmentAmenities aa ON a.ID_amenity = aa.ID_amenity
JOIN Apartment ap ON aa.ID_apartment = ap.ID_apartment
JOIN Location l ON ap.ID_location = l.ID_location
WHERE l.City_name = 'New York'
GROUP BY a.Amenity_name
ORDER BY Count DESC
LIMIT 10;

---5	getApartmentsWithPriceRange
SELECT ID_apartment AS ApartmentId, Daily_price AS Price
FROM Apartment
WHERE Daily_price BETWEEN 100 AND 200;

---6	getApartmentsWithSpecificAmenity
SELECT DISTINCT a.*
FROM Apartment a
JOIN apartmentAmenities aa ON a.ID_apartment = aa.ID_apartment
JOIN Amenities am ON aa.ID_amenity = am.ID_amenity
WHERE am.Amenity_name = 'Smoke detector';


---7	getApartmentsNeighborhood

SELECT *
FROM Apartment
WHERE ID_location IN (
    SELECT ID_location
    FROM Location
    WHERE Neighbourhood_name = 'Marble Hill');
	
---8	getApartmentsReviewed

SELECT *
FROM Apartment
JOIN Review ON Apartment.ID_apartment = Review.ID_apartment
WHERE ID_user = 10000;

---9	getPopularAmenitiesInCity

SELECT Stato.State_code AS StateCode,
       Amenities.Amenity_name AS Amenity,
       COUNT(*) AS AmenityCount
FROM Apartment
JOIN Location ON Apartment.ID_location = Location.ID_location
JOIN Stato ON Location.State_code = Stato.State_code
JOIN apartmentAmenities ON Apartment.ID_apartment = apartmentAmenities.ID_apartment
JOIN Amenities ON apartmentAmenities.ID_amenity = Amenities.ID_amenity
WHERE Location.City_name = 'New York'
GROUP BY Amenities.Amenity_name, Stato.State_code
ORDER BY AmenityCount DESC;


---10	getMaxMinPricesCities 

SELECT
  Location.City_name AS City,
  MIN(Apartment.Daily_price) AS Lowest_Price,
  MAX(Apartment.Daily_price) AS Highest_Price
FROM
  Location
  JOIN Apartment ON Location.ID_location = Apartment.ID_location
GROUP BY
  Location.City_name;

---11	getAverageDailyPriceForEachPropertyType

SELECT Property_type, AVG(Daily_price) AS Average_Price
FROM Apartment
GROUP BY Property_type;


---12	getTopHostsByNumberOfListings

SELECT Host_url, Host_listings_count
FROM Host
WHERE Host_listings_count IS NOT NULL
ORDER BY Host_listings_count DESC
LIMIT 10;


---13	getMostPopularAmenities

SELECT a.Amenity_name, COUNT(apartmentAmenities.ID_apartment) AS Count 
FROM Amenities a
JOIN apartmentAmenities ON a.ID_amenity = apartmentAmenities.ID_amenity
GROUP BY a.Amenity_name
ORDER BY Count DESC
LIMIT 5;


---14	getAverageReviewScoresStates

SELECT 
    Stato.State_code, 
    AVG(r.Rating) AS Average_Rating
FROM 
    Location
JOIN 
    Stato ON Location.State_code = Stato.State_code
JOIN 
    Apartment ON Location.ID_location = Apartment.ID_location
JOIN (
    SELECT 
        ID_apartment, 
        AVG(Rating) AS Rating
    FROM 
        Review
    GROUP BY 
        ID_apartment
) AS r ON Apartment.ID_apartment = r.ID_apartment
GROUP BY 
    Stato.State_code;


---15	getSuperHostHighAverageRating

SELECT
	Host.id_host, 
    Host.Host_is_superhost, 
    AVG(Review.Rating) AS Average_Rating
FROM 
    Host 
JOIN 
    Apartment ON Host.ID_host = Apartment.ID_host
JOIN 
    Review ON Apartment.ID_apartment = Review.ID_apartment
WHERE 
    Host.Host_is_superhost = 't'
GROUP BY 
    Host.id_host, 
    Host.Host_is_superhost
HAVING 
    AVG(Review.Rating) >= 3.5
ORDER BY 
    Average_Rating DESC;


---16	getPercentageUserEachState

SELECT 
    State_code,
    Booking_Percentage
FROM (
    SELECT 
        Stato.State_code,
        COUNT(DISTINCT "User".ID_user) * 100.0 / (SELECT COUNT(DISTINCT ID_user) FROM "User") AS Booking_Percentage
    FROM 
        Stato
    LEFT JOIN 
        Location ON Stato.State_code = Location.State_code
    LEFT JOIN 
        Apartment ON Location.ID_location = Apartment.ID_location
    LEFT JOIN 
        Review ON Apartment.ID_apartment = Review.ID_apartment
    LEFT JOIN 
        "User" ON Review.ID_user = "User".ID_user
    GROUP BY 
        Stato.State_code
) AS subquery
WHERE 
    Booking_Percentage > 0
ORDER BY 
    State_code;

---17	getAverageReviewLengthProperty

SELECT 
    Apartment.Property_type, 
    AVG(LENGTH(Review.Comments)) AS Average_Review_Length
FROM 
    Review
JOIN 
    Apartment ON Review.ID_apartment = Apartment.ID_apartment
GROUP BY 
    Apartment.Property_type;


---18	getAverageBookingsEachHost

SELECT u.User_name,
       EXTRACT(MONTH FROM r.Data_review) AS booking_month,
       COUNT(r.ID_review) / COUNT(DISTINCT a.ID_apartment) AS avg_bookings_per_month
FROM "User" u
JOIN Host h ON u.ID_user = h.ID_host
JOIN Apartment a ON h.ID_host = a.ID_host
JOIN Review r ON a.ID_apartment = r.ID_apartment
GROUP BY u.User_name, booking_month;

---19	getBusiestMonthsBookings

SELECT EXTRACT(MONTH FROM Data_review) AS Month, COUNT(ID_review) AS Booking_Count
FROM Review
GROUP BY Month
ORDER BY Booking_Count DESC;

---20	getAverageSquareFootage

SELECT Property_type, AVG(Square_feet) AS avg_square_feet
FROM Apartment
WHERE Square_feet IS NOT NULL
GROUP BY Property_type;

---21	getApartmentsHighestAmenities

SELECT a.ID_apartment, a.Apartment_name, COUNT(aa.ID_amenity) AS num_amenities
FROM Apartment a
JOIN apartmentAmenities aa ON a.ID_apartment = aa.ID_apartment
GROUP BY a.ID_apartment, a.Apartment_name
ORDER BY num_amenities DESC
LIMIT 5;

---22	getHostWithNoReviews

SELECT u.User_name
FROM Host h
JOIN "User" u ON h.ID_host = u.ID_user
JOIN Apartment a ON u.ID_user = a.ID_host
LEFT JOIN Review r ON a.ID_apartment = r.ID_apartment
GROUP BY u.User_name
HAVING COUNT(r.ID_review) = 0;

---23	getHostApartmentsMultipleStates

SELECT u.User_name, COUNT(DISTINCT l.State_code) AS num_states
FROM Host h
JOIN "User" u ON h.ID_host = u.ID_user
JOIN Apartment a ON u.ID_user = a.ID_host
JOIN Location l ON a.ID_location = l.ID_location
GROUP BY u.User_name
HAVING COUNT(DISTINCT l.State_code) > 1;
