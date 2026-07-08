-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- SQL Functions (5)
-- ============================================================================
-- Prerequisite: Run database.sql and sample_data.sql first
-- ============================================================================

USE blood_bank_db;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. CalculateDonorAge()
-- Returns the age of a donor in completed years
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS CalculateDonorAge$$
CREATE FUNCTION CalculateDonorAge(p_donor_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_dob DATE;
    DECLARE v_age INT;

    SELECT date_of_birth INTO v_dob FROM Donor WHERE donor_id = p_donor_id;

    IF v_dob IS NULL THEN
        RETURN NULL;
    END IF;

    SET v_age = TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
    RETURN v_age;
END$$

-- ----------------------------------------------------------------------------
-- 2. TotalDonationsByDonor()
-- Returns total accepted donations for a donor
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS TotalDonationsByDonor$$
CREATE FUNCTION TotalDonationsByDonor(p_donor_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COALESCE(SUM(units_donated), 0) INTO v_total
    FROM Donation
    WHERE donor_id = p_donor_id AND donation_status = 'Accepted';

    RETURN v_total;
END$$

-- ----------------------------------------------------------------------------
-- 3. AvailableBloodUnits()
-- Returns available blood units for a bank and blood type
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS AvailableBloodUnits$$
CREATE FUNCTION AvailableBloodUnits(
    p_blood_bank_id INT,
    p_blood_type_id INT
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_units INT DEFAULT 0;

    SELECT COALESCE(units_available, 0) INTO v_units
    FROM BloodInventory
    WHERE blood_bank_id = p_blood_bank_id
      AND blood_type_id = p_blood_type_id;

    RETURN v_units;
END$$

-- ----------------------------------------------------------------------------
-- 4. NextEligibleDonationDate()
-- Returns the next date a donor can donate (90-day gap per WHO guidelines)
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS NextEligibleDonationDate$$
CREATE FUNCTION NextEligibleDonationDate(p_donor_id INT)
RETURNS DATE
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_last_donation DATE;

    SELECT last_donation_date INTO v_last_donation
    FROM Donor WHERE donor_id = p_donor_id;

    IF v_last_donation IS NULL THEN
        RETURN CURDATE();
    END IF;

    RETURN DATE_ADD(v_last_donation, INTERVAL 90 DAY);
END$$

-- ----------------------------------------------------------------------------
-- 5. PendingEmergencyRequests()  [implemented as CountPendingEmergencyRequests
--    due to MySQL restriction: function names cannot match view names]
-- Returns count of pending emergency blood requests
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS CountPendingEmergencyRequests$$
CREATE FUNCTION CountPendingEmergencyRequests()
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_count
    FROM EmergencyRequest
    WHERE status IN ('Pending', 'Partially_Fulfilled');

    RETURN v_count;
END$$

DELIMITER ;

-- ============================================================================
-- Example usage:
-- SELECT CalculateDonorAge(1);
-- SELECT TotalDonationsByDonor(1);
-- SELECT AvailableBloodUnits(1, 7);
-- SELECT NextEligibleDonationDate(1);
-- SELECT CountPendingEmergencyRequests();
-- ============================================================================
