-- Group 5 CurrentCar baseline: integrated schema and fictional seed rows from the prior group work.
-- Run against a fresh database. A dedicated schema name keeps the existing group database separate.

CREATE DATABASE currentcar_demo;
USE currentcar_demo;

CREATE TABLE MANUFACTURER (
    Manufacturer_ID INT NOT NULL,
    Manufacturer_Name VARCHAR(100) NOT NULL,
    Manufacturer_Country VARCHAR(100) NOT NULL,
    CONSTRAINT pk_manufacturer PRIMARY KEY (Manufacturer_ID)
) ENGINE=InnoDB;

INSERT INTO MANUFACTURER (Manufacturer_ID, Manufacturer_Name, Manufacturer_Country) VALUES
    (1, 'Aster Motors', 'United States'),
    (2, 'Beacon EV', 'United States'),
    (3, 'Cedar Auto', 'United States');

CREATE TABLE VEHICLE_MODEL (
    Model_ID INT NOT NULL,
    Manufacturer_ID INT NOT NULL,
    Model_Name VARCHAR(100) NOT NULL,
    Model_Year INT NOT NULL,
    Body_Type VARCHAR(50),
    CONSTRAINT pk_vehicle_model PRIMARY KEY (Model_ID),
    CONSTRAINT fk_model_manufacturer FOREIGN KEY (Manufacturer_ID) REFERENCES MANUFACTURER (Manufacturer_ID),
    CONSTRAINT uq_model_configuration UNIQUE (Manufacturer_ID, Model_Name, Model_Year)
) ENGINE=InnoDB;

INSERT INTO VEHICLE_MODEL (Model_ID, Manufacturer_ID, Model_Name, Model_Year, Body_Type) VALUES
    (201, 1, 'Aster One', 2026, 'Sedan'),
    (202, 2, 'Beacon Crossover', 2026, 'SUV'),
    (203, 3, 'Cedar City', 2026, 'Hatchback');

CREATE TABLE BATTERY (
    Battery_ID INT NOT NULL,
    Manufacturer_ID INT NOT NULL,
    Battery_Brand VARCHAR(100),
    Battery_Name VARCHAR(100) NOT NULL,
    Capacity_kWh DECIMAL(6,2) NOT NULL,
    Max_AC_Charging_kW DECIMAL(6,2) NOT NULL,
    Max_DC_Charging_kW DECIMAL(6,2) NOT NULL,
    Warranty_Years INT NOT NULL,
    Warranty_Miles INT NOT NULL,
    Warranty_Terms VARCHAR(255) NOT NULL,
    CONSTRAINT pk_battery PRIMARY KEY (Battery_ID),
    CONSTRAINT fk_battery_manufacturer FOREIGN KEY (Manufacturer_ID) REFERENCES MANUFACTURER (Manufacturer_ID),
    CONSTRAINT ck_battery_capacity CHECK (Capacity_kWh > 0),
    CONSTRAINT ck_battery_ac CHECK (Max_AC_Charging_kW >= 0),
    CONSTRAINT ck_battery_dc CHECK (Max_DC_Charging_kW >= 0),
    CONSTRAINT ck_battery_years CHECK (Warranty_Years >= 0),
    CONSTRAINT ck_battery_miles CHECK (Warranty_Miles >= 0)
) ENGINE=InnoDB;

CREATE TABLE CONNECTOR (
    Connector_ID INT NOT NULL,
    Connector_Name VARCHAR(50) NOT NULL,
    Charging_Mode VARCHAR(4) NOT NULL,
    Connector_Description VARCHAR(255) NOT NULL,
    CONSTRAINT pk_connector PRIMARY KEY (Connector_ID),
    CONSTRAINT uq_connector_name UNIQUE (Connector_Name),
    CONSTRAINT ck_connector_mode CHECK (Charging_Mode IN ('AC', 'DC', 'BOTH'))
) ENGINE=InnoDB;

INSERT INTO BATTERY (
    Battery_ID,
    Manufacturer_ID,
    Battery_Brand,
    Battery_Name,
    Capacity_kWh,
    Max_AC_Charging_kW,
    Max_DC_Charging_kW,
    Warranty_Years,
    Warranty_Miles,
    Warranty_Terms
) VALUES
    (101, 1, 'Aster Cells', 'Aster 60', 60.00, 11.50, 170.00, 8, 100000, 'Whichever comes first; minimum 70% capacity.'),
    (102, 1, 'Aster Cells', 'Aster 80', 80.00, 11.50, 250.00, 8, 120000, 'Whichever comes first; minimum 70% capacity.'),
    (103, 2, 'Beacon Energy', 'Beacon 63', 63.00, 10.90, 180.00, 8, 100000, 'Whichever comes first; minimum 70% capacity.'),
    (104, 2, 'Beacon Energy', 'Beacon 84', 84.00, 10.90, 235.00, 10, 100000, 'Whichever comes first; minimum 70% capacity.'),
    (105, 3, 'Cedar Battery', 'Cedar 40', 40.00, 6.60, 50.00, 8, 100000, 'Whichever comes first; minimum 70% capacity.');

INSERT INTO CONNECTOR (Connector_ID, Connector_Name, Charging_Mode, Connector_Description) VALUES
    (1, 'NACS', 'BOTH', 'AC and DC charging through the NACS interface.'),
    (2, 'SAE J1772', 'AC', 'AC charging interface.'),
    (3, 'CCS1', 'DC', 'DC connection; J1772 AC is recorded separately.'),
    (4, 'CHAdeMO', 'DC', 'CHAdeMO DC charging interface.');

CREATE TABLE `TRIM` (
    Trim_ID INT NOT NULL,
    Model_ID INT NOT NULL,
    Battery_ID INT NOT NULL,
    Trim_Name VARCHAR(100) NOT NULL,
    Local_Range_Estimate DECIMAL(7,2) NOT NULL,
    Highway_Range_Estimate DECIMAL(7,2) NOT NULL,
    Combined_Range_Estimate DECIMAL(7,2) NOT NULL,
    Drivetrain VARCHAR(20),
    CONSTRAINT pk_trim PRIMARY KEY (Trim_ID),
    CONSTRAINT fk_trim_model FOREIGN KEY (Model_ID) REFERENCES VEHICLE_MODEL (Model_ID),
    CONSTRAINT fk_trim_battery FOREIGN KEY (Battery_ID) REFERENCES BATTERY (Battery_ID),
    CONSTRAINT ck_trim_local_range CHECK (Local_Range_Estimate > 0),
    CONSTRAINT ck_trim_highway_range CHECK (Highway_Range_Estimate > 0),
    CONSTRAINT ck_trim_combined_range CHECK (Combined_Range_Estimate > 0)
) ENGINE=InnoDB;

INSERT INTO `TRIM` (
    Trim_ID,
    Model_ID,
    Battery_ID,
    Trim_Name,
    Local_Range_Estimate,
    Highway_Range_Estimate,
    Combined_Range_Estimate,
    Drivetrain
) VALUES
    (1001, 201, 101, 'Standard RWD', 235.00, 205.00, 220.00, 'RWD'),
    (1002, 201, 102, 'Long Range AWD', 320.00, 285.00, 300.00, 'AWD'),
    (1003, 202, 103, 'Standard RWD', 245.00, 215.00, 230.00, 'RWD'),
    (1004, 202, 104, 'Long Range AWD', 330.00, 290.00, 310.00, 'AWD'),
    (1005, 203, 105, 'City FWD', 170.00, 145.00, 158.00, 'FWD');

CREATE TABLE PRICE (
    Price_ID INT NOT NULL,
    Trim_ID INT NOT NULL,
    MSRP DECIMAL(10,2) NOT NULL,
    Effective_Start_Date DATE NOT NULL,
    Effective_End_Date DATE,
    CONSTRAINT pk_price PRIMARY KEY (Price_ID),
    CONSTRAINT fk_price_trim FOREIGN KEY (Trim_ID) REFERENCES `TRIM` (Trim_ID),
    CONSTRAINT ck_price_msrp CHECK (MSRP >= 0),
    CONSTRAINT ck_price_dates CHECK (Effective_End_Date IS NULL OR Effective_End_Date >= Effective_Start_Date)
) ENGINE=InnoDB;

INSERT INTO PRICE (Price_ID, Trim_ID, MSRP, Effective_Start_Date, Effective_End_Date) VALUES
    (2001, 1001, 32900.00, '2026-01-01', NULL),
    (2002, 1002, 39900.00, '2026-01-01', NULL),
    (2003, 1003, 34900.00, '2026-01-01', NULL),
    (2004, 1004, 42900.00, '2026-01-01', NULL),
    (2005, 1005, 24900.00, '2026-01-01', NULL);

CREATE TABLE TRIM_CONNECTOR (
    Trim_ID INT NOT NULL,
    Connector_ID INT NOT NULL,
    CONSTRAINT pk_trim_connector PRIMARY KEY (Trim_ID, Connector_ID),
    CONSTRAINT fk_trim_connector_trim FOREIGN KEY (Trim_ID) REFERENCES `TRIM` (Trim_ID),
    CONSTRAINT fk_trim_connector_connector FOREIGN KEY (Connector_ID) REFERENCES CONNECTOR (Connector_ID)
) ENGINE=InnoDB;

INSERT INTO TRIM_CONNECTOR (Trim_ID, Connector_ID) VALUES
    (1001, 1),
    (1002, 1),
    (1003, 2),
    (1003, 3),
    (1004, 2),
    (1004, 3),
    (1005, 2),
    (1005, 4);

CREATE TABLE SELLER (
    Seller_ID INT NOT NULL,
    Seller_Type VARCHAR(20) NOT NULL,
    Seller_Email VARCHAR(100) NOT NULL,
    Seller_Street VARCHAR(150) NOT NULL,
    Seller_City VARCHAR(100) NOT NULL,
    Seller_State CHAR(2) NOT NULL,
    Seller_Zip VARCHAR(10) NOT NULL,
    Account_Verified BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_seller PRIMARY KEY (Seller_ID),
    CONSTRAINT uq_seller_email UNIQUE (Seller_Email),
    CONSTRAINT ck_seller_type CHECK (Seller_Type IN ('Individual', 'Dealership'))
) ENGINE=InnoDB;

INSERT INTO SELLER (
    Seller_ID,
    Seller_Type,
    Seller_Email,
    Seller_Street,
    Seller_City,
    Seller_State,
    Seller_Zip,
    Account_Verified
) VALUES
    (101, 'Individual', 'sarah.mitchell@example.com', '45 Oak Street', 'Edison', 'NJ', '08817', TRUE),
    (102, 'Dealership', 'sales@gardenstateev.example', '1200 Route 1', 'North Brunswick', 'NJ', '08902', TRUE),
    (103, 'Individual', 'james.carter@example.com', '78 Maple Avenue', 'Princeton', 'NJ', '08540', TRUE),
    (104, 'Dealership', 'sales@electroauto.example', '350 Market Street', 'Newark', 'NJ', '07102', TRUE),
    (105, 'Individual', 'emily.parker@example.com', '22 Cedar Lane', 'Freehold', 'NJ', '07728', FALSE);

CREATE TABLE SELLER_INDIVIDUAL (
    Seller_ID INT NOT NULL,
    Seller_FName VARCHAR(50) NOT NULL,
    Seller_LName VARCHAR(50) NOT NULL,
    CONSTRAINT pk_seller_individual PRIMARY KEY (Seller_ID),
    CONSTRAINT fk_seller_individual FOREIGN KEY (Seller_ID) REFERENCES SELLER (Seller_ID)
) ENGINE=InnoDB;

INSERT INTO SELLER_INDIVIDUAL (Seller_ID, Seller_FName, Seller_LName) VALUES
    (101, 'Sarah', 'Mitchell'),
    (103, 'James', 'Carter'),
    (105, 'Emily', 'Parker');

CREATE TABLE SELLER_DEALERSHIP (
    Seller_ID INT NOT NULL,
    Dealership_Name VARCHAR(100) NOT NULL,
    Dealer_License VARCHAR(50) NOT NULL,
    CONSTRAINT pk_seller_dealership PRIMARY KEY (Seller_ID),
    CONSTRAINT fk_seller_dealership FOREIGN KEY (Seller_ID) REFERENCES SELLER (Seller_ID),
    CONSTRAINT uq_dealer_license UNIQUE (Dealer_License)
) ENGINE=InnoDB;

INSERT INTO SELLER_DEALERSHIP (Seller_ID, Dealership_Name, Dealer_License) VALUES
    (102, 'Garden State EV Motors', 'NJ-DEMO-1001'),
    (104, 'Electro Auto Sales', 'NJ-DEMO-1002');

CREATE TABLE VEHICLE (
    VIN CHAR(17) NOT NULL,
    Trim_ID INT NOT NULL,
    Vehicle_Condition VARCHAR(10) NOT NULL,
    Exterior_Color VARCHAR(30),
    Interior_Color VARCHAR(30),
    CONSTRAINT pk_vehicle PRIMARY KEY (VIN),
    CONSTRAINT fk_vehicle_trim FOREIGN KEY (Trim_ID) REFERENCES `TRIM` (Trim_ID),
    CONSTRAINT ck_vehicle_condition CHECK (Vehicle_Condition IN ('New', 'Used'))
) ENGINE=InnoDB;

INSERT INTO VEHICLE (VIN, Trim_ID, Vehicle_Condition, Exterior_Color, Interior_Color) VALUES
    ('DEMO0000000000001', 1001, 'New', 'White', 'Black'),
    ('DEMO0000000000002', 1002, 'New', 'Blue', 'Gray'),
    ('DEMO0000000000003', 1003, 'New', 'Silver', 'Black'),
    ('DEMO0000000000004', 1004, 'New', 'Red', 'Black'),
    ('DEMO0000000000005', 1001, 'Used', 'Black', 'Black'),
    ('DEMO0000000000006', 1002, 'Used', 'Blue', 'White'),
    ('DEMO0000000000007', 1004, 'Used', 'Gray', 'Black'),
    ('DEMO0000000000008', 1005, 'Used', 'Green', 'Gray');

CREATE TABLE VEHICLE_NEW (
    VIN CHAR(17) NOT NULL,
    Factory_Sticker VARCHAR(255),
    Transit_Status VARCHAR(30) NOT NULL,
    Delivery_Odometer INT NOT NULL,
    New_Tax_Credit BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_vehicle_new PRIMARY KEY (VIN),
    CONSTRAINT fk_vehicle_new FOREIGN KEY (VIN) REFERENCES VEHICLE (VIN),
    CONSTRAINT ck_transit_status CHECK (Transit_Status IN ('In Transit', 'On Lot', 'Reserved')),
    CONSTRAINT ck_delivery_odometer CHECK (Delivery_Odometer >= 0)
) ENGINE=InnoDB;

INSERT INTO VEHICLE_NEW (
    VIN,
    Factory_Sticker,
    Transit_Status,
    Delivery_Odometer,
    New_Tax_Credit
) VALUES
    ('DEMO0000000000001', 'example.com', 'On Lot', 12, FALSE),
    ('DEMO0000000000002', 'example.com', 'In Transit', 5, FALSE),
    ('DEMO0000000000003', 'example.com', 'On Lot', 18, FALSE),
    ('DEMO0000000000004', 'example.com', 'Reserved', 9, FALSE);

CREATE TABLE VEHICLE_USED (
    VIN CHAR(17) NOT NULL,
    Mileage INT NOT NULL,
    Battery_Health DECIMAL(5,2),
    Previous_Owners INT NOT NULL,
    Accident_Report INT NOT NULL,
    Used_Tax_Credit BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_vehicle_used PRIMARY KEY (VIN),
    CONSTRAINT fk_vehicle_used FOREIGN KEY (VIN) REFERENCES VEHICLE (VIN),
    CONSTRAINT ck_used_mileage CHECK (Mileage >= 0),
    CONSTRAINT ck_battery_health CHECK (Battery_Health BETWEEN 0 AND 100),
    CONSTRAINT ck_previous_owners CHECK (Previous_Owners >= 0),
    CONSTRAINT ck_accident_report CHECK (Accident_Report >= 0)
) ENGINE=InnoDB;

INSERT INTO VEHICLE_USED (
    VIN,
    Mileage,
    Battery_Health,
    Previous_Owners,
    Accident_Report,
    Used_Tax_Credit
) VALUES
    ('DEMO0000000000005', 28500, 92.50, 1, 0, FALSE),
    ('DEMO0000000000006', 41200, 88.70, 2, 0, FALSE),
    ('DEMO0000000000007', 18750, 95.20, 1, 0, FALSE),
    ('DEMO0000000000008', 56300, 84.60, 2, 1, FALSE);

CREATE TABLE VEHICLE_LISTING (
    Listing_ID INT NOT NULL,
    VIN CHAR(17) NOT NULL,
    Seller_ID INT NOT NULL,
    Asking_Price DECIMAL(10,2) NOT NULL,
    Listing_Location VARCHAR(150) NOT NULL,
    Listing_Status VARCHAR(20) NOT NULL,
    CONSTRAINT pk_vehicle_listing PRIMARY KEY (Listing_ID),
    CONSTRAINT fk_listing_vehicle FOREIGN KEY (VIN) REFERENCES VEHICLE (VIN),
    CONSTRAINT fk_listing_seller FOREIGN KEY (Seller_ID) REFERENCES SELLER (Seller_ID),
    CONSTRAINT ck_listing_price CHECK (Asking_Price > 0),
    CONSTRAINT ck_listing_status CHECK (Listing_Status IN ('Available', 'Sold', 'Reserved'))
) ENGINE=InnoDB;

INSERT INTO VEHICLE_LISTING (
    Listing_ID,
    VIN,
    Seller_ID,
    Asking_Price,
    Listing_Location,
    Listing_Status
) VALUES
    (501, 'DEMO0000000000001', 102, 42900.00, 'North Brunswick, NJ', 'Available'),
    (502, 'DEMO0000000000002', 102, 48900.00, 'North Brunswick, NJ', 'Available'),
    (503, 'DEMO0000000000003', 104, 39500.00, 'Newark, NJ', 'Available'),
    (504, 'DEMO0000000000004', 104, 52900.00, 'Newark, NJ', 'Reserved'),
    (505, 'DEMO0000000000005', 101, 27900.00, 'Edison, NJ', 'Available'),
    (506, 'DEMO0000000000006', 103, 24500.00, 'Princeton, NJ', 'Available'),
    (507, 'DEMO0000000000007', 101, 32900.00, 'Edison, NJ', 'Available'),
    (508, 'DEMO0000000000008', 102, 18900.00, 'North Brunswick, NJ', 'Sold');

CREATE TABLE CUSTOMER (
    Customer_ID INT NOT NULL,
    Customer_FName VARCHAR(50) NOT NULL,
    Customer_LName VARCHAR(50) NOT NULL,
    Email_Address VARCHAR(100) NOT NULL,
    Customer_Zip VARCHAR(10) NOT NULL,
    Registration_Date DATE NOT NULL,
    CONSTRAINT pk_customer PRIMARY KEY (Customer_ID),
    CONSTRAINT uq_customer_email UNIQUE (Email_Address)
) ENGINE=InnoDB;

INSERT INTO CUSTOMER (
    Customer_ID,
    Customer_FName,
    Customer_LName,
    Email_Address,
    Customer_Zip,
    Registration_Date
) VALUES
    (3001, 'Alex', 'Rivera', 'alex.rivera@example.com', '08817', '2026-01-15'),
    (3002, 'Maya', 'Patel', 'maya.patel@example.com', '08540', '2026-02-03'),
    (3003, 'Liam', 'OConnor', 'liam.oconnor@example.com', '07102', '2026-02-19'),
    (3004, 'Chloe', 'Kim', 'chloe.kim@example.com', '08902', '2026-03-04'),
    (3005, 'Noah', 'Brooks', 'noah.brooks@example.com', '07728', '2026-03-22');

CREATE TABLE SEARCH_PREFERENCE (
    Preference_ID INT NOT NULL,
    Customer_ID INT NOT NULL,
    Cust_Veh_Cond VARCHAR(10),
    Cust_Price_Low DECIMAL(10,2),
    Cust_Price_High DECIMAL(10,2),
    Daily_Commute INT,
    Home_Charging BOOLEAN NOT NULL DEFAULT FALSE,
    Pref_Connector VARCHAR(50),
    Pref_Body VARCHAR(50),
    CONSTRAINT pk_search_preference PRIMARY KEY (Preference_ID),
    CONSTRAINT fk_pref_customer FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER (Customer_ID),
    CONSTRAINT uq_pref_customer UNIQUE (Customer_ID),
    CONSTRAINT ck_pref_condition CHECK (Cust_Veh_Cond IN ('New', 'Used', 'Any') OR Cust_Veh_Cond IS NULL),
    CONSTRAINT ck_pref_price_low CHECK (Cust_Price_Low >= 0 OR Cust_Price_Low IS NULL),
    CONSTRAINT ck_pref_price_range CHECK (Cust_Price_High >= Cust_Price_Low OR Cust_Price_High IS NULL OR Cust_Price_Low IS NULL),
    CONSTRAINT ck_pref_commute CHECK (Daily_Commute >= 0 OR Daily_Commute IS NULL)
) ENGINE=InnoDB;

INSERT INTO SEARCH_PREFERENCE (
    Preference_ID,
    Customer_ID,
    Cust_Veh_Cond,
    Cust_Price_Low,
    Cust_Price_High,
    Daily_Commute,
    Home_Charging,
    Pref_Connector,
    Pref_Body
) VALUES
    (4001, 3001, 'New', 35000.00, 50000.00, 35, TRUE, 'NACS', 'Sedan'),
    (4002, 3002, 'Used', 20000.00, 35000.00, 20, TRUE, 'NACS', 'SUV'),
    (4003, 3003, 'Any', 25000.00, 45000.00, 50, FALSE, 'CCS1', 'SUV'),
    (4004, 3004, 'Used', 15000.00, 26000.00, 15, TRUE, 'SAE J1772', 'Hatchback');

CREATE TABLE SAVED_LISTING (
    Customer_ID INT NOT NULL,
    Listing_ID INT NOT NULL,
    Date_Saved DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_saved_listing PRIMARY KEY (Customer_ID, Listing_ID),
    CONSTRAINT fk_saved_customer FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER (Customer_ID),
    CONSTRAINT fk_saved_listing FOREIGN KEY (Listing_ID) REFERENCES VEHICLE_LISTING (Listing_ID)
) ENGINE=InnoDB;

INSERT INTO SAVED_LISTING (Customer_ID, Listing_ID, Date_Saved) VALUES
    (3001, 501, '2026-03-25 10:15:00'),
    (3001, 502, '2026-03-25 10:22:00'),
    (3002, 505, '2026-03-26 14:05:00'),
    (3002, 507, '2026-03-26 14:12:00'),
    (3003, 503, '2026-03-27 09:30:00'),
    (3004, 506, '2026-03-28 18:45:00');
