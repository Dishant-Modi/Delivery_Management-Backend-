set search_path to project;
 
/* DROP statements to clean up objects from previous run */
-- Triggers
DROP TRIGGER IF EXISTS trg_truck ON truck;
DROP TRIGGER IF EXISTS trg_driver ON driver;
DROP TRIGGER IF EXISTS trg_route ON route;
DROP TRIGGER IF EXISTS trg_shipments ON shipments;
 
-- Functions
DROP FUNCTION IF EXISTS trg_truck;
DROP FUNCTION IF EXISTS trg_driver;
DROP FUNCTION IF EXISTS trg_route;
DROP FUNCTION IF EXISTS trg_shipments;
 
-- Sequences
DROP SEQUENCE IF EXISTS truck_id_seq;
DROP SEQUENCE IF EXISTS driver_id_seq;
DROP SEQUENCE IF EXISTS route_id_seq;
DROP SEQUENCE IF EXISTS shipment_id_seq;
 
-- Views
DROP VIEW IF EXISTS TruckInfo;
DROP VIEW IF EXISTS DriverInfo;
 
-- Indices
DROP INDEX IF EXISTS IDX_driver_Fname;
DROP INDEX IF EXISTS IDX_driver_Lname;
DROP INDEX IF EXISTS IDX_driver_id;
DROP INDEX IF EXISTS IDX_route_id;
DROP INDEX IF EXISTS IDX_S_location;
DROP INDEX IF EXISTS IDX_E_location;
DROP INDEX IF EXISTS IDX_shipment_id;
DROP INDEX IF EXISTS IDX_status;
DROP INDEX IF EXISTS IDX_deliverytype;
DROP INDEX IF EXISTS IDX_est_deliverydate;
DROP INDEX IF EXISTS IDX_shmt_truck_id_FK;
DROP INDEX IF EXISTS IDX_shmt_route_id_FK;
DROP INDEX IF EXISTS IDX_truck_id;
DROP INDEX IF EXISTS IDX_driver_id_FK;

 
-- Tables


DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS route;
DROP TABLE IF EXISTS truck;
DROP TABLE IF EXISTS driver;

 
/* Creating tables based on entities */
 
CREATE TABLE driver (
    driver_id INTEGER NOT NULL,
    first_name CHAR(60) NOT NULL,
    last_name CHAR(60) NOT NULL,
    licensenumber VARCHAR(60) NOT NULL,
    hiredate DATE NOT NULL,
    phonenumber INTEGER NOT NULL,
    CONSTRAINT PK_driver PRIMARY KEY (driver_id)
);

CREATE TABLE truck (
    truck_id INTEGER NOT NULL,
    driver_id INTEGER NOT NULL,
    make CHAR(60) NOT NULL,
    model VARCHAR(60) NOT NULL,
    year INTEGER NOT NULL,
    licenseplate VARCHAR(60) NOT NULL,
    capacity INTEGER NOT NULL,    
    CONSTRAINT PK_truck PRIMARY KEY (truck_id, driver_id), 
    CONSTRAINT FK_truck_driver_id FOREIGN KEY (driver_id) REFERENCES driver(driver_id)
);

 
CREATE TABLE route(
route_id INTEGER NOT NULL,
startlocation VARCHAR(60) NOT NULL,
endlocation CHAR(60) NOT NULL,
distance FLOAT NOT NULL,
estimatedduration TIME NOT NULL,
fuelcost FLOAT NOT NULL,
constraint PK_route PRIMARY KEY (route_id)
);
 
CREATE TABLE shipments(
shipment_id INTEGER NOT NULL,
driver_id INTEGER NOT NULL,
truck_id INTEGER NOT NULL,
route_id INTEGER NOT NULL,
deliverytype CHAR(60) NOT NULL,
status CHAR(60) NOT NULL,
departuredate DATE,
estimateddeliverydate DATE NOT NULL,
actualdeliverydate DATE,
constraint PK_shipments PRIMARY KEY (shipment_id),
constraint FK_shipments_truck_id FOREIGN KEY (truck_id, driver_id) REFERENCES truck,
constraint FK_shipments_driver_id FOREIGN KEY (driver_id) REFERENCES driver,
constraint FK_shipments_route_id FOREIGN KEY (route_id) REFERENCES route
);
 
 
--INDEX;
--DRIVER
 
--Natural Keys
CREATE INDEX IDX_driver_Fname on driver (first_name);
 
CREATE INDEX IDX_driver_Lname on driver (last_name);
 
CREATE INDEX IDX_driver_id on driver (driver_id);
 
 
--ROUTE
 
--Natural Keys
CREATE INDEX IDX_route_id on route (route_id);
 
CREATE INDEX IDX_S_location on route (startlocation);
 
CREATE INDEX IDX_E_location on route (endlocation);
 
--SHIPMENTS
 
--Natural Keys
CREATE INDEX IDX_shipment_id on shipments (shipment_id);
 
CREATE INDEX IDX_status on shipments (status);
 
CREATE INDEX IDX_deliverytype on shipments (deliverytype);
 
CREATE INDEX IDX_est_deliverydate on shipments (estimateddeliverydate);
 
--Foreign Keys
CREATE INDEX IDX_shmt_truck_id_FK on shipments (truck_id);
CREATE INDEX IDX_shmt_driver_id_FK on shipments (driver_id);
 
CREATE INDEX IDX_shmt_route_id_FK on shipments (route_id);
 
--TRUCK
 
--Natural Keys
CREATE INDEX IDX_truck_id on truck (truck_id);
 
--Foreign Keys
CREATE INDEX IDX_driver_id_FK on truck (driver_id);
/* Alter Tables by adding Audit Columns */ 
ALTER TABLE driver 
ADD COLUMN created_by    VARCHAR(50), 
             ADD COLUMN date_created  DATE, 
             ADD COLUMN modified_by   VARCHAR(50), 
             ADD COLUMN date_modified DATE; 
ALTER TABLE route 
ADD COLUMN created_by    VARCHAR(50), 
             ADD COLUMN date_created  DATE, 
             ADD COLUMN modified_by   VARCHAR(50), 
             ADD COLUMN date_modified DATE; 
ALTER TABLE shipments 
ADD COLUMN created_by    VARCHAR(50), 
             ADD COLUMN date_created  DATE, 
              ADD COLUMN modified_by   VARCHAR(50), 
              ADD COLUMN date_modified DATE; 
ALTER TABLE truck 
ADD COLUMN created_by    VARCHAR(50), 
             ADD COLUMN date_created  DATE, 
             ADD COLUMN modified_by   VARCHAR(50), 
             ADD COLUMN date_modified DATE; 
/* Create Views */ 
CREATE VIEW TruckInfo AS 
SELECT truck_id, make, model, licenseplate, capacity 
FROM truck; 
CREATE VIEW DriverInfo AS 
SELECT driver_id, first_name, last_name, licensenumber, phonenumber 
FROM driver; 
/* Create Sequences */
 
CREATE SEQUENCE truck_id_seq
    INCREMENT BY 1
    START WITH 1
    NO MAXVALUE
    MINVALUE 0
    CACHE 1;

CREATE SEQUENCE driver_id_seq
    INCREMENT BY 1
    START WITH 1
    NO MAXVALUE
    MINVALUE 0
    CACHE 1;

CREATE SEQUENCE route_id_seq
    INCREMENT BY 1
    START WITH 1
    NO MAXVALUE
    MINVALUE 0
    CACHE 1;

CREATE SEQUENCE shipment_id_seq
    INCREMENT BY 1
    START WITH 1
    NO MAXVALUE
    MINVALUE 0
    CACHE 1;


 
/* Create Triggers */
 
 
-- Trigger function for truck: Automatically assigns sequential IDs, sets creation and modification.
CREATE OR REPLACE FUNCTION trg_truck() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.truck_id IS NULL THEN
        NEW.truck_id := nextval('truck_id_seq');
    END IF;
    IF NEW.created_by IS NULL THEN
        NEW.created_by := current_user;
    END IF;
    IF NEW.date_created IS NULL THEN
        NEW.date_created := NOW();
    END IF;
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        NEW.modified_by := current_user;
        NEW.date_modified := NOW();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_truck
    BEFORE INSERT OR UPDATE ON truck
    FOR EACH ROW
    EXECUTE FUNCTION trg_truck();
 
-- Trigger function for driver: Automatically assigns sequential IDs, sets hire date, creation and modification.
CREATE OR REPLACE FUNCTION trg_driver() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.driver_id IS NULL THEN
        NEW.driver_id := nextval('driver_id_seq');
    END IF;
    IF NEW.hiredate IS NULL THEN
        NEW.hiredate := CURRENT_DATE;
    END IF;
    IF NEW.created_by IS NULL THEN
        NEW.created_by := current_user;
    END IF;
    IF NEW.date_created IS NULL THEN
        NEW.date_created := NOW();
    END IF;
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        NEW.modified_by := current_user;
        NEW.date_modified := NOW();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_driver
    BEFORE INSERT OR UPDATE ON driver
    FOR EACH ROW
    EXECUTE FUNCTION trg_driver();
 
-- Trigger function for route: Automatically assigns sequential IDs and sets creation and modification.
CREATE OR REPLACE FUNCTION trg_route() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.route_id IS NULL THEN
        NEW.route_id := nextval('route_id_seq');
    END IF;
    IF NEW.created_by IS NULL THEN
        NEW.created_by := current_user;
    END IF;
    IF NEW.date_created IS NULL THEN
        NEW.date_created := NOW();
    END IF;
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        NEW.modified_by := current_user;
        NEW.date_modified := NOW();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_route
    BEFORE INSERT OR UPDATE ON route
    FOR EACH ROW
    EXECUTE FUNCTION trg_route();
 
-- Trigger function for shipments: Automatically assigns sequential IDs, sets actual delivery date, creation and modification. Creation date is automatically set to shipment departure date.
CREATE OR REPLACE FUNCTION trg_shipments() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.shipment_id IS NULL THEN
        NEW.shipment_id := nextval('shipment_id_seq');
    END IF;
    IF NEW.created_by IS NULL THEN
        NEW.created_by := current_user;
    END IF;
    IF NEW.date_created IS NULL THEN
        NEW.date_created := NEW.departuredate;
    END IF;
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        NEW.modified_by := current_user;
        NEW.date_modified := NOW();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
CREATE TRIGGER trg_shipments
    BEFORE INSERT OR UPDATE ON shipments
    FOR EACH ROW
    EXECUTE FUNCTION trg_shipments();
	
/* Insert data into the driver table */
INSERT INTO driver (first_name, last_name, licensenumber, phonenumber) VALUES
('John', 'Doe', 'ABC123', 12345678),
('Jane', 'Smith', 'XYZ456', 98765432),
('Michael', 'Johnson', 'DEF789', 55555555),
('Emily', 'Brown', 'GHI012', 11111111),
('William', 'Jones', 'JKL345', 22222222),
('Sophia', 'Davis', 'MNO678', 33333333),
('Alexander', 'Martinez', 'PQR901', 44444444),
('Olivia', 'Garcia', 'STU234', 66666666),
('James', 'Wilson', 'VWX567', 77777777),
('Emma', 'Lopez', 'YZA890', 88888888),
('David', 'Wilson', 'ABC123', 12345678),
('Jessica', 'Taylor', 'XYZ456', 98765432),
('Christopher', 'Brown', 'DEF789', 55555555),
('Sarah', 'Clark', 'GHI012', 11111111),
('Daniel', 'Moore', 'JKL345', 22222222),
('John', 'Smith', 'ABC123', 12345678),
('Emily', 'Johnson', 'XYZ456', 98765432),
('Michael', 'Williams', 'DEF789', 55555555),
('Jessica', 'Martinez', 'GHI012', 11111111),
('David', 'Garcia', 'JKL345', 22222222),
('Alice', 'Johnson', 'X2234567', 12345678),
('Bob', 'Anderson', 'A9876543', 19876543),
('Charlie', 'Miller', 'B1234567', 12309845),
('Diana', 'Harris', 'C1238976', 12345607),
('Ethan', 'Martinez', 'D6543210', 98765432),
('Will', 'Smith', 'D6543210', 98879432),
('Brad', 'Pitt', 'D6543210', 98876792);
 
 
/* Insert data into the truck table */
INSERT INTO truck (driver_id, make, model, year, licenseplate, capacity) VALUES
(1, 'Ford', 'F150', 2019, 'ABC123', 5000),
(2, 'Chevrolet', 'Silverado', 2020, 'XYZ456', 6000),
(3, 'Toyota', 'Tacoma', 2018, 'DEF789', 4500),
(4, 'Nissan', 'Frontier', 2017, 'GHI012', 5500),
(5, 'Dodge', 'Ram 1500', 2021, 'JKL345', 5200),
(6, 'GMC', 'Sierra 1500', 2019, 'MNO678', 5100),
(7, 'Ford', 'Ranger', 2016, 'PQR901', 4800),
(8, 'Chevrolet', 'Colorado', 2022, 'STU234', 4700),
(9, 'Toyota', 'Tundra', 2020, 'VWX567', 5900),
(10, 'Nissan', 'Titan', 2018, 'YZA890', 5600),
(11, 'Ford', 'F150', 2019, 'ABC123', 5000),
(12, 'Chevrolet', 'Silverado', 2020, 'XYZ456', 6000),
(13, 'Toyota', 'Tacoma', 2018, 'DEF789', 4500),
(14, 'Nissan', 'Frontier', 2017, 'GHI012', 5500),
(15, 'Dodge', 'Ram 1500', 2021, 'JKL345', 5200),
(25, 'Ford', 'F150', 2019, 'ABC123', 5000),
(16, 'Chevrolet', 'Silverado', 2020, 'XYZ456', 6000),
(17, 'Toyota', 'Tacoma', 2018, 'DEF789', 4500),
(18, 'Nissan', 'Frontier', 2017, 'GHI012', 5500),
(19, 'Dodge', 'Ram 1500', 2021, 'JKL345', 5200),
(20, 'GMC', 'Sierra 1500', 2019, 'MNO678', 5100),
(26, 'Volvo', 'VNL', 2019, 'ABC123', 18000),
(22, 'Freightliner', 'Cascadia', 2020, 'XYZ789', 15000),
(21, 'Kenworth', 'T680', 2021, 'JKL456', 20000),
(23, 'Peterbilt', '579', 2019, 'GHJ123', 16000),
(24, 'Mack', 'Anthem', 2018, 'TYU789', 17000);
 
/* Insert data into the route table */
INSERT INTO route (startlocation, endlocation, distance, estimatedduration, fuelcost) VALUES
('Brooklyn', 'New York', 200.5, '08:00:00', 100.25),
('New York', 'Miami', 150.2, '06:30:00', 75.10),
('Miami', 'California', 180.7, '07:45:00', 90.35),
('California', 'Chicago', 220.9, '09:15:00', 110.45),
('Chicago', 'Boston', 300.1, '11:30:00', 150.05),
('Boston', 'Seattle', 280.3, '10:45:00', 140.15),
('Seattle', 'Atlanta', 190.6, '08:30:00', 95.30),
('Atlanta', 'Orlando', 210.8, '09:00:00', 105.40),
('Orlando', 'Austin', 250.4, '10:00:00', 125.20),
('Austin', 'San Diego', 270.5, '10:45:00', 135.25),
('Brooklyn', 'New York', 200.5, '08:00:00', 100.25),
('New York', 'Miami', 150.2, '06:30:00', 75.10),
('Miami', 'California', 180.7, '07:45:00', 90.35),
('California', 'Chicago', 220.9, '09:15:00', 110.45),
('Chicago', 'Boston', 300.1, '11:30:00', 150.05),
('Brooklyn', 'New York', 200.5, '08:00:00', 100.25),
('New York', 'Miami', 150.2, '06:30:00', 75.10),
('Miami', 'California', 180.7, '07:45:00', 90.35),
('California', 'Chicago', 220.9, '09:15:00', 110.45),
('Chicago', 'Boston', 300.1, '11:30:00', 150.05),
('Dallas', 'Houston', 239.3, '03:00:00', 150.00),
('Austin', 'San Antonio', 79.6, '01:10:00', 50.00),
('El Paso', 'Phoenix', 430.1, '06:45:00', 250.00),
('Denver', 'Salt Lake City', 519.8, '08:00:00', 300.00),
('Atlanta', 'Nashville', 248.9, '03:30:00', 160.00);
 
/* Insert data into the shipments table, assuming truck ID 22 has multiple shipments */
INSERT INTO shipments (driver_id, truck_id, route_id, deliverytype, status, departuredate, estimateddeliverydate, actualdeliverydate) VALUES
(1, 1, 1, 'Express', 'Delivered', '2024-04-16', '2024-04-19', '2024-04-20'),
(2, 2, 2, 'Standard', 'In Transit', '2024-04-19', '2024-04-25', NULL),
(3, 3, 3, 'Express', 'Delivered', '2024-04-13', '2024-04-17', '2024-04-18'),
(4, 4, 4, 'Standard', 'Delivered', '2024-04-15', '2024-04-21', '2024-04-22'),
(5, 5, 5, 'Express', 'In Transit', '2024-04-21', '2024-04-27', NULL),
(6, 6, 6, 'Standard', 'In Transit', '2024-04-24', '2024-04-30', NULL),
(7, 7, 7, 'Express', 'Delivered', '2024-04-10', '2024-04-14', '2024-04-15'),
(8, 8, 8, 'Standard', 'In Transit', '2024-04-28', '2024-05-05', NULL),
(9, 9, 9, 'Express', 'In Transit', '2024-05-02', '2024-05-10', NULL),
(10, 10, 10, 'Standard', 'Delivered', '2024-04-25', '2024-04-27', '2024-04-28'),
(11, 11, 11, 'Express', 'Delivered', '2024-04-16', '2024-04-19', '2024-04-20'),
(12, 12, 12, 'Standard', 'In Transit', '2024-04-20', '2024-04-25', NULL),
(13, 13, 13, 'Express', 'Delivered', '2024-04-13', '2024-04-17', '2024-04-18'),
(14, 14, 14, 'Standard', 'Delivered', '2024-04-15', '2024-04-21', '2024-04-22'),
(15, 15, 15, 'Express', 'In Transit', '2024-04-21', '2024-04-27', NULL),
(16, 17, 17, 'Standard', 'In Transit', '2024-04-20', '2024-04-25', NULL),
(17, 18, 18, 'Express', 'Delivered', '2024-04-13', '2024-04-17', '2024-04-18'),
(18, 19, 19, 'Standard', 'Delivered', '2024-04-15', '2024-04-21', '2024-04-22'),
(19, 20, 20, 'Express', 'In Transit', '2024-04-21', '2024-04-27', NULL),
(20, 21, 16, 'Standard', 'In Transit', '2024-04-24', '2024-04-30', NULL),
(22, 23, 24, 'Expedited', 'In Transit', '2024-04-24', '2024-04-30', NULL),
(21, 24, 25, 'Standard', 'Delivered', '2024-04-16', '2024-04-20', '2024-04-21'),
(23, 25, 15, 'Standard', 'In Transit', '2024-04-28', '2024-05-05', NULL),
(24, 26, 24, 'Expedited', 'Delivered', '2024-04-10', '2024-04-14', '2024-04-15'),
(10, 10, 1, 'Express', 'Delivered', '2024-05-01', '2024-05-03', '2024-05-03'), 
(1, 1, 2, 'Standard', 'In Transit', '2024-05-05', '2024-05-12', NULL), 
(3, 3, 3, 'Expedited', 'In Transit', '2024-05-02', '2024-05-08', NULL), 
(4, 4, 4, 'Express', 'In Transit', '2024-05-06', '2024-05-10', NULL), 
(7, 7, 5, 'Standard', 'Delivered', '2024-04-28', '2024-04-30', '2024-04-30'); 