-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Triggers (4)
-- ============================================================================
-- Prerequisite: Run database.sql, sample_data.sql, and functions.sql first
-- Note: Run AFTER sample data to avoid double-counting on existing donations.
--       For fresh install, run triggers before inserting donations OR
--       re-run sample_data after triggers are created.
-- ============================================================================

USE blood_bank_db;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- Trigger 1: Automatically increase inventory after a successful donation
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_donation_increase_inventory$$
CREATE TRIGGER trg_after_donation_increase_inventory
AFTER INSERT ON Donation
FOR EACH ROW
BEGIN
    DECLARE v_blood_type_id INT;
    DECLARE v_inventory_exists INT DEFAULT 0;

    IF NEW.donation_status = 'Accepted' THEN
        SELECT blood_type_id INTO v_blood_type_id
        FROM Donor WHERE donor_id = NEW.donor_id;

        SELECT COUNT(*) INTO v_inventory_exists
        FROM BloodInventory
        WHERE blood_bank_id = NEW.blood_bank_id
          AND blood_type_id = v_blood_type_id;

        IF v_inventory_exists > 0 THEN
            UPDATE BloodInventory
            SET units_available = units_available + NEW.units_donated,
                last_updated = CURRENT_TIMESTAMP
            WHERE blood_bank_id = NEW.blood_bank_id
              AND blood_type_id = v_blood_type_id;
        ELSE
            INSERT INTO BloodInventory (
                blood_bank_id, blood_type_id, units_available,
                expiry_date, minimum_threshold
            ) VALUES (
                NEW.blood_bank_id, v_blood_type_id, NEW.units_donated,
                DATE_ADD(NEW.donation_date, INTERVAL 42 DAY), 5
            );
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 2: Automatically decrease inventory after blood allocation
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_allocation_decrease_inventory$$
CREATE TRIGGER trg_after_allocation_decrease_inventory
AFTER INSERT ON BloodAllocation
FOR EACH ROW
BEGIN
    DECLARE v_current_units INT;

    SELECT units_available INTO v_current_units
    FROM BloodInventory
    WHERE blood_bank_id = NEW.blood_bank_id
      AND blood_type_id = NEW.blood_type_id
    FOR UPDATE;

    IF v_current_units IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot allocate: No inventory record exists for this blood bank and type.';
    ELSEIF v_current_units < NEW.units_allocated THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot allocate: Insufficient blood units in inventory.';
    ELSE
        UPDATE BloodInventory
        SET units_available = units_available - NEW.units_allocated,
            last_updated = CURRENT_TIMESTAMP
        WHERE blood_bank_id = NEW.blood_bank_id
          AND blood_type_id = NEW.blood_type_id;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 3: Prevent duplicate appointments for same donor, date, and time
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_before_appointment_prevent_duplicate$$
CREATE TRIGGER trg_before_appointment_prevent_duplicate
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    DECLARE v_duplicate_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_duplicate_count
    FROM Appointment
    WHERE donor_id = NEW.donor_id
      AND appointment_date = NEW.appointment_date
      AND appointment_time = NEW.appointment_time
      AND status = 'Scheduled';

    IF v_duplicate_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Duplicate appointment: Donor already has a scheduled appointment at this date and time.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 4: Create low-stock notification when inventory drops below threshold
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_after_inventory_low_stock_notification$$
CREATE TRIGGER trg_after_inventory_low_stock_notification
AFTER UPDATE ON BloodInventory
FOR EACH ROW
BEGIN
  IF NEW.units_available < NEW.minimum_threshold
     AND OLD.units_available >= OLD.minimum_threshold THEN
        INSERT INTO `Notification` (blood_bank_id, message, notification_type)
        VALUES (
            NEW.blood_bank_id,
            CONCAT('LOW STOCK ALERT: Blood type ID ', NEW.blood_type_id,
                   ' has ', NEW.units_available, ' units (threshold: ', NEW.minimum_threshold, ').'),
            'Inventory'
        );
    END IF;
END$$

DELIMITER ;

-- ============================================================================
-- End of triggers.sql
-- ============================================================================
