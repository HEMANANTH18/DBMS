-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Sample Data (10+ records per major table)
-- ============================================================================
-- Prerequisite: Run database.sql first
-- ============================================================================

USE blood_bank_db;

-- Disable safe updates for bulk insert session
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- BloodType (8 standard blood groups)
-- ----------------------------------------------------------------------------
INSERT INTO BloodType (type_code, description) VALUES
('A+',  'A Positive - Can donate to A+, AB+'),
('A-',  'A Negative - Can donate to A+, A-, AB+, AB-'),
('B+',  'B Positive - Can donate to B+, AB+'),
('B-',  'B Negative - Can donate to B+, B-, AB+, AB-'),
('AB+', 'AB Positive - Universal plasma donor'),
('AB-', 'AB Negative - Rare blood type'),
('O+',  'O Positive - Most common blood type'),
('O-',  'O Negative - Universal red cell donor');

-- ----------------------------------------------------------------------------
-- Hospital (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO Hospital (hospital_name, address, city, state, pincode, phone, email, license_number) VALUES
('All India Institute of Medical Sciences', 'Ansari Nagar', 'New Delhi', 'Delhi', '110029', '01126588500', 'contact@aiims.edu', 'HOS-DL-001'),
('Safdarjung Hospital', 'Ring Road', 'New Delhi', 'Delhi', '110029', '01126707400', 'info@safdarjung.gov.in', 'HOS-DL-002'),
('King George Hospital', 'Maharanipeta', 'Visakhapatnam', 'Andhra Pradesh', '530002', '08912566601', 'kgh@vizag.gov.in', 'HOS-AP-001'),
('Government Medical College', 'Medical College Road', 'Thiruvananthapuram', 'Kerala', '695011', '04712524200', 'gmc.tvm@kerala.gov.in', 'HOS-KL-001'),
('Rajiv Gandhi Government General Hospital', 'Evr Periyar Salai', 'Chennai', 'Tamil Nadu', '600003', '04425305000', 'rgggh@tn.gov.in', 'HOS-TN-001'),
('Seth GS Medical College', 'Parel', 'Mumbai', 'Maharashtra', '400012', '02224136000', 'kem@mumbai.gov.in', 'HOS-MH-001'),
('Nizams Institute of Medical Sciences', 'Punjagutta', 'Hyderabad', 'Telangana', '500082', '04023489000', 'nims@telangana.gov.in', 'HOS-TS-001'),
('Bangalore Medical College', 'KR Road', 'Bengaluru', 'Karnataka', '560002', '08026700500', 'bmc@karnataka.gov.in', 'HOS-KA-001'),
('SMS Medical College', 'JLN Marg', 'Jaipur', 'Rajasthan', '302004', '01412562500', 'sms@rajasthan.gov.in', 'HOS-RJ-001'),
('Calcutta Medical College', 'College Street', 'Kolkata', 'West Bengal', '700073', '03322145678', 'cmc@wb.gov.in', 'HOS-WB-001'),
('Government Medical College', 'Sector 32', 'Chandigarh', 'Chandigarh', '160030', '01722664000', 'gmch@chd.gov.in', 'HOS-CH-001'),
('Government Medical College', 'Nagpur', 'Nagpur', 'Maharashtra', '440003', '07122740000', 'gmcnagpur@mh.gov.in', 'HOS-MH-002');

-- ----------------------------------------------------------------------------
-- BloodBank (10 records)
-- ----------------------------------------------------------------------------
INSERT INTO BloodBank (bank_name, address, city, state, pincode, phone, email, license_number, storage_capacity) VALUES
('National Blood Transfusion Council - Delhi', 'Safdarjung Enclave', 'New Delhi', 'Delhi', '110029', '01126190789', 'nbtc.delhi@gov.in', 'BB-DL-001', 5000),
('Red Cross Blood Bank Mumbai', 'Haji Ali', 'Mumbai', 'Maharashtra', '400026', '02224937734', 'rcbb.mumbai@redcross.in', 'BB-MH-001', 3500),
('Chennai Central Blood Bank', 'Egmore', 'Chennai', 'Tamil Nadu', '600008', '04428191501', 'ccbb@tn.gov.in', 'BB-TN-001', 2800),
('Hyderabad State Blood Bank', 'Koti', 'Hyderabad', 'Telangana', '500095', '04024605678', 'hsbb@telangana.gov.in', 'BB-TS-001', 3200),
('Bengaluru Government Blood Bank', 'Victoria Hospital', 'Bengaluru', 'Karnataka', '560002', '08026700123', 'bgbb@karnataka.gov.in', 'BB-KA-001', 4000),
('Kolkata Regional Blood Centre', 'Park Street', 'Kolkata', 'West Bengal', '700016', '03322295555', 'krbc@wb.gov.in', 'BB-WB-001', 2500),
('Jaipur District Blood Bank', 'Sanganeri Gate', 'Jaipur', 'Rajasthan', '302003', '01412567890', 'jdbb@rajasthan.gov.in', 'BB-RJ-001', 1800),
('Thiruvananthapuram Blood Centre', 'Medical College Campus', 'Thiruvananthapuram', 'Kerala', '695011', '04712524250', 'tbc@kerala.gov.in', 'BB-KL-001', 2200),
('Visakhapatnam Blood Bank', 'KGH Campus', 'Visakhapatnam', 'Andhra Pradesh', '530002', '08912566700', 'vbb@ap.gov.in', 'BB-AP-001', 1500),
('Chandigarh UT Blood Bank', 'Sector 16', 'Chandigarh', 'Chandigarh', '160016', '01722781234', 'utbb@chd.gov.in', 'BB-CH-001', 2000);

-- ----------------------------------------------------------------------------
-- Donor (15 records)
-- ----------------------------------------------------------------------------
INSERT INTO Donor (first_name, last_name, email, phone, date_of_birth, gender, blood_type_id, address, city, state, pincode, registration_date, last_donation_date) VALUES
('Rahul',    'Sharma',    'rahul.sharma@email.com',    '9876501001', '1995-03-15', 'Male',   7, '12 MG Road',           'New Delhi',        'Delhi',          '110001', '2023-01-10', '2025-11-20'),
('Priya',    'Verma',     'priya.verma@email.com',     '9876501002', '1998-07-22', 'Female', 1, '45 Park Street',       'Kolkata',          'West Bengal',    '700016', '2023-02-14', '2025-10-05'),
('Amit',     'Patel',     'amit.patel@email.com',      '9876501003', '1992-11-08', 'Male',   3, '78 FC Road',           'Pune',             'Maharashtra',    '411004', '2022-06-20', '2025-09-15'),
('Sneha',    'Reddy',     'sneha.reddy@email.com',     '9876501004', '1996-01-30', 'Female', 7, '23 Banjara Hills',     'Hyderabad',        'Telangana',      '500034', '2023-04-05', NULL),
('Vikram',   'Singh',     'vikram.singh@email.com',    '9876501005', '1990-05-18', 'Male',   8, '56 Civil Lines',       'Jaipur',           'Rajasthan',      '302006', '2021-08-12', '2025-12-01'),
('Ananya',   'Iyer',      'ananya.iyer@email.com',     '9876501006', '1999-09-25', 'Female', 2, '89 Anna Salai',        'Chennai',          'Tamil Nadu',     '600002', '2024-01-20', '2025-08-22'),
('Karan',    'Mehta',     'karan.mehta@email.com',     '9876501007', '1994-12-03', 'Male',   5, '34 Marine Drive',       'Mumbai',           'Maharashtra',    '400020', '2023-03-18', '2025-07-10'),
('Divya',    'Nair',      'divya.nair@email.com',      '9876501008', '1997-04-11', 'Female', 4, '67 MG Road',           'Bengaluru',        'Karnataka',      '560001', '2023-05-22', '2025-06-18'),
('Rohit',    'Gupta',     'rohit.gupta@email.com',     '9876501009', '1991-08-07', 'Male',   1, '90 Sector 17',         'Chandigarh',       'Chandigarh',     '160017', '2022-11-30', '2025-05-25'),
('Meera',    'Joshi',     'meera.joshi@email.com',     '9876501010', '1993-02-28', 'Female', 6, '11 Residency Road',    'Bengaluru',        'Karnataka',      '560025', '2023-07-08', NULL),
('Arjun',    'Menon',     'arjun.menon@email.com',     '9876501011', '1988-10-14', 'Male',   7, '22 Palayam',           'Thiruvananthapuram','Kerala',        '695001', '2020-04-15', '2025-11-28'),
('Kavita',   'Das',       'kavita.das@email.com',      '9876501012', '1996-06-19', 'Female', 3, '33 Salt Lake',         'Kolkata',          'West Bengal',    '700091', '2023-09-01', '2025-04-12'),
('Suresh',   'Kumar',     'suresh.kumar@email.com',    '9876501013', '1989-03-27', 'Male',   8, '44 Dwaraka Nagar',     'Visakhapatnam',    'Andhra Pradesh', '530016', '2021-12-05', '2025-10-30'),
('Lakshmi',  'Pillai',    'lakshmi.pillai@email.com',  '9876501014', '1995-11-02', 'Female', 2, '55 MG Road',           'Chennai',          'Tamil Nadu',     '600034', '2023-10-15', '2025-09-08'),
('Naveen',   'Rao',       'naveen.rao@email.com',    '9876501015', '1992-07-09', 'Male',   4, '66 Jubilee Hills',     'Hyderabad',        'Telangana',      '500033', '2022-02-28', '2025-03-20');

-- ----------------------------------------------------------------------------
-- Patient (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO Patient (first_name, last_name, phone, blood_type_id, hospital_id, admission_date, medical_condition) VALUES
('Rajesh',   'Malhotra',  '9123401001', 7, 1,  '2026-03-01', 'Road accident - severe blood loss'),
('Sunita',   'Devi',      '9123401002', 1, 2,  '2026-03-02', 'Post-operative anemia'),
('Mohammed', 'Ali',       '9123401003', 8, 3,  '2026-03-03', 'Emergency surgery - universal donor needed'),
('Lakshmi',  'Rao',       '9123401004', 3, 4,  '2026-03-04', 'Childbirth complications'),
('Thomas',   'Mathew',    '9123401005', 5, 5,  '2026-03-05', 'Cancer treatment - chemotherapy'),
('Fatima',   'Khan',      '9123401006', 2, 6,  '2026-03-06', 'Thalassemia - regular transfusion'),
('Ganesh',   'Pillai',    '9123401007', 7, 7,  '2026-03-07', 'Dengue hemorrhagic fever'),
('Pooja',    'Shah',      '9123401008', 4, 8,  '2026-03-08', 'Accident trauma'),
('Harish',   'Chandra',   '9123401009', 6, 9,  '2026-03-09', 'Rare blood disorder'),
('Anjali',   'Bose',      '9123401010', 1, 10, '2026-03-10', 'Liver transplant preparation'),
('Ramesh',   'Yadav',     '9123401011', 8, 11, '2026-03-11', 'Emergency C-section'),
('Deepa',    'Krishnan',  '9123401012', 3, 12, '2026-03-12', 'Sickle cell crisis');

-- ----------------------------------------------------------------------------
-- Appointment (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO Appointment (donor_id, blood_bank_id, appointment_date, appointment_time, status, notes) VALUES
(1,  1, '2026-04-10', '09:00:00', 'Scheduled',  'First appointment of the day'),
(2,  6, '2026-04-10', '10:30:00', 'Scheduled',  NULL),
(3,  2, '2026-04-11', '11:00:00', 'Scheduled',  'Repeat donor'),
(4,  4, '2026-04-12', '09:30:00', 'Scheduled',  'First-time donor'),
(5,  7, '2026-04-13', '14:00:00', 'Scheduled',  NULL),
(6,  3, '2026-02-15', '10:00:00', 'Completed',  'Donation completed successfully'),
(7,  2, '2026-01-20', '11:30:00', 'Completed',  NULL),
(8,  5, '2026-02-28', '09:00:00', 'Completed',  NULL),
(9,  10,'2026-03-05', '15:00:00', 'Cancelled',  'Donor unavailable'),
(10, 5, '2026-04-15', '10:00:00', 'Scheduled',  NULL),
(11, 8, '2026-02-20', '08:30:00', 'Completed',  NULL),
(12, 6, '2026-03-01', '13:00:00', 'No-Show',    'Donor did not arrive');

-- ----------------------------------------------------------------------------
-- Donation (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO Donation (donor_id, blood_bank_id, appointment_id, donation_date, units_donated, hemoglobin_level, blood_pressure, donation_status, remarks) VALUES
(1,  1, NULL, '2025-11-20', 1, 14.2, '120/80', 'Accepted', 'Healthy donor'),
(2,  6, NULL, '2025-10-05', 1, 13.8, '118/76', 'Accepted', NULL),
(3,  2, NULL, '2025-09-15', 1, 15.1, '122/82', 'Accepted', NULL),
(5,  7, NULL, '2025-12-01', 1, 14.5, '125/85', 'Accepted', 'O- rare donor'),
(6,  3, 6,    '2026-02-15', 1, 13.5, '115/75', 'Accepted', NULL),
(7,  2, 7,    '2026-01-20', 1, 14.0, '120/78', 'Accepted', NULL),
(8,  5, 8,    '2026-02-28', 1, 13.9, '118/80', 'Accepted', NULL),
(11, 8, 11,   '2026-02-20', 1, 14.8, '122/80', 'Accepted', NULL),
(12, 6, NULL, '2025-04-12', 1, 12.5, '110/70', 'Accepted', NULL),
(13, 9, NULL, '2025-10-30', 1, 15.0, '128/84', 'Accepted', 'Universal donor'),
(14, 3, NULL, '2025-09-08', 1, 13.2, '116/74', 'Accepted', NULL),
(15, 4, NULL, '2025-03-20', 1, 11.8, '108/68', 'Deferred',   'Low hemoglobin - deferred');

-- ----------------------------------------------------------------------------
-- BloodInventory (10 blood banks x 8 blood types = 80 records, showing subset pattern)
-- Full inventory for first 10 banks with varied stock levels
-- ----------------------------------------------------------------------------
INSERT INTO BloodInventory (blood_bank_id, blood_type_id, units_available, expiry_date, minimum_threshold) VALUES
-- Bank 1 (Delhi)
(1,1,25,'2026-05-15',10),(1,2,8,'2026-05-10',5),(1,3,18,'2026-05-12',10),(1,4,6,'2026-05-08',5),
(1,5,12,'2026-05-14',5),(1,6,3,'2026-05-06',3),(1,7,45,'2026-05-20',15),(1,8,4,'2026-05-05',5),
-- Bank 2 (Mumbai)
(2,1,30,'2026-05-18',10),(2,2,12,'2026-05-16',5),(2,3,22,'2026-05-17',10),(2,4,9,'2026-05-14',5),
(2,5,15,'2026-05-19',5),(2,6,5,'2026-05-12',3),(2,7,50,'2026-05-22',15),(2,8,7,'2026-05-11',5),
-- Bank 3 (Chennai)
(3,1,20,'2026-05-13',10),(3,2,6,'2026-05-09',5),(3,3,15,'2026-05-11',10),(3,4,4,'2026-05-07',5),
(3,5,10,'2026-05-12',5),(3,6,2,'2026-05-04',3),(3,7,35,'2026-05-18',15),(3,8,3,'2026-05-03',5),
-- Bank 4 (Hyderabad)
(4,1,18,'2026-05-14',10),(4,2,7,'2026-05-10',5),(4,3,16,'2026-05-12',10),(4,4,5,'2026-05-08',5),
(4,5,11,'2026-05-13',5),(4,6,4,'2026-05-06',3),(4,7,38,'2026-05-19',15),(4,8,5,'2026-05-05',5),
-- Bank 5 (Bengaluru)
(5,1,28,'2026-05-16',10),(5,2,10,'2026-05-14',5),(5,3,20,'2026-05-15',10),(5,4,8,'2026-05-12',5),
(5,5,14,'2026-05-17',5),(5,6,4,'2026-05-10',3),(5,7,42,'2026-05-20',15),(5,8,6,'2026-05-09',5),
-- Bank 6 (Kolkata)
(6,1,15,'2026-05-11',10),(6,2,5,'2026-05-07',5),(6,3,12,'2026-05-09',10),(6,4,3,'2026-05-05',5),
(6,5,8,'2026-05-10',5),(6,6,2,'2026-05-03',3),(6,7,30,'2026-05-16',15),(6,8,2,'2026-05-02',5),
-- Bank 7 (Jaipur)
(7,1,12,'2026-05-10',10),(7,2,4,'2026-05-06',5),(7,3,10,'2026-05-08',10),(7,4,3,'2026-05-04',5),
(7,5,6,'2026-05-09',5),(7,6,1,'2026-05-02',3),(7,7,22,'2026-05-14',15),(7,8,2,'2026-05-01',5),
-- Bank 8 (Thiruvananthapuram)
(8,1,14,'2026-05-12',10),(8,2,5,'2026-05-08',5),(8,3,11,'2026-05-10',10),(8,4,4,'2026-05-06',5),
(8,5,7,'2026-05-11',5),(8,6,2,'2026-05-04',3),(8,7,25,'2026-05-15',15),(8,8,3,'2026-05-03',5),
-- Bank 9 (Visakhapatnam)
(9,1,10,'2026-05-09',10),(9,2,3,'2026-05-05',5),(9,3,8,'2026-05-07',10),(9,4,2,'2026-05-03',5),
(9,5,5,'2026-05-08',5),(9,6,1,'2026-05-02',3),(9,7,18,'2026-05-12',15),(9,8,1,'2026-05-01',5),
-- Bank 10 (Chandigarh)
(10,1,16,'2026-05-13',10),(10,2,6,'2026-05-09',5),(10,3,14,'2026-05-11',10),(10,4,4,'2026-05-07',5),
(10,5,9,'2026-05-12',5),(10,6,2,'2026-05-05',3),(10,7,28,'2026-05-17',15),(10,8,3,'2026-05-04',5);

-- ----------------------------------------------------------------------------
-- EmergencyRequest (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO EmergencyRequest (patient_id, hospital_id, blood_type_id, units_requested, urgency_level, request_date, required_by_date, status, reason) VALUES
(1,  1,  7, 4, 'Critical', '2026-03-15 08:30:00', '2026-03-15', 'Pending',              'Road accident - immediate transfusion needed'),
(2,  2,  1, 2, 'High',     '2026-03-15 10:00:00', '2026-03-16', 'Partially_Fulfilled',  'Post-surgery blood requirement'),
(3,  3,  8, 3, 'Critical', '2026-03-14 22:15:00', '2026-03-15', 'Fulfilled',            'Emergency surgery - O- required'),
(4,  4,  3, 2, 'High',     '2026-03-16 07:00:00', '2026-03-16', 'Pending',              'Childbirth hemorrhage'),
(5,  5,  5, 3, 'Medium',   '2026-03-16 11:30:00', '2026-03-18', 'Pending',              'Chemotherapy support'),
(6,  6,  2, 4, 'Critical', '2026-03-15 14:00:00', '2026-03-15', 'Partially_Fulfilled',  'Thalassemia crisis'),
(7,  7,  7, 2, 'High',     '2026-03-17 09:00:00', '2026-03-17', 'Pending',              'Dengue platelet and blood support'),
(8,  8,  4, 2, 'High',     '2026-03-17 15:30:00', '2026-03-18', 'Pending',              'Trauma case'),
(9,  9,  6, 1, 'Critical', '2026-03-14 18:00:00', '2026-03-15', 'Fulfilled',            'Rare AB- blood needed'),
(10, 10, 1, 3, 'Medium',   '2026-03-18 08:00:00', '2026-03-20', 'Pending',              'Pre-transplant preparation'),
(11, 11, 8, 2, 'Critical', '2026-03-15 20:00:00', '2026-03-16', 'Pending',              'Emergency C-section'),
(12, 12, 3, 2, 'High',     '2026-03-19 10:00:00', '2026-03-19', 'Cancelled',            'Patient condition stabilized');

-- ----------------------------------------------------------------------------
-- BloodAllocation (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO BloodAllocation (request_id, blood_bank_id, blood_type_id, units_allocated, allocation_date, allocated_by, remarks) VALUES
(3, 9,  8, 3, '2026-03-14 23:00:00', 'Dr. Reddy',    'Fulfilled from Visakhapatnam bank'),
(9, 5,  6, 1, '2026-03-14 19:30:00', 'Dr. Krishnan', 'Rare blood type allocation'),
(2, 1,  1, 1, '2026-03-15 11:00:00', 'Dr. Gupta',    'Partial fulfillment - 1 of 2 units'),
(6, 2,  2, 2, '2026-03-15 15:30:00', 'Dr. Mehta',    'Partial fulfillment for thalassemia'),
(3, 1,  8, 1, '2026-03-15 00:30:00', 'Dr. Reddy',    'Additional unit from Delhi'),
(1, 1,  7, 2, '2026-03-15 09:00:00', 'Dr. Sharma',   'Initial allocation for accident case'),
(4, 8,  3, 1, '2026-03-16 08:00:00', 'Dr. Nair',     'Awaiting additional units'),
(7, 4,  7, 1, '2026-03-17 10:00:00', 'Dr. Rao',      'First unit allocated'),
(5, 3,  5, 1, '2026-03-16 13:00:00', 'Dr. Iyer',     'Chemotherapy support initiated'),
(10,6,  1, 1, '2026-03-18 09:30:00', 'Dr. Das',      'Pre-transplant first unit'),
(11,7,  8, 1, '2026-03-16 07:00:00', 'Dr. Singh',    'Emergency C-section support'),
(8, 5,  4, 1, '2026-03-17 16:00:00', 'Dr. Pillai',   'Trauma case initial unit');

-- ----------------------------------------------------------------------------
-- Notification (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO `Notification` (donor_id, hospital_id, blood_bank_id, is_admin, message, notification_type, is_read) VALUES
(1,  NULL, NULL, 0, 'Your appointment is scheduled for 2026-04-10 at 09:00 AM at Delhi Blood Bank.', 'Appointment', 0),
(4,  NULL, NULL, 0, 'Welcome! Your first donation appointment is confirmed.', 'Appointment', 0),
(NULL, 1,  NULL, 0, 'Emergency blood request #1 is pending allocation.', 'Emergency', 0),
(NULL, NULL, 1,  0, 'Low stock alert: O- blood units below threshold.', 'Inventory', 1),
(6,  NULL, NULL, 0, 'Thank you for your donation on 2026-02-15. You can donate again after 2026-05-16.', 'Donation', 1),
(NULL, 3,  NULL, 0, 'Request #3 has been fully fulfilled.', 'Emergency', 1),
(NULL, NULL, NULL, 1, 'Monthly inventory report is ready for review.', 'General', 0),
(NULL, NULL, 6,  0, 'Critical: AB- stock at 2 units. Immediate replenishment needed.', 'Inventory', 0),
(10, NULL, NULL, 0, 'Reminder: You are eligible to donate blood. Schedule an appointment today!', 'General', 0),
(NULL, 6,  NULL, 0, 'Partial fulfillment: 2 of 4 units allocated for request #6.', 'Emergency', 0),
(NULL, NULL, 3,  0, 'Scheduled maintenance on inventory system this weekend.', 'General', 1),
(12, NULL, NULL, 0, 'Your appointment on 2026-03-01 was marked as No-Show.', 'Appointment', 1);

-- ----------------------------------------------------------------------------
-- Feedback (12 records)
-- ----------------------------------------------------------------------------
INSERT INTO Feedback (donor_id, patient_id, hospital_id, rating, comments, feedback_date) VALUES
(1,  NULL, NULL, 5, 'Excellent staff and clean facility. Very smooth donation process.', '2025-11-21'),
(2,  NULL, NULL, 4, 'Good experience, but waiting time was slightly long.', '2025-10-06'),
(6,  NULL, NULL, 5, 'Very professional team at Chennai blood bank.', '2026-02-16'),
(NULL, 3,  NULL, 5, 'Life-saving service. Blood was delivered within 2 hours.', '2026-03-15'),
(NULL, NULL, 1,  4, 'Coordination with blood bank was efficient.', '2026-03-16'),
(7,  NULL, NULL, 3, 'Parking was difficult, otherwise good service.', '2026-01-21'),
(NULL, 6,  NULL, 4, 'Partial fulfillment caused delay but staff was helpful.', '2026-03-16'),
(11, NULL, NULL, 5, 'Best blood donation experience I have had.', '2026-02-21'),
(NULL, NULL, 5,  5, 'Outstanding emergency response for our cancer patient.', '2026-03-17'),
(8,  NULL, NULL, 4, 'Comfortable donation chairs and friendly nurses.', '2026-02-28'),
(NULL, 9,  NULL, 5, 'Rare blood type found quickly. Grateful to the system.', '2026-03-15'),
(NULL, NULL, 10, 3, 'Documentation process could be faster.', '2026-03-18');

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- End of sample_data.sql
-- ============================================================================
