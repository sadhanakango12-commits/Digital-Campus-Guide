CREATE DATABASE IF NOT EXISTS CampusPulse;
USE CampusPulse;



CREATE TABLE IF NOT EXISTS BUILDING (
    Building_ID INT AUTO_INCREMENT PRIMARY KEY,
    Building_Name VARCHAR(120) NOT NULL UNIQUE,
    Building_Code VARCHAR(30) NOT NULL UNIQUE,
    Number_of_Floors INT NOT NULL,
    Latitude DECIMAL(10,8) NOT NULL,
    Longitude DECIMAL(11,8) NOT NULL,
    CONSTRAINT chk_building_floors CHECK (Number_of_Floors >= 1)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `USER` (
    User_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Role ENUM('Student','Staff','Admin') NOT NULL,
    Date_Joined DATE NOT NULL,
    Account_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS LOCATION (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Building_ID INT NOT NULL,
    Location_Name VARCHAR(150) NOT NULL,
    Floor_Number INT NOT NULL,
    Room_Number VARCHAR(30),
    Description TEXT,
    Status ENUM('Active','Temporarily Closed','Under Renovation')
        NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_location_building FOREIGN KEY (Building_ID)
        REFERENCES BUILDING(Building_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS CATEGORY (
    Category_ID INT AUTO_INCREMENT PRIMARY KEY,
    Category_Name VARCHAR(100) NOT NULL UNIQUE,
    Icon_Reference VARCHAR(150)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS LOCATION_CATEGORY (
    Location_Category_ID INT AUTO_INCREMENT PRIMARY KEY,
    Location_ID INT NOT NULL,
    Category_ID INT NOT NULL,
    Is_Primary_Category ENUM('Yes','No') NOT NULL DEFAULT 'No',
    UNIQUE KEY uq_location_category (Location_ID, Category_ID),
    CONSTRAINT fk_lc_location FOREIGN KEY (Location_ID)
        REFERENCES LOCATION(Location_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_lc_category FOREIGN KEY (Category_ID)
        REFERENCES CATEGORY(Category_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS OPERATING_HOURS (
    Hours_ID INT AUTO_INCREMENT PRIMARY KEY,
    Location_ID INT NOT NULL,
    Day_of_Week ENUM('Monday','Tuesday','Wednesday','Thursday',
        'Friday','Saturday','Sunday') NOT NULL,
    Opening_Time TIME NULL,
    Closing_Time TIME NULL,
    Is_Closed_All_Day ENUM('Yes','No') NOT NULL DEFAULT 'No',
    CONSTRAINT fk_hours_location FOREIGN KEY (Location_ID)
        REFERENCES LOCATION(Location_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_operating_hours CHECK (
        (Is_Closed_All_Day = 'Yes'
            AND Opening_Time IS NULL AND Closing_Time IS NULL)
        OR
        (Is_Closed_All_Day = 'No'
            AND Opening_Time IS NOT NULL
            AND Closing_Time IS NOT NULL
            AND Opening_Time < Closing_Time)
    )
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS STARTING_POINT (
    Starting_Point_ID INT AUTO_INCREMENT PRIMARY KEY,
    Point_Name VARCHAR(120) NOT NULL UNIQUE,
    Latitude DECIMAL(10,8) NOT NULL,
    Longitude DECIMAL(11,8) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ROUTE_ESTIMATE (
    Estimate_ID INT AUTO_INCREMENT PRIMARY KEY,
    Starting_Point_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Distance_Meters DECIMAL(8,2) NOT NULL,
    Estimated_Walk_Minutes INT NOT NULL,
    Last_Calculated_Date DATE NOT NULL,
    UNIQUE KEY uq_route_pair (Starting_Point_ID, Location_ID),
    
    CONSTRAINT fk_route_start FOREIGN KEY (Starting_Point_ID)
        REFERENCES STARTING_POINT(Starting_Point_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_route_location FOREIGN KEY (Location_ID)
        REFERENCES LOCATION(Location_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_route_distance CHECK (Distance_Meters >= 0),
    CONSTRAINT chk_route_minutes CHECK (Estimated_Walk_Minutes >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS STAFF_LOCATION (
    Staff_Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    User_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Designation VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_staff_location (User_ID, Location_ID),
    CONSTRAINT fk_staff_user FOREIGN KEY (User_ID)
        REFERENCES `USER`(User_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_staff_location FOREIGN KEY (Location_ID)
        REFERENCES LOCATION(Location_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

DROP TABLE IF EXISTS CORRECTION_REQUEST;

CREATE TABLE IF NOT EXISTS CORRECTION_REQUEST (
    Request_ID INT AUTO_INCREMENT PRIMARY KEY,
    User_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Issue_Description TEXT NOT NULL,
    Date_Submitted DATETIME NOT NULL,
    Status ENUM('Pending','Approved','Rejected')
        NOT NULL DEFAULT 'Pending',
    Resolution_Date DATETIME NULL,

    CONSTRAINT fk_request_user FOREIGN KEY (User_ID)
        REFERENCES `USER`(User_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_request_location FOREIGN KEY (Location_ID)
        REFERENCES LOCATION(Location_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_request_resolution CHECK (
        (Status = 'Pending' AND Resolution_Date IS NULL)
        OR
        (Status IN ('Approved','Rejected')
            AND Resolution_Date IS NOT NULL)
    )
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ADMIN_LOG (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Admin_User_ID INT NOT NULL,
    Action_Type VARCHAR(100) NOT NULL,
    Action_Date DATETIME NOT NULL,
    Target_Type VARCHAR(50) NOT NULL,
    Target_ID INT NOT NULL,
    Notes TEXT NULL,
    CONSTRAINT fk_adminlog_user FOREIGN KEY (Admin_User_ID)
        REFERENCES `USER`(User_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS SEARCH_LOG (
    Search_Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    User_ID INT NULL,
    Search_Term VARCHAR(150) NOT NULL,
    Search_Date_Time DATETIME NOT NULL,
    Result_Found ENUM('Yes','No') NOT NULL,
    CONSTRAINT fk_searchlog_user FOREIGN KEY (User_ID)
        REFERENCES `USER`(User_ID)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO BUILDING
(Building_ID, Building_Name, Building_Code, Number_of_Floors, Latitude, Longitude)
VALUES
(1, 'Main Academic Block', 'MAB', 5, 30.51650000, 76.65900000),
(2, 'Library Block', 'LIB', 3, 30.51700000, 76.66000000);

INSERT IGNORE INTO `USER`
(User_ID, Full_Name, Email, Password_Hash, Role, Date_Joined, Account_Status)
VALUES
(1, 'Aarav Student', 'aarav.student@example.com', 'DEMO_HASH_NOT_A_REAL_PASSWORD', 'Student', '2026-08-01', 'Active'),
(2, 'Meera Faculty', 'meera.staff@example.com', 'DEMO_HASH_NOT_A_REAL_PASSWORD', 'Staff', '2026-08-02', 'Active'),
(3, 'Campus Administrator', 'admin@example.com', 'DEMO_HASH_NOT_A_REAL_PASSWORD', 'Admin', '2026-08-03', 'Active'),
(4, 'Inactive Demo User', 'inactive@example.com', 'DEMO_HASH_NOT_A_REAL_PASSWORD', 'Student', '2026-08-04', 'Inactive');

INSERT IGNORE INTO LOCATION
(Location_ID, Building_ID, Location_Name, Floor_Number, Room_Number, Description, Status)
VALUES
(1, 1, 'Computer Science Lab', 2, 'CS-204', 'Computer laboratory for practical sessions', 'Active'),
(2, 1, 'Administrative Office', 1, 'A-101', 'General campus administration and student support', 'Active'),
(3, 2, 'Central Library', 1, 'L-001', 'Main library reading and study area', 'Active'),
(4, 2, 'Seminar Hall', 2, 'L-205', 'Hall for seminars and academic events', 'Temporarily Closed'),
(5, 1, 'Faculty Lounge', 3, 'F-301', 'Common room for faculty members', 'Active');

INSERT IGNORE INTO CATEGORY (Category_ID, Category_Name, Icon_Reference)
VALUES
(1, 'Academic', 'book-icon'),
(2, 'Administration', 'building-icon'),
(3, 'Study', 'library-icon'),
(4, 'Facilities', 'info-icon');

INSERT IGNORE INTO LOCATION_CATEGORY
(Location_Category_ID, Location_ID, Category_ID, Is_Primary_Category)
VALUES
(1, 1, 1, 'Yes'),
(2, 1, 4, 'No'),
(3, 2, 2, 'Yes'),
(4, 3, 3, 'Yes'),
(5, 3, 1, 'No'),
(6, 4, 1, 'Yes'),
(7, 5, 4, 'Yes');

INSERT IGNORE INTO OPERATING_HOURS
(Hours_ID, Location_ID, Day_of_Week, Opening_Time, Closing_Time, Is_Closed_All_Day)
VALUES
(1, 1, 'Monday', '09:00:00', '17:00:00', 'No'),
(2, 1, 'Tuesday', '09:00:00', '17:00:00', 'No'),
(3, 1, 'Sunday', NULL, NULL, 'Yes'),
(4, 3, 'Monday', '08:00:00', '20:00:00', 'No'),
(5, 3, 'Sunday', '10:00:00', '16:00:00', 'No');

INSERT IGNORE INTO STARTING_POINT
(Starting_Point_ID, Point_Name, Latitude, Longitude)
VALUES
(1, 'Main Gate', 30.51600000, 76.65850000),
(2, 'Parking Area', 30.51750000, 76.65880000);

INSERT IGNORE INTO ROUTE_ESTIMATE
(Estimate_ID, Starting_Point_ID, Location_ID, Distance_Meters, Estimated_Walk_Minutes, Last_Calculated_Date)
VALUES
(1, 1, 1, 350.00, 5, CURRENT_DATE()),
(2, 1, 3, 520.00, 8, CURRENT_DATE()),
(3, 2, 2, 260.00, 4, CURRENT_DATE());

INSERT IGNORE INTO STAFF_LOCATION
(Staff_Location_ID, User_ID, Location_ID, Designation)
VALUES
(1, 2, 1, 'Lab In-charge'),
(2, 2, 5, 'Faculty Coordinator');

INSERT IGNORE INTO CORRECTION_REQUEST
(Request_ID, User_ID, Location_ID, Issue_Description, Date_Submitted, Status)
VALUES
(1, 1, 1, 'The lab room number displayed on the directory needs verification.', NOW(), 'Pending'),
(2, 1, 3, 'Please verify the Sunday library timings.', NOW(), 'Pending');

INSERT IGNORE INTO SEARCH_LOG
(Search_Log_ID, User_ID, Search_Term, Search_Date_Time, Result_Found)
VALUES
(1, 1, 'Central Library', NOW(), 'Yes'),
(2, NULL, 'Medical Centre', NOW(), 'No');


DROP FUNCTION IF EXISTS GetLocationPrimaryCategory;
DROP FUNCTION IF EXISTS GetBuildingLocationCount;

DELIMITER $$

CREATE FUNCTION GetLocationPrimaryCategory(p_LocationID INT)
RETURNS VARCHAR(100)
READS SQL DATA
BEGIN
    DECLARE v_category_name VARCHAR(100) DEFAULT NULL;

    IF NOT EXISTS (
        SELECT 1 FROM LOCATION WHERE Location_ID = p_LocationID
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Location ID.';
    END IF;

    SELECT c.Category_Name
      INTO v_category_name
      FROM CATEGORY c
      JOIN LOCATION_CATEGORY lc ON lc.Category_ID = c.Category_ID
     WHERE lc.Location_ID = p_LocationID
       AND lc.Is_Primary_Category = 'Yes'
     LIMIT 1;

    RETURN COALESCE(v_category_name, 'Uncategorized');
END$$

CREATE FUNCTION GetBuildingLocationCount(p_BuildingID INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*)
      INTO v_count
      FROM LOCATION
     WHERE Building_ID = p_BuildingID;

    RETURN v_count;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS BeforeOperatingHoursInsert;
DROP TRIGGER IF EXISTS BeforeCorrectionRequestInsert;

DELIMITER $$

CREATE TRIGGER BeforeOperatingHoursInsert
BEFORE INSERT ON OPERATING_HOURS
FOR EACH ROW
BEGIN
    IF NEW.Is_Closed_All_Day = 'No' THEN
        IF NEW.Opening_Time IS NULL
           OR NEW.Closing_Time IS NULL
           OR NEW.Opening_Time >= NEW.Closing_Time THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid time range: Opening must be before Closing.';
        END IF;
    ELSE
        SET NEW.Opening_Time = NULL;
        SET NEW.Closing_Time = NULL;
    END IF;
END$$

CREATE TRIGGER BeforeCorrectionRequestInsert
BEFORE INSERT ON CORRECTION_REQUEST
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM `USER`
         WHERE User_ID = NEW.User_ID
           AND Account_Status = 'Active'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only active accounts can submit correction requests.';
    END IF;
END$$

DELIMITER ;


DROP PROCEDURE IF EXISTS AddAdminLogEntry;
DROP PROCEDURE IF EXISTS ResolveCorrectionRequest;

DELIMITER $$

CREATE PROCEDURE AddAdminLogEntry(
    IN p_AdminID INT,
    IN p_Action VARCHAR(100),
    IN p_TargetType VARCHAR(50),
    IN p_TargetID INT,
    IN p_Notes TEXT
)
BEGIN
    DECLARE v_role VARCHAR(20) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Role
      INTO v_role
      FROM `USER`
     WHERE User_ID = p_AdminID
       AND Account_Status = 'Active'
     FOR UPDATE;

    IF v_role IS NULL OR v_role <> 'Admin' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an active Admin can add an admin log entry.';
    END IF;

    INSERT INTO ADMIN_LOG
        (Admin_User_ID, Action_Type, Action_Date, Target_Type, Target_ID, Notes)
    VALUES
        (p_AdminID, p_Action, NOW(), p_TargetType, p_TargetID, p_Notes);

    COMMIT;
END$$

CREATE PROCEDURE ResolveCorrectionRequest(
    IN p_RequestID INT,
    IN p_AdminID INT,
    IN p_Status VARCHAR(10)
)
BEGIN
    DECLARE v_role VARCHAR(20) DEFAULT NULL;
    DECLARE v_current_status VARCHAR(20) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_Status IS NULL OR p_Status NOT IN ('Approved','Rejected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Resolution status must be Approved or Rejected.';
    END IF;

    SELECT Role
      INTO v_role
      FROM `USER`
     WHERE User_ID = p_AdminID
       AND Account_Status = 'Active'
     FOR UPDATE;

    IF v_role IS NULL OR v_role <> 'Admin' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an active Admin can resolve correction requests.';
    END IF;

    SELECT Status
      INTO v_current_status
      FROM CORRECTION_REQUEST
     WHERE Request_ID = p_RequestID
     FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Correction request does not exist.';
    END IF;

    IF v_current_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Pending requests can be resolved.';
    DROP PROCEDURE IF EXISTS ResolveCorrectionRequest;

DELIMITER $$

CREATE PROCEDURE ResolveCorrectionRequest(
    IN p_RequestID INT,
    IN p_AdminID INT,
    IN p_Status VARCHAR(10)
)
BEGIN
    DECLARE v_role VARCHAR(20) DEFAULT NULL;
    DECLARE v_current_status VARCHAR(20) DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Validate resolution status
    IF p_Status IS NULL OR p_Status NOT IN ('Approved','Rejected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Resolution status must be Approved or Rejected.';
    END IF;

    -- Check whether the user is an active Admin
    SELECT Role
    INTO v_role
    FROM `USER`
    WHERE User_ID = p_AdminID
      AND Account_Status = 'Active'
    FOR UPDATE;

    IF v_role IS NULL OR v_role <> 'Admin' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an active Admin can resolve correction requests.';
    END IF;

    -- Check whether request exists
    SELECT Status
    INTO v_current_status
    FROM CORRECTION_REQUEST
    WHERE Request_ID = p_RequestID
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Correction request does not exist.';
    END IF;

    -- Only Pending requests can be resolved
    IF v_current_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Pending requests can be resolved.';
    END IF;

    -- Update request without Resolved_By
    UPDATE CORRECTION_REQUEST
    SET Status = p_Status,
        Resolution_Date = NOW()
    WHERE Request_ID = p_RequestID;

    -- Record admin activity in ADMIN_LOG
    INSERT INTO ADMIN_LOG
        (Admin_User_ID, Action_Type, Action_Date,
         Target_Type, Target_ID, Notes)
    VALUES
        (p_AdminID, CONCAT('Correction ', p_Status), NOW(),
         'CORRECTION_REQUEST', p_RequestID,
         CONCAT('Request resolved as ', p_Status));

    COMMIT;
END$$

DELIMITER ;


DROP PROCEDURE IF EXISTS GenerateBuildingReport;
DROP PROCEDURE IF EXISTS GenerateUnresolvedRequestReport;

DELIMITER $$

CREATE PROCEDURE GenerateBuildingReport()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(120);

    DECLARE b_cursor CURSOR FOR
        SELECT Building_ID, Building_Name
          FROM BUILDING
         ORDER BY Building_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DROP TEMPORARY TABLE IF EXISTS TempBuildingReport;
    CREATE TEMPORARY TABLE TempBuildingReport (
        Building_ID INT,
        Building_Name VARCHAR(120),
        Location_Count INT
    );

    OPEN b_cursor;

    read_loop: LOOP
        FETCH b_cursor INTO v_id, v_name;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO TempBuildingReport
            (Building_ID, Building_Name, Location_Count)
        VALUES
            (v_id, v_name, GetBuildingLocationCount(v_id));
    END LOOP;

    CLOSE b_cursor;

    SELECT * FROM TempBuildingReport ORDER BY Building_ID;
END$$

CREATE PROCEDURE GenerateUnresolvedRequestReport()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_request_id INT;
    DECLARE v_description TEXT;

    DECLARE r_cursor CURSOR FOR
        SELECT Request_ID, Issue_Description
          FROM CORRECTION_REQUEST
         WHERE Status = 'Pending'
         ORDER BY Date_Submitted;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DROP TEMPORARY TABLE IF EXISTS UnresolvedReport;
    CREATE TEMPORARY TABLE UnresolvedReport (
        Request_ID INT,
        Issue_Description TEXT
    );

    OPEN r_cursor;

    request_loop: LOOP
        FETCH r_cursor INTO v_request_id, v_description;

        IF v_done = 1 THEN
            LEAVE request_loop;
        END IF;

        INSERT INTO UnresolvedReport (Request_ID, Issue_Description)
        VALUES (v_request_id, v_description);
    END LOOP;

    CLOSE r_cursor;

    SELECT * FROM UnresolvedReport ORDER BY Request_ID;
END$$

DELIMITER ;


SHOW TABLES;
SELECT * FROM BUILDING;
SELECT * FROM LOCATION;
SELECT * FROM CATEGORY;
SELECT * FROM LOCATION_CATEGORY;
SELECT * FROM OPERATING_HOURS;
SELECT * FROM STARTING_POINT;
SELECT * FROM ROUTE_ESTIMATE;
SELECT User_ID, Full_Name, Email, Role, Account_Status FROM `USER`;
SELECT * FROM STAFF_LOCATION;
SELECT * FROM CORRECTION_REQUEST;
SELECT * FROM ADMIN_LOG;
SELECT * FROM SEARCH_LOG;

SELECT GetLocationPrimaryCategory(1) AS PrimaryCategory;
SELECT GetBuildingLocationCount(1) AS TotalLocations;

CALL GenerateBuildingReport();
CALL GenerateUnresolvedRequestReport();

CALL AddAdminLogEntry(3, 'Manual directory review', 'BUILDING', 1,
                      'Sample administrative audit entry');
CALL ResolveCorrectionRequest(1, 3, 'Approved');

SELECT * FROM CORRECTION_REQUEST WHERE Request_ID = 1;
SELECT * FROM ADMIN_LOG ORDER BY Log_ID DESC;