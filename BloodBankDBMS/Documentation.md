# Government Blood Bank & Emergency Blood Request Management System
## Complete Project Documentation

---

## Abstract

This project presents a comprehensive **Database Management System (DBMS)** for a Government Blood Bank & Emergency Blood Request Management System. The system manages the complete lifecycle of blood banking operations — from donor registration and appointment scheduling to blood donation, inventory management, emergency requests, and blood allocation. Built using **MySQL 8.0**, the database comprises **12 normalized tables** in Third Normal Form (3NF), along with stored procedures, functions, triggers, views, and transaction management. The project demonstrates core DBMS concepts including relational modeling, normalization, referential integrity, and advanced SQL programming suitable for a third-year Computer Science Engineering semester project.

---

## 1. Introduction

Blood transfusion is a critical component of modern healthcare. Government blood banks serve as the backbone of national blood supply networks, coordinating between voluntary donors, storage facilities, and hospitals during both routine and emergency situations.

Every day, hospitals across India require timely access to safe blood units for surgeries, trauma cases, childbirth complications, and chronic conditions such as thalassemia. Manual paper-based systems are prone to errors, delays, and inventory mismatches — especially during emergencies when every minute counts.

This project addresses these challenges by designing a centralized relational database that models the real-world workflow of a government blood bank system, enabling efficient data management, automated inventory tracking, and rapid emergency response coordination.

---

## 2. Problem Statement

The existing manual blood bank management process suffers from several limitations:

1. **Donor records** are maintained in registers, making search and eligibility tracking difficult
2. **Appointment scheduling** lacks conflict detection, leading to duplicate bookings
3. **Blood inventory** is updated manually, causing discrepancies between actual and recorded stock
4. **Emergency requests** from hospitals face delays due to poor coordination between banks
5. **No automated alerts** for low stock or donor eligibility reminders
6. **Reporting** requires manual compilation, consuming significant administrative time

There is a need for a structured database system that ensures data consistency, supports concurrent operations, automates inventory management, and provides real-time reporting capabilities.

---

## 3. Existing System

The conventional blood bank management approach relies on:

- **Paper registers** for donor enrollment and donation logs
- **Spreadsheets** for inventory tracking across blood groups
- **Telephone/fax communication** for emergency blood requests between hospitals and blood banks
- **Manual eligibility checks** for the 90-day donation gap rule
- **No centralized database** linking donors, hospitals, blood banks, and patients

### Limitations of Existing System

| Limitation | Impact |
|-----------|--------|
| Paper-based records | Data loss, difficult retrieval |
| No real-time inventory | Stock-outs during emergencies |
| Manual duplicate checking | Scheduling conflicts |
| No audit trail | Accountability issues |
| Slow reporting | Delayed decision-making |

---

## 4. Proposed System

The proposed system is a **relational database-centric solution** that models all entities and relationships in a government blood bank ecosystem. Key features include:

- **Centralized donor registry** with blood type, contact, and donation history
- **Appointment management** with duplicate prevention via triggers
- **Automated inventory updates** when donations are recorded or blood is allocated
- **Emergency request workflow** with urgency levels and partial fulfillment support
- **Notification system** for appointments, emergencies, and low-stock alerts
- **Feedback collection** for service quality improvement
- **Reporting views and queries** for administrators and blood bank officers

The system is implemented entirely in MySQL without a frontend, focusing on database design, SQL programming, and data integrity — appropriate for a DBMS semester project.

---

## 5. Objectives

1. To design an ER model representing donors, hospitals, blood banks, patients, and transactions
2. To normalize the database schema to Third Normal Form (3NF)
3. To implement the schema with appropriate constraints, keys, and indexes
4. To develop stored procedures for core business operations
5. To create functions for reusable calculations (age, eligibility, stock counts)
6. To implement triggers for automated inventory management and data validation
7. To provide views for simplified reporting and analysis
8. To demonstrate transaction management for data consistency
9. To populate the database with realistic sample data for testing and demonstration

---

## 6. Advantages

| Advantage | Description |
|-----------|-------------|
| **Data Integrity** | Foreign keys and CHECK constraints prevent invalid data |
| **Automation** | Triggers update inventory without manual intervention |
| **Consistency** | Transactions ensure all-or-nothing operations |
| **Fast Retrieval** | Indexes optimize query performance |
| **Scalability** | Normalized design supports growth in donors and hospitals |
| **Audit Trail** | Timestamps and status fields track all changes |
| **Emergency Response** | Priority-based request handling with allocation tracking |
| **Reporting** | Pre-built views and 30 analytical queries |

---

## 7. Module Description

### 7.1 Donor Management Module
- Registers new donors with validation (minimum age 18, unique email/phone)
- Tracks blood type, address, and registration date
- Maintains last donation date for eligibility calculation
- Procedure: `RegisterDonor()`

### 7.2 Appointment Scheduling Module
- Schedules donation appointments at specific blood banks
- Validates donor eligibility (90-day gap since last donation)
- Prevents duplicate appointments via trigger
- Procedure: `ScheduleAppointment()`

### 7.3 Blood Donation Module
- Records donation with health screening data (hemoglobin, blood pressure)
- Defers donors with low hemoglobin (< 12.5 g/dL)
- Updates donor's last donation date and appointment status
- Procedure: `RecordDonation()`

### 7.4 Inventory Management Module
- Tracks blood units per bank per blood group
- Maintains expiry dates and minimum thresholds
- Auto-increases stock on donation (trigger)
- Auto-decreases stock on allocation (trigger)
- Low-stock notifications (trigger)
- Procedure: `GenerateInventoryReport()`

### 7.5 Emergency Request Module
- Hospitals submit urgent blood requests for patients
- Supports urgency levels: Critical, High, Medium
- Tracks request status: Pending → Partially Fulfilled → Fulfilled
- Procedure: `RequestBlood()`

### 7.6 Blood Allocation Module
- Allocates blood units from blood banks to fulfill requests
- Validates available stock before allocation
- Supports partial fulfillment from multiple banks
- Procedure: `AllocateBlood()`

### 7.7 Notification Module
- Sends alerts to donors, hospitals, blood banks, and admins
- Categories: Appointment, Donation, Emergency, Inventory, Feedback
- Tracks read/unread status

### 7.8 Feedback Module
- Collects 1–5 star ratings from donors, patients, and hospitals
- Stores optional text comments
- Supports service quality analysis

---

## 8. ER Diagram Explanation

The Entity-Relationship model consists of 12 entities:

- **BloodType** serves as a reference entity, linked to Donor, Patient, BloodInventory, EmergencyRequest, and BloodAllocation
- **Donor** connects to Appointment and Donation, representing the supply chain
- **Patient** and **Hospital** represent the demand side
- **BloodBank** is the central hub for appointments, donations, inventory, and allocations
- **EmergencyRequest** and **BloodAllocation** model the emergency fulfillment workflow
- **Notification** and **Feedback** are cross-cutting supporting entities

See [ER_Diagram.md](ER_Diagram.md) for the complete Mermaid diagram.

---

## 9. Database Design

### 9.1 Tables Overview

| # | Table | Records (Sample) | Purpose |
|---|-------|-----------------|---------|
| 1 | BloodType | 8 | Blood group reference |
| 2 | Hospital | 12 | Hospital registry |
| 3 | BloodBank | 10 | Blood bank registry |
| 4 | Donor | 15 | Donor profiles |
| 5 | Patient | 12 | Patient records |
| 6 | Appointment | 12 | Scheduled visits |
| 7 | Donation | 12 | Donation logs |
| 8 | BloodInventory | 80 | Stock levels (10 banks × 8 types) |
| 9 | EmergencyRequest | 12 | Emergency requests |
| 10 | BloodAllocation | 12 | Allocation records |
| 11 | Notification | 12 | System alerts |
| 12 | Feedback | 12 | Service feedback |

### 9.2 Key Constraints

- **Primary Keys**: AUTO_INCREMENT on all tables
- **Foreign Keys**: Enforce referential integrity with ON UPDATE CASCADE
- **UNIQUE**: Email, phone, license numbers, inventory (bank + type)
- **CHECK**: Rating 1–5, units > 0, hemoglobin range, storage capacity > 0
- **INDEXES**: On city, status, dates, and frequently joined columns

See [Relational_Schema.md](Relational_Schema.md) for complete column definitions.

---

## 10. Normalization (1NF – 3NF)

### 10.1 First Normal Form (1NF)
**Rule:** Eliminate repeating groups; ensure atomic values.

**Application:**
- Each donor has exactly one blood type (stored as `blood_type_id`, not multiple columns like `blood_type_1`, `blood_type_2`)
- Donation units are stored as a single integer, not a list
- All tables have a defined primary key

### 10.2 Second Normal Form (2NF)
**Rule:** Remove partial dependencies (applies to composite keys).

**Application:**
- `BloodInventory` has a composite natural key (blood_bank_id + blood_type_id) but uses surrogate `inventory_id` as PK
- All attributes (units_available, expiry_date, threshold) depend on the full key (bank + type combination)
- No attribute depends on only part of a composite key

### 10.3 Third Normal Form (3NF)
**Rule:** Remove transitive dependencies.

**Application:**
- Hospital details (name, city, address) are stored only in `Hospital` table
- `Patient` stores only `hospital_id` (FK), not hospital name or city
- Blood group code (A+, O-) is stored only in `BloodType`; all other tables reference `blood_type_id`
- Donor city/state are attributes of the donor (where they live), not derived from another non-key attribute

**Example of 3NF benefit:**
Without normalization, storing `blood_group_name` in Donor, Patient, Donation, and Inventory would cause update anomalies. With 3NF, changing "O+" description requires updating only one row in `BloodType`.

---

## 11. SQL Implementation Summary

### Stored Procedures (6)
| Procedure | Purpose |
|-----------|---------|
| RegisterDonor() | Register new donor with validation |
| ScheduleAppointment() | Book donation appointment |
| RecordDonation() | Log donation and update records |
| RequestBlood() | Create emergency blood request |
| AllocateBlood() | Allocate units from inventory |
| GenerateInventoryReport() | Inventory status report |

### Functions (5)
| Function | Returns |
|----------|---------|
| CalculateDonorAge(donor_id) | Donor age in years |
| TotalDonationsByDonor(donor_id) | Total accepted donation units |
| AvailableBloodUnits(bank_id, type_id) | Available stock count |
| NextEligibleDonationDate(donor_id) | Next eligible donation date |
| CountPendingEmergencyRequests() | Count of pending requests (requirement: PendingEmergencyRequests) |

### Triggers (4)
| Trigger | Event | Action |
|---------|-------|--------|
| trg_after_donation_increase_inventory | AFTER INSERT on Donation | Increase inventory |
| trg_after_allocation_decrease_inventory | AFTER INSERT on BloodAllocation | Decrease inventory |
| trg_before_appointment_prevent_duplicate | BEFORE INSERT on Appointment | Block duplicates |
| trg_after_inventory_low_stock_notification | AFTER UPDATE on BloodInventory | Low-stock alert |

### Views (4)
| View | Purpose |
|------|---------|
| AvailableBloodInventory | Current stock with status |
| ActiveDonors | Active donors with eligibility |
| PendingEmergencyRequests | Unfulfilled requests |
| DonationHistory | Complete donation log |

---

## 12. Transaction Management

Transactions ensure atomicity for multi-step operations:

- **COMMIT**: Persist donor registration + appointment booking together
- **ROLLBACK**: Undo failed blood allocation attempt
- **SAVEPOINT**: Partial rollback (e.g., keep donation but undo notification)

See `transactions.sql` for five complete examples.

---

## 13. Testing and Verification

### Sample Verification Queries

```sql
-- Verify referential integrity
SELECT COUNT(*) FROM Donor d
LEFT JOIN BloodType bt ON d.blood_type_id = bt.blood_type_id
WHERE bt.blood_type_id IS NULL;
-- Expected: 0

-- Test inventory report
CALL GenerateInventoryReport(1);

-- Test pending requests view
SELECT * FROM PendingEmergencyRequests;

-- Test function
SELECT donor_id, CalculateDonorAge(donor_id) AS age FROM Donor LIMIT 5;
```

---

## 14. Conclusion

This project successfully demonstrates the design and implementation of a Government Blood Bank & Emergency Blood Request Management System using MySQL 8.0. The 12-table normalized schema captures the complete blood banking workflow with proper referential integrity and business rule enforcement.

Key achievements:
- Complete ER modeling and 3NF normalization
- Automated inventory management through triggers
- Reusable business logic in stored procedures and functions
- Comprehensive reporting through views and 30 SQL queries
- Transaction support for data consistency

The system provides a solid foundation that can be extended with a web or mobile frontend, authentication, and geographic routing for nearest blood bank matching in future work.

---

## References

1. Elmasri, R., & Navathe, S. B. — *Fundamentals of Database Systems*
2. MySQL 8.0 Reference Manual — https://dev.mysql.com/doc/
3. National Blood Transfusion Council (NBTC), India — Guidelines
4. WHO — Blood Donor Selection Guidelines

---

*Project prepared for DBMS Semester Project — Computer Science Engineering, Third Year*
