-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Transaction Examples
-- ============================================================================
-- Demonstrates START TRANSACTION, COMMIT, ROLLBACK, and SAVEPOINT
-- Prerequisite: Run database.sql, sample_data.sql, procedures.sql,
--               functions.sql, and triggers.sql
-- ============================================================================

USE blood_bank_db;

-- ============================================================================
-- EXAMPLE 1: Successful Transaction - Register Donor and Schedule Appointment
-- Uses COMMIT to persist both operations atomically
-- ============================================================================

START TRANSACTION;

CALL RegisterDonor(
    'Transaction', 'TestDonor', 'txn.test@email.com', '9999900099',
    '1999-06-15', 'Male', 7,
    '100 Test Lane', 'New Delhi', 'Delhi', '110001',
    @new_donor_id, @reg_msg
);

SELECT @new_donor_id AS new_donor_id, @reg_msg AS registration_message;

CALL ScheduleAppointment(
    @new_donor_id, 1, '2026-05-01', '10:00:00',
    'Booked via transaction demo',
    @new_appt_id, @appt_msg
);

SELECT @new_appt_id AS new_appointment_id, @appt_msg AS appointment_message;

-- Both operations succeeded - commit the transaction
COMMIT;

SELECT 'Transaction 1 committed successfully.' AS result;


-- ============================================================================
-- EXAMPLE 2: Rollback Transaction - Failed Blood Allocation
-- Demonstrates ROLLBACK when business rules are violated
-- ============================================================================

START TRANSACTION;

-- Attempt to allocate more units than available (will fail in procedure)
CALL AllocateBlood(
    1,          -- request_id
    9,          -- blood_bank_id (Visakhapatnam - low O- stock)
    100,        -- units_to_allocate (exceeds available stock)
    'Dr. Test',
    'Rollback demo',
    @alloc_id, @alloc_msg
);

SELECT @alloc_id AS allocation_id, @alloc_msg AS allocation_message;

-- Allocation failed - rollback any partial changes
ROLLBACK;

SELECT 'Transaction 2 rolled back - no changes persisted.' AS result;


-- ============================================================================
-- EXAMPLE 3: SAVEPOINT - Partial Commit Scenario
-- Record donation and update appointment; rollback only inventory update
-- ============================================================================

START TRANSACTION;

-- Savepoint before donation recording
SAVEPOINT before_donation;

CALL RecordDonation(
    4,              -- donor_id (Sneha Reddy - eligible)
    4,              -- blood_bank_id (Hyderabad)
    NULL,           -- appointment_id
    CURDATE(),      -- donation_date
    1,              -- units
    13.5,           -- hemoglobin
    '118/78',       -- blood pressure
    'Savepoint demo donation',
    @don_id, @don_msg
);

SELECT @don_id AS donation_id, @don_msg AS donation_message;

-- Savepoint after donation, before notification insert
SAVEPOINT after_donation;

INSERT INTO `Notification` (is_admin, message, notification_type)
VALUES (1, 'Savepoint demo notification', 'General');

-- Simulate error detection - rollback only the notification
ROLLBACK TO SAVEPOINT after_donation;

-- Donation remains in transaction; commit it
COMMIT;

SELECT 'Transaction 3: Donation committed, notification rolled back via savepoint.' AS result;


-- ============================================================================
-- EXAMPLE 4: Full Emergency Request Fulfillment Transaction
-- Request blood and allocate in a single atomic unit
-- ============================================================================

START TRANSACTION;

SAVEPOINT sp_start;

-- Step 1: Create emergency request
CALL RequestBlood(
    7,              -- patient_id
    7,              -- hospital_id
    7,              -- blood_type_id (O+)
    2,              -- units_requested
    'High',         -- urgency
    DATE_ADD(CURDATE(), INTERVAL 1 DAY),
    'Transaction demo emergency request',
    @req_id, @req_msg
);

SELECT @req_id AS request_id, @req_msg AS request_message;

SAVEPOINT sp_after_request;

-- Step 2: Allocate blood from nearest bank with stock
CALL AllocateBlood(
    @req_id,
    4,              -- Hyderabad blood bank
    2,              -- units
    'Dr. Transaction',
    'Full fulfillment via transaction',
    @alloc_id2, @alloc_msg2
);

SELECT @alloc_id2 AS allocation_id, @alloc_msg2 AS allocation_message;

-- Verify fulfillment status
SELECT request_id, status, units_requested
FROM EmergencyRequest
WHERE request_id = @req_id;

-- If everything succeeded, commit
COMMIT;

SELECT 'Transaction 4 committed: Request created and blood allocated.' AS result;


-- ============================================================================
-- EXAMPLE 5: Rollback to Savepoint on Validation Failure
-- ============================================================================

START TRANSACTION;

SAVEPOINT sp_inventory_check;

-- Simulate a batch inventory adjustment
UPDATE BloodInventory
SET units_available = units_available - 1
WHERE blood_bank_id = 1 AND blood_type_id = 7;

-- Validation query: check for negative stock before commit
SELECT COUNT(*) AS negative_stock_rows
FROM BloodInventory
WHERE units_available < 0;

-- Roll back to savepoint if validation would fail (demo rollback)
ROLLBACK TO SAVEPOINT sp_inventory_check;

COMMIT;

SELECT 'Transaction 5: SAVEPOINT rollback demonstrated for inventory safety check.' AS result;

-- ============================================================================
-- End of transactions.sql
-- ============================================================================
