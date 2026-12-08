CREATE TABLE country_region (
  country TEXT PRIMARY KEY,
  region  TEXT NOT NULL
);

INSERT INTO country_region (country, region) VALUES
-- East Asia
('China','East Asia'),('Hong Kong','East Asia'),('Macau','East Asia'),
('Taiwan','East Asia'),('Japan','East Asia'),('South Korea','East Asia'),
('North Korea','East Asia'),('Mongolia','East Asia'),
-- Southeast Asia
('Malaysia','Southeast Asia'),('Singapore','Southeast Asia'),
('Thailand','Southeast Asia'),('Indonesia','Southeast Asia'),
('Philippines','Southeast Asia'),('Vietnam','Southeast Asia'),
('Cambodia','Southeast Asia'),('Laos','Southeast Asia'),
('Myanmar','Southeast Asia'),('Burma','Southeast Asia'),
('Brunei','Southeast Asia'),('East Timor','Southeast Asia'),
-- South Asia
('India','South Asia'),('Pakistan','South Asia'),('Bangladesh','South Asia'),
('Sri Lanka','South Asia'),('Nepal','South Asia'),('Bhutan','South Asia'),
('Maldives','South Asia'),('Afghanistan','South Asia'),
-- Oceania
('Australia','Oceania'),('New Zealand','Oceania'),('Papua New Guinea','Oceania'),
('Fiji','Oceania'),('Samoa','Oceania'),('Tonga','Oceania'),('Vanuatu','Oceania'),
('Solomon Islands','Oceania'),('New Caledonia','Oceania'),
('French Polynesia','Oceania'),('Guam','Oceania'),('Kiribati','Oceania'),
('Marshall Islands','Oceania'),('Micronesia','Oceania'),('Palau','Oceania'),
('Nauru','Oceania'),('Tuvalu','Oceania'),('Cook Islands','Oceania'),
('Northern Mariana Islands','Oceania'),('American Samoa','Oceania');