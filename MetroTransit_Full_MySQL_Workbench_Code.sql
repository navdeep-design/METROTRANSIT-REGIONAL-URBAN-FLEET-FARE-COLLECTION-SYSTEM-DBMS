CREATE DATABASE IF NOT EXISTS MetroTransit;
USE MetroTransit;

CREATE TABLE Passenger (
    Passenger_ID INT PRIMARY KEY,
    F_Name VARCHAR(60) NOT NULL,
    L_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Passenger_Contact (
    Passenger_ID INT NOT NULL,
    Contact_No VARCHAR(20) NOT NULL,
    PRIMARY KEY (Passenger_ID, Contact_No),
    FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Travel_Card (
    Card_Serial_No VARCHAR(30) PRIMARY KEY,
    Passenger_ID INT NOT NULL,
    Issue_Date DATE NOT NULL,
    Current_Balance DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Card_Status VARCHAR(10) NOT NULL,
    CONSTRAINT chk_card_balance CHECK (Current_Balance >= 0),
    CONSTRAINT chk_card_status CHECK (Card_Status IN ('ACTIVE','BLOCKED','EXPIRED')),
    FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Bus_Depot (
    Depot_Code VARCHAR(15) PRIMARY KEY,
    Depot_Name VARCHAR(100) NOT NULL,
    City_Zone VARCHAR(60) NOT NULL,
    Parking_Capacity INT NOT NULL,
    CONSTRAINT chk_parking_capacity CHECK (Parking_Capacity > 0)
);

CREATE TABLE Vehicle (
    Bus_Reg_No VARCHAR(20) PRIMARY KEY,
    Depot_Code VARCHAR(15) NOT NULL,
    Model_Year SMALLINT NOT NULL,
    Seating_Capacity INT NOT NULL,
    Fuel_Type VARCHAR(10) NOT NULL,
    CONSTRAINT chk_seating_capacity CHECK (Seating_Capacity > 0),
    CONSTRAINT chk_fuel_type CHECK (Fuel_Type IN ('DIESEL','ELECTRIC','CNG')),
    FOREIGN KEY (Depot_Code) REFERENCES Bus_Depot(Depot_Code)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Service_Log (
    Bus_Reg_No VARCHAR(20) NOT NULL,
    Log_Seq_Num INT NOT NULL,
    Service_Date DATE NOT NULL,
    Labor_Cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Work_Summary VARCHAR(500) NOT NULL,
    PRIMARY KEY (Bus_Reg_No, Log_Seq_Num),
    CONSTRAINT chk_labor_cost CHECK (Labor_Cost >= 0),
    FOREIGN KEY (Bus_Reg_No) REFERENCES Vehicle(Bus_Reg_No)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Driver (
    Driver_Emp_ID VARCHAR(20) PRIMARY KEY,
    Driver_Name VARCHAR(120) NOT NULL,
    License_Class VARCHAR(20) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    CONSTRAINT uq_driver_phone UNIQUE (Phone)
);

CREATE TABLE Route_Line (
    Route_ID VARCHAR(20) PRIMARY KEY,
    Origin_Station VARCHAR(100) NOT NULL,
    Terminus_Station VARCHAR(100) NOT NULL,
    Total_Stops INT NOT NULL,
    CONSTRAINT chk_total_stops CHECK (Total_Stops >= 2)
);

CREATE TABLE Scheduled_Run (
    Run_Code VARCHAR(30) PRIMARY KEY,
    Route_ID VARCHAR(20) NOT NULL,
    Bus_Reg_No VARCHAR(20) NOT NULL,
    Driver_Emp_ID VARCHAR(20) NULL,
    Departure_Time TIME NOT NULL,
    Arrival_Time TIME NOT NULL,
    Run_Date DATE NOT NULL,
    CONSTRAINT chk_run_times CHECK (Arrival_Time > Departure_Time),
    FOREIGN KEY (Route_ID) REFERENCES Route_Line(Route_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Bus_Reg_No) REFERENCES Vehicle(Bus_Reg_No)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Driver_Emp_ID) REFERENCES Driver(Driver_Emp_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_driver_run_slot UNIQUE (Driver_Emp_ID, Run_Date, Departure_Time)
);

CREATE TABLE Boarding_Tap (
    Card_Serial_No VARCHAR(30) NOT NULL,
    Run_Code VARCHAR(30) NOT NULL,
    Tap_In_Time TIMESTAMP NOT NULL,
    Boarding_Stop VARCHAR(100) NOT NULL,
    Exit_Stop VARCHAR(100) NOT NULL,
    PRIMARY KEY (Card_Serial_No, Run_Code, Tap_In_Time),
    FOREIGN KEY (Card_Serial_No) REFERENCES Travel_Card(Card_Serial_No)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Run_Code) REFERENCES Scheduled_Run(Run_Code)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Fare_Ledger (
    Ledger_ID BIGINT PRIMARY KEY,
    Card_Serial_No VARCHAR(30) NOT NULL,
    Run_Code VARCHAR(30) NOT NULL,
    Tap_In_Time TIMESTAMP NOT NULL,
    Transaction_Time TIMESTAMP NOT NULL,
    Base_Fare DECIMAL(10,2) NOT NULL,
    Final_Charge DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_base_fare CHECK (Base_Fare >= 0),
    CONSTRAINT chk_final_charge CHECK (Final_Charge >= 0),
    CONSTRAINT uq_ledger_tap UNIQUE (Card_Serial_No, Run_Code, Tap_In_Time),
    FOREIGN KEY (Card_Serial_No, Run_Code, Tap_In_Time)
        REFERENCES Boarding_Tap(Card_Serial_No, Run_Code, Tap_In_Time)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

INSERT INTO Passenger VALUES
(1001,'Aarav','Sharma','aarav@example.com'),
(1002,'Meera','Kaur','meera@example.com'),
(1003,'Kabir','Singh','kabir@example.com');

INSERT INTO Passenger_Contact VALUES
(1001,'9876500001'),
(1001,'9876500002'),
(1002,'9876500003'),
(1003,'9876500004');

INSERT INTO Travel_Card VALUES
('MT-CARD-001',1001,'2026-01-10',450.00,'ACTIVE'),
('MT-CARD-002',1002,'2026-02-05',275.50,'ACTIVE'),
('MT-CARD-003',1003,'2026-03-12',0.00,'BLOCKED');

INSERT INTO Bus_Depot VALUES
('DEP-01','Central Depot','North Zone',60),
('DEP-02','Riverside Depot','South Zone',45);

INSERT INTO Vehicle VALUES
('PB10AB1234','DEP-01',2022,50,'DIESEL'),
('PB10CD5678','DEP-02',2024,40,'ELECTRIC');

INSERT INTO Service_Log VALUES
('PB10AB1234',1,'2026-04-01',2500.00,'Engine oil and filter replacement'),
('PB10AB1234',2,'2026-08-15',1200.00,'Brake inspection'),
('PB10CD5678',1,'2026-09-10',800.00,'Battery system inspection');

INSERT INTO Driver VALUES
('DRV-01','Rohan Verma','HMV','9876511111'),
('DRV-02','Simran Gill','HMV','9876522222'),
('DRV-03','Arjun Das','HMV','9876533333');

INSERT INTO Route_Line VALUES
('RT-01','Central Station','University Gate',12),
('RT-02','City Mall','Riverside Terminal',9);

INSERT INTO Scheduled_Run VALUES
('RUN-001','RT-01','PB10AB1234','DRV-01','08:00:00','09:00:00','2026-11-10'),
('RUN-002','RT-02','PB10CD5678','DRV-02','10:00:00','10:45:00','2026-11-10'),
('RUN-003','RT-01','PB10AB1234',NULL,'12:00:00','13:00:00','2026-11-10');

INSERT INTO Boarding_Tap VALUES
('MT-CARD-001','RUN-001','2026-11-10 08:12:00','Central Station','Library Stop'),
('MT-CARD-002','RUN-002','2026-11-10 10:10:00','City Mall','Market Stop'),
('MT-CARD-003','RUN-003','2026-11-10 12:15:00','Central Station','University Gate');

INSERT INTO Fare_Ledger VALUES
(90001,'MT-CARD-001','RUN-001','2026-11-10 08:12:00','2026-11-10 08:12:03',25.00,22.50),
(90002,'MT-CARD-002','RUN-002','2026-11-10 10:10:00','2026-11-10 10:10:02',20.00,20.00),
(90003,'MT-CARD-003','RUN-003','2026-11-10 12:15:00','2026-11-10 12:15:02',30.00,30.00);

SELECT
    fl.Ledger_ID,
    CONCAT(p.F_Name, ' ', p.L_Name) AS Passenger,
    tc.Card_Serial_No,
    sr.Run_Code,
    fl.Final_Charge
FROM Fare_Ledger fl
JOIN Boarding_Tap bt
    ON bt.Card_Serial_No = fl.Card_Serial_No
    AND bt.Run_Code = fl.Run_Code
    AND bt.Tap_In_Time = fl.Tap_In_Time
JOIN Travel_Card tc ON tc.Card_Serial_No = bt.Card_Serial_No
JOIN Passenger p ON p.Passenger_ID = tc.Passenger_ID
JOIN Scheduled_Run sr ON sr.Run_Code = bt.Run_Code;

SELECT
    v.Bus_Reg_No,
    d.Depot_Name,
    sl.Log_Seq_Num,
    sl.Service_Date,
    sl.Work_Summary
FROM Vehicle v
JOIN Bus_Depot d ON d.Depot_Code = v.Depot_Code
LEFT JOIN Service_Log sl ON sl.Bus_Reg_No = v.Bus_Reg_No
ORDER BY v.Bus_Reg_No, sl.Log_Seq_Num;

DELIMITER //

CREATE PROCEDURE sp_cursor_fare_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_ledger BIGINT;
    DECLARE v_passenger VARCHAR(121);
    DECLARE v_card VARCHAR(30);
    DECLARE v_run VARCHAR(30);
    DECLARE v_charge DECIMAL(10,2);

    DECLARE cur_fare CURSOR FOR
        SELECT fl.Ledger_ID, CONCAT(p.F_Name, ' ', p.L_Name),
               fl.Card_Serial_No, fl.Run_Code, fl.Final_Charge
        FROM Fare_Ledger fl
        JOIN Travel_Card tc ON tc.Card_Serial_No = fl.Card_Serial_No
        JOIN Passenger p ON p.Passenger_ID = tc.Passenger_ID
        ORDER BY fl.Ledger_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error while generating fare report.' AS Error_Message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_fare_report;
    CREATE TEMPORARY TABLE tmp_fare_report(
        Ledger_ID BIGINT,
        Passenger_Name VARCHAR(121),
        Card_Serial_No VARCHAR(30),
        Run_Code VARCHAR(30),
        Final_Charge DECIMAL(10,2)
    );

    OPEN cur_fare;
    fare_loop: LOOP
        FETCH cur_fare INTO v_ledger, v_passenger, v_card, v_run, v_charge;
        IF v_done = 1 THEN
            LEAVE fare_loop;
        END IF;
        INSERT INTO tmp_fare_report
        VALUES (v_ledger, v_passenger, v_card, v_run, v_charge);
    END LOOP;
    CLOSE cur_fare;

    SELECT * FROM tmp_fare_report ORDER BY Ledger_ID;
END//

CREATE PROCEDURE sp_cursor_maintenance_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_bus VARCHAR(20);
    DECLARE v_depot VARCHAR(15);
    DECLARE v_cost DECIMAL(12,2);

    DECLARE cur_vehicle CURSOR FOR
        SELECT v.Bus_Reg_No, v.Depot_Code,
               COALESCE(SUM(sl.Labor_Cost), 0)
        FROM Vehicle v
        LEFT JOIN Service_Log sl ON sl.Bus_Reg_No = v.Bus_Reg_No
        GROUP BY v.Bus_Reg_No, v.Depot_Code
        ORDER BY v.Bus_Reg_No;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error while generating maintenance report.' AS Error_Message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_maintenance_report;
    CREATE TEMPORARY TABLE tmp_maintenance_report(
        Bus_Reg_No VARCHAR(20),
        Depot_Code VARCHAR(15),
        Total_Labor_Cost DECIMAL(12,2)
    );

    OPEN cur_vehicle;
    vehicle_loop: LOOP
        FETCH cur_vehicle INTO v_bus, v_depot, v_cost;
        IF v_done = 1 THEN
            LEAVE vehicle_loop;
        END IF;
        INSERT INTO tmp_maintenance_report
        VALUES (v_bus, v_depot, v_cost);
    END LOOP;
    CLOSE cur_vehicle;

    SELECT * FROM tmp_maintenance_report ORDER BY Bus_Reg_No;
END//

CREATE PROCEDURE sp_recharge_card(
    IN p_card VARCHAR(30),
    IN p_amount DECIMAL(10,2),
    OUT p_new_balance DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(10);
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_balance = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Recharge amount must be greater than zero';
    END IF;

    SET v_found = 1;
    SELECT Card_Status, Current_Balance
    INTO v_status, v_balance
    FROM Travel_Card
    WHERE Card_Serial_No = p_card
    FOR UPDATE;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Travel card does not exist';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only ACTIVE cards can be recharged';
    END IF;

    UPDATE Travel_Card
    SET Current_Balance = Current_Balance + p_amount
    WHERE Card_Serial_No = p_card;

    SELECT Current_Balance
    INTO p_new_balance
    FROM Travel_Card
    WHERE Card_Serial_No = p_card;

    COMMIT;
END//

CREATE PROCEDURE sp_assign_driver(
    IN p_run VARCHAR(30),
    IN p_driver VARCHAR(20),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_run_count INT DEFAULT 0;
    DECLARE v_driver_count INT DEFAULT 0;
    DECLARE v_assigned VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_result = 'Assignment failed: database constraint or SQL error';
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_run_count
    FROM Scheduled_Run
    WHERE Run_Code = p_run;

    SELECT COUNT(*) INTO v_driver_count
    FROM Driver
    WHERE Driver_Emp_ID = p_driver;

    IF v_run_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Scheduled run does not exist';
    ELSEIF v_driver_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Driver does not exist';
    END IF;

    SELECT Driver_Emp_ID INTO v_assigned
    FROM Scheduled_Run
    WHERE Run_Code = p_run;

    IF v_assigned IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Run already has a driver';
    END IF;

    UPDATE Scheduled_Run
    SET Driver_Emp_ID = p_driver
    WHERE Run_Code = p_run;

    SET p_result = 'Driver assigned successfully';
END//

CREATE FUNCTION fn_card_balance(p_card VARCHAR(30))
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_balance DECIMAL(10,2);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_balance = NULL;

    SELECT Current_Balance
    INTO v_balance
    FROM Travel_Card
    WHERE Card_Serial_No = p_card;

    RETURN v_balance;
END//

CREATE FUNCTION fn_vehicle_labor_cost(p_bus VARCHAR(20))
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(Labor_Cost), 0.00)
    INTO v_total
    FROM Service_Log
    WHERE Bus_Reg_No = p_bus;

    RETURN v_total;
END//

CREATE TRIGGER trg_fare_before_insert
BEFORE INSERT ON Fare_Ledger
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10);
    DECLARE v_balance DECIMAL(10,2);

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Travel card does not exist';
    END;

    IF NEW.Final_Charge < 0 OR NEW.Base_Fare < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fare amounts cannot be negative';
    END IF;

    SELECT Card_Status, Current_Balance
    INTO v_status, v_balance
    FROM Travel_Card
    WHERE Card_Serial_No = NEW.Card_Serial_No;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Travel card is not ACTIVE';
    END IF;

    IF v_balance < NEW.Final_Charge THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient travel card balance';
    END IF;
END//

CREATE TRIGGER trg_fare_after_insert
AFTER INSERT ON Fare_Ledger
FOR EACH ROW
BEGIN
    UPDATE Travel_Card
    SET Current_Balance = Current_Balance - NEW.Final_Charge
    WHERE Card_Serial_No = NEW.Card_Serial_No;
END//

DELIMITER ;

CALL sp_cursor_fare_report();
CALL sp_cursor_maintenance_report();

SELECT fn_card_balance('MT-CARD-001') AS Current_Balance;
SELECT fn_vehicle_labor_cost('PB10AB1234') AS Total_Labor_Cost;

CALL sp_recharge_card('MT-CARD-001', 50.00, @new_balance);
SELECT @new_balance AS Updated_Balance;

CALL sp_assign_driver('RUN-003', 'DRV-03', @assignment_status);
SELECT @assignment_status AS Assignment_Status;

INSERT INTO Boarding_Tap
(Card_Serial_No, Run_Code, Tap_In_Time, Boarding_Stop, Exit_Stop)
VALUES
('MT-CARD-001','RUN-001','2026-11-10 08:30:00','Central Station','Library Stop');

INSERT INTO Fare_Ledger
(Ledger_ID, Card_Serial_No, Run_Code, Tap_In_Time, Transaction_Time, Base_Fare, Final_Charge)
VALUES
(90004,'MT-CARD-001','RUN-001','2026-11-10 08:30:00',NOW(),10.00,10.00);

SELECT Card_Serial_No, Current_Balance, Card_Status
FROM Travel_Card
ORDER BY Card_Serial_No;

SELECT * FROM Fare_Ledger ORDER BY Ledger_ID;
SELECT * FROM Scheduled_Run ORDER BY Run_Code;
CREATE INDEX idx_passenger_name
ON Passenger(F_Name, L_Name);

CREATE INDEX idx_travel_card_passenger
ON Travel_Card(Passenger_ID);

CREATE INDEX idx_travel_card_status
ON Travel_Card(Card_Status);

CREATE INDEX idx_vehicle_depot
ON Vehicle(Depot_Code);

CREATE INDEX idx_service_log_date
ON Service_Log(Service_Date);

CREATE INDEX idx_service_log_bus
ON Service_Log(Bus_Reg_No);

CREATE INDEX idx_scheduled_run_date
ON Scheduled_Run(Run_Date);

CREATE INDEX idx_scheduled_run_route
ON Scheduled_Run(Route_ID);

CREATE INDEX idx_boarding_tap_time
ON Boarding_Tap(Tap_In_Time);

CREATE INDEX idx_fare_transaction_time
ON Fare_Ledger(Transaction_Time);

CREATE INDEX idx_fare_card
ON Fare_Ledger(Card_Serial_No);

CREATE VIEW vw_passenger_card_details AS
SELECT
    p.Passenger_ID,
    p.F_Name,
    p.L_Name,
    p.Email,
    tc.Card_Serial_No,
    tc.Issue_Date,
    tc.Current_Balance,
    tc.Card_Status
FROM Passenger p
JOIN Travel_Card tc
    ON p.Passenger_ID = tc.Passenger_ID;

CREATE VIEW vw_vehicle_depot_details AS
SELECT
    v.Bus_Reg_No,
    v.Model_Year,
    v.Seating_Capacity,
    v.Fuel_Type,
    d.Depot_Code,
    d.Depot_Name,
    d.City_Zone,
    d.Parking_Capacity
FROM Vehicle v
JOIN Bus_Depot d
    ON v.Depot_Code = d.Depot_Code;

CREATE VIEW vw_driver_schedule AS
SELECT
    sr.Run_Code,
    sr.Run_Date,
    sr.Departure_Time,
    sr.Arrival_Time,
    rl.Route_ID,
    rl.Origin_Station,
    rl.Terminus_Station,
    sr.Bus_Reg_No,
    sr.Driver_Emp_ID,
    dr.Driver_Name
FROM Scheduled_Run sr
JOIN Route_Line rl
    ON sr.Route_ID = rl.Route_ID
JOIN Vehicle v
    ON sr.Bus_Reg_No = v.Bus_Reg_No
LEFT JOIN Driver dr
    ON sr.Driver_Emp_ID = dr.Driver_Emp_ID;

CREATE VIEW vw_fare_transaction_details AS
SELECT
    fl.Ledger_ID,
    fl.Transaction_Time,
    fl.Base_Fare,
    fl.Final_Charge,
    tc.Card_Serial_No,
    p.Passenger_ID,
    CONCAT(p.F_Name, ' ', p.L_Name) AS Passenger_Name,
    sr.Run_Code,
    sr.Run_Date,
    sr.Route_ID
FROM Fare_Ledger fl
JOIN Travel_Card tc
    ON fl.Card_Serial_No = tc.Card_Serial_No
JOIN Passenger p
    ON tc.Passenger_ID = p.Passenger_ID
JOIN Scheduled_Run sr
    ON fl.Run_Code = sr.Run_Code;

CREATE VIEW vw_vehicle_maintenance_summary AS
SELECT
    v.Bus_Reg_No,
    v.Depot_Code,
    COUNT(sl.Log_Seq_Num) AS Total_Service_Records,
    COALESCE(SUM(sl.Labor_Cost), 0.00) AS Total_Labor_Cost,
    MAX(sl.Service_Date) AS Last_Service_Date
FROM Vehicle v
LEFT JOIN Service_Log sl
    ON v.Bus_Reg_No = sl.Bus_Reg_No
GROUP BY
    v.Bus_Reg_No,
    v.Depot_Code;

CREATE VIEW vw_route_run_summary AS
SELECT
    rl.Route_ID,
    rl.Origin_Station,
    rl.Terminus_Station,
    rl.Total_Stops,
    COUNT(sr.Run_Code) AS Total_Scheduled_Runs
FROM Route_Line rl
LEFT JOIN Scheduled_Run sr
    ON rl.Route_ID = sr.Route_ID
GROUP BY
    rl.Route_ID,
    rl.Origin_Station,
    rl.Terminus_Station,
    rl.Total_Stops;

SELECT *
FROM vw_passenger_card_details
ORDER BY Passenger_ID;

SELECT *
FROM vw_vehicle_depot_details
ORDER BY Bus_Reg_No;

SELECT *
FROM vw_driver_schedule
ORDER BY Run_Date, Departure_Time;

SELECT *
FROM vw_fare_transaction_details
ORDER BY Ledger_ID;

SELECT *
FROM vw_vehicle_maintenance_summary
ORDER BY Bus_Reg_No;

SELECT *
FROM vw_route_run_summary
ORDER BY Route_ID;
