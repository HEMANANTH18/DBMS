-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Views (4)
-- ============================================================================
-- Prerequisite: Run database.sql and sample_data.sql first
-- ============================================================================

USE blood_bank_db;

-- ----------------------------------------------------------------------------
-- 1. AvailableBloodInventory
-- Shows current blood stock across all banks with status indicators
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW AvailableBloodInventory AS
SELECT
    bb.blood_bank_id,
    bb.bank_name,
    bb.city AS bank_city,
    bt.type_code AS blood_group,
    bi.units_available,
    bi.minimum_threshold,
    bi.expiry_date,
    CASE
        WHEN bi.units_available = 0 THEN 'Out of Stock'
        WHEN bi.units_available < bi.minimum_threshold THEN 'Low Stock'
        ELSE 'Available'
    END AS availability_status,
    bi.last_updated
FROM BloodInventory bi
INNER JOIN BloodBank bb ON bi.blood_bank_id = bb.blood_bank_id
INNER JOIN BloodType bt ON bi.blood_type_id = bt.blood_type_id
WHERE bb.is_active = 1
  AND bi.expiry_date > CURDATE();

-- ----------------------------------------------------------------------------
-- 2. ActiveDonors
-- Lists active donors with age, blood group, and donation summary
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW ActiveDonors AS
SELECT
    d.donor_id,
    CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
    d.email,
    d.phone,
    bt.type_code AS blood_group,
    d.city,
    d.state,
    TIMESTAMPDIFF(YEAR, d.date_of_birth, CURDATE()) AS age,
    d.registration_date,
    d.last_donation_date,
    CASE
        WHEN d.last_donation_date IS NULL THEN 'Never Donated'
        WHEN DATE_ADD(d.last_donation_date, INTERVAL 90 DAY) <= CURDATE() THEN 'Eligible'
        ELSE 'Not Eligible'
    END AS eligibility_status,
    (SELECT COUNT(*) FROM Donation dn
     WHERE dn.donor_id = d.donor_id AND dn.donation_status = 'Accepted') AS total_donations
FROM Donor d
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE d.is_active = 1;

-- ----------------------------------------------------------------------------
-- 3. PendingEmergencyRequests
-- Shows all pending and partially fulfilled emergency requests with details
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW PendingEmergencyRequests AS
SELECT
    er.request_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    h.hospital_name,
    h.city AS hospital_city,
    bt.type_code AS blood_group,
    er.units_requested,
    COALESCE(SUM(ba.units_allocated), 0) AS units_allocated,
    er.units_requested - COALESCE(SUM(ba.units_allocated), 0) AS units_pending,
    er.urgency_level,
    er.request_date,
    er.required_by_date,
    er.status,
    er.reason
FROM EmergencyRequest er
INNER JOIN Patient p ON er.patient_id = p.patient_id
INNER JOIN Hospital h ON er.hospital_id = h.hospital_id
INNER JOIN BloodType bt ON er.blood_type_id = bt.blood_type_id
LEFT JOIN BloodAllocation ba ON er.request_id = ba.request_id
WHERE er.status IN ('Pending', 'Partially_Fulfilled')
GROUP BY
    er.request_id, p.first_name, p.last_name, h.hospital_name, h.city,
    bt.type_code, er.units_requested, er.urgency_level, er.request_date,
    er.required_by_date, er.status, er.reason;

-- ----------------------------------------------------------------------------
-- 4. DonationHistory
-- Complete donation history with donor and blood bank details
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW DonationHistory AS
SELECT
    dn.donation_id,
    CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
    bt.type_code AS blood_group,
    bb.bank_name AS blood_bank,
    bb.city AS bank_city,
    dn.donation_date,
    dn.units_donated,
    dn.hemoglobin_level,
    dn.blood_pressure,
    dn.donation_status,
    a.appointment_id,
    a.status AS appointment_status,
    dn.remarks
FROM Donation dn
INNER JOIN Donor d ON dn.donor_id = d.donor_id
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
INNER JOIN BloodBank bb ON dn.blood_bank_id = bb.blood_bank_id
LEFT JOIN Appointment a ON dn.appointment_id = a.appointment_id
ORDER BY dn.donation_date DESC;

-- ============================================================================
-- Example usage:
-- SELECT * FROM AvailableBloodInventory WHERE availability_status = 'Low Stock';
-- SELECT * FROM ActiveDonors WHERE eligibility_status = 'Eligible';
-- SELECT * FROM PendingEmergencyRequests ORDER BY urgency_level;
-- SELECT * FROM DonationHistory LIMIT 10;
-- ============================================================================
