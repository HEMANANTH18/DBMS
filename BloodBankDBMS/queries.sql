-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- SQL Queries (30 Useful Queries)
-- ============================================================================
-- Prerequisite: Run database.sql and sample_data.sql first
-- ============================================================================

USE blood_bank_db;

-- ============================================================================
-- BASIC SELECT QUERIES
-- ============================================================================

-- Query 1: List all blood groups
SELECT blood_type_id, type_code, description
FROM BloodType
ORDER BY type_code;

-- Query 2: Display all active blood banks
SELECT blood_bank_id, bank_name, city, state, phone, storage_capacity
FROM BloodBank
WHERE is_active = 1;

-- Query 3: List all registered donors with their blood group
SELECT d.donor_id,
       CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
       bt.type_code AS blood_group,
       d.city,
       d.registration_date
FROM Donor d
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE d.is_active = 1;

-- ============================================================================
-- WHERE CONDITIONS
-- ============================================================================

-- Query 4: Find all critical emergency requests
SELECT request_id, patient_id, hospital_id, units_requested, request_date, status
FROM EmergencyRequest
WHERE urgency_level = 'Critical'
  AND status IN ('Pending', 'Partially_Fulfilled');

-- Query 5: Donors from Delhi who are O+ blood type
SELECT d.donor_id, CONCAT(d.first_name, ' ', d.last_name) AS name, d.phone
FROM Donor d
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE d.city = 'New Delhi' AND bt.type_code = 'O+';

-- Query 6: Appointments scheduled for a specific date
SELECT a.appointment_id, CONCAT(d.first_name, ' ', d.last_name) AS donor,
       bb.bank_name, a.appointment_time, a.status
FROM Appointment a
INNER JOIN Donor d ON a.donor_id = d.donor_id
INNER JOIN BloodBank bb ON a.blood_bank_id = bb.blood_bank_id
WHERE a.appointment_date = '2026-04-10'
  AND a.status = 'Scheduled';

-- ============================================================================
-- ORDER BY
-- ============================================================================

-- Query 7: Hospitals sorted by city and name
SELECT hospital_id, hospital_name, city, state
FROM Hospital
WHERE is_active = 1
ORDER BY state ASC, city ASC, hospital_name ASC;

-- Query 8: Most recent emergency requests first
SELECT request_id, urgency_level, request_date, status, reason
FROM EmergencyRequest
ORDER BY request_date DESC
LIMIT 10;

-- ============================================================================
-- GROUP BY AND AGGREGATE FUNCTIONS
-- ============================================================================

-- Query 9: Blood availability by blood group (nationwide total)
SELECT bt.type_code AS blood_group,
       SUM(bi.units_available) AS total_units,
       COUNT(DISTINCT bi.blood_bank_id) AS banks_with_stock
FROM BloodInventory bi
INNER JOIN BloodType bt ON bi.blood_type_id = bt.blood_type_id
GROUP BY bt.type_code
ORDER BY total_units DESC;

-- Query 10: Number of donors per blood group
SELECT bt.type_code AS blood_group,
       COUNT(d.donor_id) AS donor_count
FROM BloodType bt
LEFT JOIN Donor d ON bt.blood_type_id = d.blood_type_id AND d.is_active = 1
GROUP BY bt.type_code
ORDER BY donor_count DESC;

-- Query 11: Total donations per blood bank
SELECT bb.bank_name,
       COUNT(dn.donation_id) AS total_donations,
       SUM(dn.units_donated) AS total_units_collected
FROM BloodBank bb
LEFT JOIN Donation dn ON bb.blood_bank_id = dn.blood_bank_id
                         AND dn.donation_status = 'Accepted'
GROUP BY bb.blood_bank_id, bb.bank_name
ORDER BY total_units_collected DESC;

-- ============================================================================
-- HAVING CLAUSE
-- ============================================================================

-- Query 12: Blood banks with more than 100 total units in stock
SELECT bb.bank_name,
       SUM(bi.units_available) AS total_stock
FROM BloodBank bb
INNER JOIN BloodInventory bi ON bb.blood_bank_id = bi.blood_bank_id
GROUP BY bb.blood_bank_id, bb.bank_name
HAVING SUM(bi.units_available) > 100
ORDER BY total_stock DESC;

-- Query 13: Donors who have donated more than once
SELECT CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
       bt.type_code AS blood_group,
       COUNT(dn.donation_id) AS donation_count
FROM Donor d
INNER JOIN Donation dn ON d.donor_id = dn.donor_id
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE dn.donation_status = 'Accepted'
GROUP BY d.donor_id, d.first_name, d.last_name, bt.type_code
HAVING COUNT(dn.donation_id) > 1;

-- ============================================================================
-- INNER JOIN
-- ============================================================================

-- Query 14: Patient details with hospital and required blood group
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
       h.hospital_name,
       bt.type_code AS blood_needed,
       p.admission_date,
       p.medical_condition
FROM Patient p
INNER JOIN Hospital h ON p.hospital_id = h.hospital_id
INNER JOIN BloodType bt ON p.blood_type_id = bt.blood_type_id
WHERE p.is_active = 1;

-- Query 15: Blood allocations with request and bank details
SELECT ba.allocation_id,
       er.request_id,
       h.hospital_name,
       bb.bank_name,
       bt.type_code AS blood_group,
       ba.units_allocated,
       ba.allocation_date
FROM BloodAllocation ba
INNER JOIN EmergencyRequest er ON ba.request_id = er.request_id
INNER JOIN Hospital h ON er.hospital_id = h.hospital_id
INNER JOIN BloodBank bb ON ba.blood_bank_id = bb.blood_bank_id
INNER JOIN BloodType bt ON ba.blood_type_id = bt.blood_type_id;

-- ============================================================================
-- LEFT JOIN
-- ============================================================================

-- Query 16: All hospitals with their emergency request count (including zero)
SELECT h.hospital_name,
       h.city,
       COUNT(er.request_id) AS total_requests
FROM Hospital h
LEFT JOIN EmergencyRequest er ON h.hospital_id = er.hospital_id
GROUP BY h.hospital_id, h.hospital_name, h.city
ORDER BY total_requests DESC;

-- Query 17: All donors with their donation count (including never-donated)
SELECT CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
       bt.type_code AS blood_group,
       COUNT(dn.donation_id) AS donations
FROM Donor d
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
LEFT JOIN Donation dn ON d.donor_id = dn.donor_id AND dn.donation_status = 'Accepted'
WHERE d.is_active = 1
GROUP BY d.donor_id, d.first_name, d.last_name, bt.type_code;

-- ============================================================================
-- NESTED QUERIES (SUBQUERIES)
-- ============================================================================

-- Query 18: Donors who have never donated
SELECT donor_id, CONCAT(first_name, ' ', last_name) AS donor_name, email
FROM Donor
WHERE donor_id NOT IN (
    SELECT DISTINCT donor_id FROM Donation WHERE donation_status = 'Accepted'
);

-- Query 19: Blood banks with above-average total inventory
SELECT bb.bank_name, SUM(bi.units_available) AS total_units
FROM BloodBank bb
INNER JOIN BloodInventory bi ON bb.blood_bank_id = bi.blood_bank_id
GROUP BY bb.blood_bank_id, bb.bank_name
HAVING SUM(bi.units_available) > (
    SELECT AVG(bank_total) FROM (
        SELECT SUM(units_available) AS bank_total
        FROM BloodInventory
        GROUP BY blood_bank_id
    ) AS avg_calc
);

-- Query 20: Hospitals with pending critical requests
SELECT hospital_name, city
FROM Hospital
WHERE hospital_id IN (
    SELECT hospital_id FROM EmergencyRequest
    WHERE urgency_level = 'Critical'
      AND status IN ('Pending', 'Partially_Fulfilled')
);

-- ============================================================================
-- EXISTS
-- ============================================================================

-- Query 21: Donors who have at least one scheduled appointment
SELECT d.donor_id, CONCAT(d.first_name, ' ', d.last_name) AS donor_name
FROM Donor d
WHERE EXISTS (
    SELECT 1 FROM Appointment a
    WHERE a.donor_id = d.donor_id AND a.status = 'Scheduled'
);

-- Query 22: Blood types that have low stock in any bank
SELECT DISTINCT bt.type_code
FROM BloodType bt
WHERE EXISTS (
    SELECT 1 FROM BloodInventory bi
    WHERE bi.blood_type_id = bt.blood_type_id
      AND bi.units_available < bi.minimum_threshold
);

-- ============================================================================
-- REPORTING QUERIES
-- ============================================================================

-- Query 23: Top 5 donors by total accepted donations
SELECT CONCAT(d.first_name, ' ', d.last_name) AS donor_name,
       bt.type_code AS blood_group,
       SUM(dn.units_donated) AS total_units_donated
FROM Donor d
INNER JOIN Donation dn ON d.donor_id = dn.donor_id
INNER JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE dn.donation_status = 'Accepted'
GROUP BY d.donor_id, d.first_name, d.last_name, bt.type_code
ORDER BY total_units_donated DESC
LIMIT 5;

-- Query 24: Hospital-wise blood request summary
SELECT h.hospital_name,
       h.city,
       COUNT(er.request_id) AS total_requests,
       SUM(er.units_requested) AS units_requested,
       SUM(CASE WHEN er.status = 'Fulfilled' THEN 1 ELSE 0 END) AS fulfilled_count,
       SUM(CASE WHEN er.status = 'Pending' THEN 1 ELSE 0 END) AS pending_count
FROM Hospital h
LEFT JOIN EmergencyRequest er ON h.hospital_id = er.hospital_id
GROUP BY h.hospital_id, h.hospital_name, h.city
ORDER BY total_requests DESC;

-- Query 25: Monthly donation statistics
SELECT DATE_FORMAT(donation_date, '%Y-%m') AS donation_month,
       COUNT(donation_id) AS donation_count,
       SUM(units_donated) AS total_units
FROM Donation
WHERE donation_status = 'Accepted'
GROUP BY DATE_FORMAT(donation_date, '%Y-%m')
ORDER BY donation_month;

-- Query 26: Pending emergency requests with patient and hospital info
SELECT er.request_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       h.hospital_name,
       bt.type_code AS blood_group,
       er.units_requested,
       er.urgency_level,
       er.required_by_date,
       er.status
FROM EmergencyRequest er
INNER JOIN Patient p ON er.patient_id = p.patient_id
INNER JOIN Hospital h ON er.hospital_id = h.hospital_id
INNER JOIN BloodType bt ON er.blood_type_id = bt.blood_type_id
WHERE er.status IN ('Pending', 'Partially_Fulfilled')
ORDER BY FIELD(er.urgency_level, 'Critical', 'High', 'Medium'), er.required_by_date;

-- Query 27: Average feedback rating by entity type
SELECT 'Donor Feedback' AS feedback_source,
       ROUND(AVG(rating), 2) AS avg_rating,
       COUNT(*) AS feedback_count
FROM Feedback WHERE donor_id IS NOT NULL
UNION ALL
SELECT 'Patient Feedback', ROUND(AVG(rating), 2), COUNT(*)
FROM Feedback WHERE patient_id IS NOT NULL
UNION ALL
SELECT 'Hospital Feedback', ROUND(AVG(rating), 2), COUNT(*)
FROM Feedback WHERE hospital_id IS NOT NULL;

-- Query 28: Low stock inventory report
SELECT bb.bank_name, bt.type_code, bi.units_available, bi.minimum_threshold
FROM BloodInventory bi
INNER JOIN BloodBank bb ON bi.blood_bank_id = bb.blood_bank_id
INNER JOIN BloodType bt ON bi.blood_type_id = bt.blood_type_id
WHERE bi.units_available < bi.minimum_threshold
ORDER BY bi.units_available ASC;

-- ============================================================================
-- UPDATE QUERIES
-- ============================================================================

-- Query 29: Mark all read notifications for a donor as read
-- (Demonstration - uses donor_id = 1)
UPDATE `Notification`
SET is_read = 1
WHERE donor_id = 1
  AND is_read = 0;

-- Query 30: Cancel overdue scheduled appointments
UPDATE Appointment
SET status = 'Cancelled',
    notes = CONCAT(COALESCE(notes, ''), ' Auto-cancelled: past date')
WHERE status = 'Scheduled'
  AND appointment_date < CURDATE();

-- ============================================================================
-- BONUS: DELETE EXAMPLE (demonstration of safe delete with condition)
-- ============================================================================

-- Delete test notifications older than 1 year (if any exist)
-- DELETE FROM Notification
-- WHERE notification_type = 'General'
--   AND is_read = 1
--   AND created_at < DATE_SUB(NOW(), INTERVAL 1 YEAR);

-- ============================================================================
-- End of queries.sql
-- ============================================================================
