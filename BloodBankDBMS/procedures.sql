-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Stored Procedures (6)
-- ============================================================================
-- Prerequisite: Run database.sql and sample_data.sql first
-- ============================================================================

USE blood_bank_db;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. RegisterDonor()
-- Registers a new donor with validation (age >= 18, unique email/phone)
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS RegisterDonor$$
CREATE PROCEDURE RegisterDonor(
    IN  p_first_name       VARCHAR(60),
    IN  p_last_name        VARCHAR(60),
    IN  p_email            VARCHAR(120),
    IN  p_phone            VARCHAR(15),
    IN  p_date_of_birth    DATE,
    IN  p_gender           ENUM('Male','Female','Other'),
    IN  p_blood_type_id    INT,
    IN  p_address          VARCHAR(255),
    IN  p_city             VARCHAR(80),
    IN  p_state            VARCHAR(80),
    IN  p_pincode          VARCHAR(10),
    OUT p_donor_id         INT,
    OUT p_status_message   VARCHAR(255)
)
BEGIN
    DECLARE v_age INT;
    DECLARE v_email_count INT DEFAULT 0;
    DECLARE v_phone_count INT DEFAULT 0;
    DECLARE v_blood_type_count INT DEFAULT 0;

    SET v_age = TIMESTAMPDIFF(YEAR, p_date_of_birth, CURDATE());

    IF v_age < 18 THEN
        SET p_donor_id = NULL;
        SET p_status_message = 'Registration failed: Donor must be at least 18 years old.';
    ELSE
        SELECT COUNT(*) INTO v_email_count FROM Donor WHERE email = p_email;
        SELECT COUNT(*) INTO v_phone_count FROM Donor WHERE phone = p_phone;
        SELECT COUNT(*) INTO v_blood_type_count FROM BloodType WHERE blood_type_id = p_blood_type_id;

        IF v_email_count > 0 THEN
            SET p_donor_id = NULL;
            SET p_status_message = 'Registration failed: Email already registered.';
        ELSEIF v_phone_count > 0 THEN
            SET p_donor_id = NULL;
            SET p_status_message = 'Registration failed: Phone number already registered.';
        ELSEIF v_blood_type_count = 0 THEN
            SET p_donor_id = NULL;
            SET p_status_message = 'Registration failed: Invalid blood type.';
        ELSE
            INSERT INTO Donor (
                first_name, last_name, email, phone, date_of_birth, gender,
                blood_type_id, address, city, state, pincode, registration_date
            ) VALUES (
                p_first_name, p_last_name, p_email, p_phone, p_date_of_birth, p_gender,
                p_blood_type_id, p_address, p_city, p_state, p_pincode, CURDATE()
            );

            SET p_donor_id = LAST_INSERT_ID();
            SET p_status_message = CONCAT('Donor registered successfully. Donor ID: ', p_donor_id);

            INSERT INTO `Notification` (donor_id, message, notification_type)
            VALUES (p_donor_id,
                    CONCAT('Welcome ', p_first_name, '! Your donor registration is complete.'),
                    'General');
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 2. ScheduleAppointment()
-- Schedules donation appointment with eligibility and duplicate checks
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS ScheduleAppointment$$
CREATE PROCEDURE ScheduleAppointment(
    IN  p_donor_id         INT,
    IN  p_blood_bank_id    INT,
    IN  p_appointment_date DATE,
    IN  p_appointment_time TIME,
    IN  p_notes            VARCHAR(255),
    OUT p_appointment_id   INT,
    OUT p_status_message   VARCHAR(255)
)
BEGIN
    DECLARE v_donor_active INT DEFAULT 0;
    DECLARE v_bank_active INT DEFAULT 0;
    DECLARE v_last_donation DATE;
    DECLARE v_next_eligible DATE;
    DECLARE v_duplicate_count INT DEFAULT 0;

    SELECT is_active INTO v_donor_active FROM Donor WHERE donor_id = p_donor_id;
    SELECT is_active INTO v_bank_active FROM BloodBank WHERE blood_bank_id = p_blood_bank_id;

    IF v_donor_active IS NULL OR v_donor_active = 0 THEN
        SET p_appointment_id = NULL;
        SET p_status_message = 'Scheduling failed: Donor not found or inactive.';
    ELSEIF v_bank_active IS NULL OR v_bank_active = 0 THEN
        SET p_appointment_id = NULL;
        SET p_status_message = 'Scheduling failed: Blood bank not found or inactive.';
    ELSEIF p_appointment_date < CURDATE() THEN
        SET p_appointment_id = NULL;
        SET p_status_message = 'Scheduling failed: Appointment date cannot be in the past.';
    ELSE
        SELECT last_donation_date INTO v_last_donation FROM Donor WHERE donor_id = p_donor_id;

        IF v_last_donation IS NOT NULL THEN
            SET v_next_eligible = DATE_ADD(v_last_donation, INTERVAL 90 DAY);
            IF p_appointment_date < v_next_eligible THEN
                SET p_appointment_id = NULL;
                SET p_status_message = CONCAT('Scheduling failed: Donor eligible after ', v_next_eligible, '.');
            END IF;
        END IF;

        IF p_appointment_id IS NULL AND p_status_message IS NULL THEN
            SELECT COUNT(*) INTO v_duplicate_count
            FROM Appointment
            WHERE donor_id = p_donor_id
              AND appointment_date = p_appointment_date
              AND appointment_time = p_appointment_time
              AND status = 'Scheduled';

            IF v_duplicate_count > 0 THEN
                SET p_appointment_id = NULL;
                SET p_status_message = 'Scheduling failed: Duplicate appointment exists for this date and time.';
            ELSE
                INSERT INTO Appointment (donor_id, blood_bank_id, appointment_date, appointment_time, notes)
                VALUES (p_donor_id, p_blood_bank_id, p_appointment_date, p_appointment_time, p_notes);

                SET p_appointment_id = LAST_INSERT_ID();
                SET p_status_message = CONCAT('Appointment scheduled. Appointment ID: ', p_appointment_id);

                INSERT INTO `Notification` (donor_id, message, notification_type)
                VALUES (p_donor_id,
                        CONCAT('Appointment confirmed for ', p_appointment_date, ' at ', p_appointment_time, '.'),
                        'Appointment');
            END IF;
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 3. RecordDonation()
-- Records a blood donation and updates donor / appointment status
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS RecordDonation$$
CREATE PROCEDURE RecordDonation(
    IN  p_donor_id         INT,
    IN  p_blood_bank_id    INT,
    IN  p_appointment_id   INT,
    IN  p_donation_date    DATE,
    IN  p_units_donated    INT,
    IN  p_hemoglobin       DECIMAL(4,1),
    IN  p_blood_pressure   VARCHAR(20),
    IN  p_remarks          VARCHAR(255),
    OUT p_donation_id      INT,
    OUT p_status_message   VARCHAR(255)
)
BEGIN
    DECLARE v_donation_status ENUM('Accepted','Rejected','Deferred') DEFAULT 'Accepted';

    IF p_hemoglobin < 12.5 THEN
        SET v_donation_status = 'Deferred';
        SET p_units_donated = 0;
    END IF;

    IF v_donation_status = 'Deferred' THEN
        INSERT INTO Donation (
            donor_id, blood_bank_id, appointment_id, donation_date,
            units_donated, hemoglobin_level, blood_pressure, donation_status, remarks
        ) VALUES (
            p_donor_id, p_blood_bank_id, p_appointment_id, p_donation_date,
            1, p_hemoglobin, p_blood_pressure, v_donation_status, p_remarks
        );
        SET p_donation_id = LAST_INSERT_ID();
        SET p_status_message = 'Donation deferred due to low hemoglobin level.';
    ELSE
        INSERT INTO Donation (
            donor_id, blood_bank_id, appointment_id, donation_date,
            units_donated, hemoglobin_level, blood_pressure, donation_status, remarks
        ) VALUES (
            p_donor_id, p_blood_bank_id, p_appointment_id, p_donation_date,
            p_units_donated, p_hemoglobin, p_blood_pressure, v_donation_status, p_remarks
        );

        SET p_donation_id = LAST_INSERT_ID();

        UPDATE Donor
        SET last_donation_date = p_donation_date
        WHERE donor_id = p_donor_id;

        IF p_appointment_id IS NOT NULL THEN
            UPDATE Appointment SET status = 'Completed' WHERE appointment_id = p_appointment_id;
        END IF;

        SET p_status_message = CONCAT('Donation recorded successfully. Donation ID: ', p_donation_id);

        INSERT INTO `Notification` (donor_id, message, notification_type)
        VALUES (p_donor_id,
                CONCAT('Thank you for donating on ', p_donation_date, '. Next eligible date: ',
                       DATE_ADD(p_donation_date, INTERVAL 90 DAY), '.'),
                'Donation');
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 4. RequestBlood()
-- Creates an emergency blood request from a hospital
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS RequestBlood$$
CREATE PROCEDURE RequestBlood(
    IN  p_patient_id       INT,
    IN  p_hospital_id      INT,
    IN  p_blood_type_id    INT,
    IN  p_units_requested  INT,
    IN  p_urgency_level    ENUM('Critical','High','Medium'),
    IN  p_required_by_date DATE,
    IN  p_reason           VARCHAR(255),
    OUT p_request_id       INT,
    OUT p_status_message   VARCHAR(255)
)
BEGIN
    DECLARE v_patient_exists INT DEFAULT 0;
    DECLARE v_hospital_active INT DEFAULT 0;

    SELECT COUNT(*) INTO v_patient_exists
    FROM Patient WHERE patient_id = p_patient_id AND is_active = 1;

    SELECT is_active INTO v_hospital_active FROM Hospital WHERE hospital_id = p_hospital_id;

    IF v_patient_exists = 0 THEN
        SET p_request_id = NULL;
        SET p_status_message = 'Request failed: Patient not found or inactive.';
    ELSEIF v_hospital_active IS NULL OR v_hospital_active = 0 THEN
        SET p_request_id = NULL;
        SET p_status_message = 'Request failed: Hospital not found or inactive.';
    ELSEIF p_units_requested <= 0 THEN
        SET p_request_id = NULL;
        SET p_status_message = 'Request failed: Units requested must be greater than zero.';
    ELSEIF p_required_by_date < CURDATE() THEN
        SET p_request_id = NULL;
        SET p_status_message = 'Request failed: Required-by date cannot be in the past.';
    ELSE
        INSERT INTO EmergencyRequest (
            patient_id, hospital_id, blood_type_id, units_requested,
            urgency_level, required_by_date, reason
        ) VALUES (
            p_patient_id, p_hospital_id, p_blood_type_id, p_units_requested,
            p_urgency_level, p_required_by_date, p_reason
        );

        SET p_request_id = LAST_INSERT_ID();
        SET p_status_message = CONCAT('Emergency request created. Request ID: ', p_request_id);

        INSERT INTO `Notification` (hospital_id, message, notification_type)
        VALUES (p_hospital_id,
                CONCAT('Emergency request #', p_request_id, ' submitted. Urgency: ', p_urgency_level, '.'),
                'Emergency');

        INSERT INTO `Notification` (is_admin, message, notification_type)
        VALUES (1,
                CONCAT('New emergency request #', p_request_id, ' - ', p_urgency_level, ' priority.'),
                'Emergency');
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 5. AllocateBlood()
-- Allocates blood units from inventory to fulfill emergency requests
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS AllocateBlood$$
CREATE PROCEDURE AllocateBlood(
    IN  p_request_id       INT,
    IN  p_blood_bank_id    INT,
    IN  p_units_to_allocate INT,
    IN  p_allocated_by     VARCHAR(100),
    IN  p_remarks          VARCHAR(255),
    OUT p_allocation_id    INT,
    OUT p_status_message   VARCHAR(255)
)
BEGIN
    DECLARE v_blood_type_id INT;
    DECLARE v_units_requested INT;
    DECLARE v_units_already_allocated INT DEFAULT 0;
    DECLARE v_units_available INT DEFAULT 0;
    DECLARE v_request_status VARCHAR(30);
    DECLARE v_new_total_allocated INT;

    SELECT blood_type_id, units_requested, status
    INTO v_blood_type_id, v_units_requested, v_request_status
    FROM EmergencyRequest
    WHERE request_id = p_request_id;

    IF v_blood_type_id IS NULL THEN
        SET p_allocation_id = NULL;
        SET p_status_message = 'Allocation failed: Emergency request not found.';
    ELSEIF v_request_status IN ('Fulfilled', 'Cancelled') THEN
        SET p_allocation_id = NULL;
        SET p_status_message = CONCAT('Allocation failed: Request is already ', v_request_status, '.');
    ELSE
        SELECT COALESCE(SUM(units_allocated), 0) INTO v_units_already_allocated
        FROM BloodAllocation WHERE request_id = p_request_id;

        IF (v_units_already_allocated + p_units_to_allocate) > v_units_requested THEN
            SET p_allocation_id = NULL;
            SET p_status_message = CONCAT('Allocation failed: Exceeds requested units (',
                v_units_requested - v_units_already_allocated, ' remaining).');
        ELSE
            SELECT COALESCE(units_available, 0) INTO v_units_available
            FROM BloodInventory
            WHERE blood_bank_id = p_blood_bank_id AND blood_type_id = v_blood_type_id;

            IF v_units_available < p_units_to_allocate THEN
                SET p_allocation_id = NULL;
                SET p_status_message = CONCAT('Allocation failed: Insufficient stock. Available: ',
                    v_units_available, ' units.');
            ELSE
                INSERT INTO BloodAllocation (
                    request_id, blood_bank_id, blood_type_id,
                    units_allocated, allocated_by, remarks
                ) VALUES (
                    p_request_id, p_blood_bank_id, v_blood_type_id,
                    p_units_to_allocate, p_allocated_by, p_remarks
                );

                SET p_allocation_id = LAST_INSERT_ID();
                SET v_new_total_allocated = v_units_already_allocated + p_units_to_allocate;

                IF v_new_total_allocated >= v_units_requested THEN
                    UPDATE EmergencyRequest SET status = 'Fulfilled' WHERE request_id = p_request_id;
                    SET p_status_message = CONCAT('Allocation complete. Request #', p_request_id, ' fulfilled.');
                ELSE
                    UPDATE EmergencyRequest SET status = 'Partially_Fulfilled' WHERE request_id = p_request_id;
                    SET p_status_message = CONCAT('Partial allocation. ', v_units_requested - v_new_total_allocated,
                        ' units still needed.');
                END IF;

                INSERT INTO `Notification` (hospital_id, message, notification_type)
                SELECT hospital_id,
                       CONCAT(p_units_to_allocate, ' unit(s) allocated for request #', p_request_id, '.'),
                       'Emergency'
                FROM EmergencyRequest WHERE request_id = p_request_id;
            END IF;
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 6. GenerateInventoryReport()
-- Generates a summary inventory report for a blood bank (or all banks)
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS GenerateInventoryReport$$
CREATE PROCEDURE GenerateInventoryReport(
    IN p_blood_bank_id INT  -- Pass NULL for all blood banks
)
BEGIN
    SELECT
        bb.blood_bank_id,
        bb.bank_name,
        bb.city,
        bt.type_code AS blood_group,
        bi.units_available,
        bi.minimum_threshold,
        bi.expiry_date,
        CASE
            WHEN bi.units_available = 0 THEN 'OUT OF STOCK'
            WHEN bi.units_available < bi.minimum_threshold THEN 'LOW STOCK'
            WHEN bi.expiry_date <= DATE_ADD(CURDATE(), INTERVAL 7 DAY) THEN 'EXPIRING SOON'
            ELSE 'ADEQUATE'
        END AS stock_status,
        bi.last_updated
    FROM BloodInventory bi
    INNER JOIN BloodBank bb ON bi.blood_bank_id = bb.blood_bank_id
    INNER JOIN BloodType bt ON bi.blood_type_id = bt.blood_type_id
    WHERE p_blood_bank_id IS NULL OR bi.blood_bank_id = p_blood_bank_id
    ORDER BY bb.bank_name, bt.type_code;
END$$

DELIMITER ;

-- ============================================================================
-- Example usage:
-- CALL RegisterDonor('Test','User','test@email.com','9999900001','2000-01-01',
--      'Male',7,'Addr','Delhi','Delhi','110001',@id,@msg); SELECT @id,@msg;
-- CALL GenerateInventoryReport(NULL);
-- ============================================================================
