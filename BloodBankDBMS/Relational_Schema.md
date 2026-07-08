# Relational Schema — Government Blood Bank System

## Database Name
`blood_bank_db`

---

## Table Definitions

### 1. BloodType
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| blood_type_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| type_code | VARCHAR(5) | NOT NULL, UNIQUE | e.g., A+, O- |
| description | VARCHAR(100) | NULL | Compatibility notes |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation time |

---

### 2. Hospital
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| hospital_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| hospital_name | VARCHAR(150) | NOT NULL | Official hospital name |
| address | VARCHAR(255) | NOT NULL | Full address |
| city | VARCHAR(80) | NOT NULL | City |
| state | VARCHAR(80) | NOT NULL | State |
| pincode | VARCHAR(10) | NOT NULL | PIN code |
| phone | VARCHAR(15) | NOT NULL | Contact number |
| email | VARCHAR(120) | NOT NULL, UNIQUE | Official email |
| license_number | VARCHAR(50) | NOT NULL, UNIQUE | Govt. license |
| is_active | TINYINT(1) | DEFAULT 1 | Active status |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

**Indexes:** `idx_hospital_city`, `idx_hospital_state`

---

### 3. BloodBank
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| blood_bank_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| bank_name | VARCHAR(150) | NOT NULL | Blood bank name |
| address | VARCHAR(255) | NOT NULL | Full address |
| city | VARCHAR(80) | NOT NULL | City |
| state | VARCHAR(80) | NOT NULL | State |
| pincode | VARCHAR(10) | NOT NULL | PIN code |
| phone | VARCHAR(15) | NOT NULL | Contact number |
| email | VARCHAR(120) | NOT NULL, UNIQUE | Official email |
| license_number | VARCHAR(50) | NOT NULL, UNIQUE | License number |
| storage_capacity | INT | NOT NULL, CHECK > 0 | Max storage units |
| is_active | TINYINT(1) | DEFAULT 1 | Active status |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 4. Donor
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| donor_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| first_name | VARCHAR(60) | NOT NULL | First name |
| last_name | VARCHAR(60) | NOT NULL | Last name |
| email | VARCHAR(120) | NOT NULL, UNIQUE | Email address |
| phone | VARCHAR(15) | NOT NULL, UNIQUE | Phone number |
| date_of_birth | DATE | NOT NULL | Date of birth |
| gender | ENUM | NOT NULL | Male/Female/Other |
| blood_type_id | INT | FK → BloodType | Blood group |
| address | VARCHAR(255) | NOT NULL | Residential address |
| city | VARCHAR(80) | NOT NULL | City |
| state | VARCHAR(80) | NOT NULL | State |
| pincode | VARCHAR(10) | NOT NULL | PIN code |
| registration_date | DATE | NOT NULL | Registration date |
| last_donation_date | DATE | NULL | Last donation date |
| is_active | TINYINT(1) | DEFAULT 1 | Active status |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

**Foreign Key:** `blood_type_id` → `BloodType(blood_type_id)`

---

### 5. Patient
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| patient_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| first_name | VARCHAR(60) | NOT NULL | First name |
| last_name | VARCHAR(60) | NOT NULL | Last name |
| phone | VARCHAR(15) | NOT NULL | Contact number |
| blood_type_id | INT | FK → BloodType | Required blood group |
| hospital_id | INT | FK → Hospital | Admitting hospital |
| admission_date | DATE | NOT NULL | Admission date |
| medical_condition | VARCHAR(255) | NOT NULL | Diagnosis/condition |
| is_active | TINYINT(1) | DEFAULT 1 | Active status |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 6. Appointment
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| appointment_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| donor_id | INT | FK → Donor | Donor |
| blood_bank_id | INT | FK → BloodBank | Blood bank |
| appointment_date | DATE | NOT NULL | Scheduled date |
| appointment_time | TIME | NOT NULL | Scheduled time |
| status | ENUM | DEFAULT 'Scheduled' | Appointment status |
| notes | VARCHAR(255) | NULL | Additional notes |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 7. Donation
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| donation_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| donor_id | INT | FK → Donor | Donor |
| blood_bank_id | INT | FK → BloodBank | Collection center |
| appointment_id | INT | FK → Appointment, NULL | Linked appointment |
| donation_date | DATE | NOT NULL | Date of donation |
| units_donated | INT | CHECK 1-2 | Units collected |
| hemoglobin_level | DECIMAL(4,1) | CHECK 7.0-20.0 | Hb level |
| blood_pressure | VARCHAR(20) | NOT NULL | BP reading |
| donation_status | ENUM | DEFAULT 'Accepted' | Accepted/Rejected/Deferred |
| remarks | VARCHAR(255) | NULL | Notes |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 8. BloodInventory
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| inventory_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| blood_bank_id | INT | FK → BloodBank | Blood bank |
| blood_type_id | INT | FK → BloodType | Blood group |
| units_available | INT | CHECK >= 0 | Current stock |
| expiry_date | DATE | NOT NULL | Nearest expiry |
| minimum_threshold | INT | DEFAULT 5 | Low-stock alert level |
| last_updated | TIMESTAMP | ON UPDATE CURRENT_TIMESTAMP | Last modified |

**Unique:** `(blood_bank_id, blood_type_id)`

---

### 9. EmergencyRequest
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| request_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| patient_id | INT | FK → Patient | Patient |
| hospital_id | INT | FK → Hospital | Requesting hospital |
| blood_type_id | INT | FK → BloodType | Blood group needed |
| units_requested | INT | CHECK > 0 | Units required |
| urgency_level | ENUM | NOT NULL | Critical/High/Medium |
| request_date | DATETIME | DEFAULT NOW | Request timestamp |
| required_by_date | DATE | NOT NULL | Deadline |
| status | ENUM | DEFAULT 'Pending' | Request status |
| reason | VARCHAR(255) | NOT NULL | Clinical reason |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 10. BloodAllocation
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| allocation_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| request_id | INT | FK → EmergencyRequest | Emergency request |
| blood_bank_id | INT | FK → BloodBank | Supplying bank |
| blood_type_id | INT | FK → BloodType | Blood group |
| units_allocated | INT | CHECK > 0 | Units allocated |
| allocation_date | DATETIME | DEFAULT NOW | Allocation timestamp |
| allocated_by | VARCHAR(100) | NOT NULL | Officer/doctor name |
| remarks | VARCHAR(255) | NULL | Notes |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

---

### 11. Notification
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| notification_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| donor_id | INT | FK → Donor, NULL | Donor recipient |
| hospital_id | INT | FK → Hospital, NULL | Hospital recipient |
| blood_bank_id | INT | FK → BloodBank, NULL | Blood bank recipient |
| is_admin | TINYINT(1) | DEFAULT 0, CHECK IN (0,1) | Admin/system notification |
| message | TEXT | NOT NULL | Notification content |
| notification_type | ENUM | NOT NULL | Category |
| is_read | TINYINT(1) | DEFAULT 0 | Read status |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Created time |

**CHECK:** Exactly one recipient per row — one FK set or `is_admin = 1`.

---

### 12. Feedback
| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| feedback_id | INT | PK, AUTO_INCREMENT | Unique identifier |
| donor_id | INT | FK → Donor, NULL | Donor feedback |
| patient_id | INT | FK → Patient, NULL | Patient feedback |
| hospital_id | INT | FK → Hospital, NULL | Hospital feedback |
| rating | INT | CHECK 1–5 | Star rating |
| comments | TEXT | NULL | Written feedback |
| feedback_date | DATE | NOT NULL | Date of feedback |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Record creation |

**CHECK:** At least one of `donor_id`, `patient_id`, or `hospital_id` must be NOT NULL.

**Foreign keys:** `ON DELETE RESTRICT` (avoids CHECK conflict with SET NULL).

---

## Referential Integrity Summary

```
BloodType ← Donor, Patient, BloodInventory, EmergencyRequest, BloodAllocation
Hospital  ← Patient, EmergencyRequest, Feedback
BloodBank ← Appointment, Donation, BloodInventory, BloodAllocation
Donor     ← Appointment, Donation, Feedback
Patient   ← EmergencyRequest, Feedback
Appointment ← Donation
EmergencyRequest ← BloodAllocation
```

---

## Brief Normalization Explanation

### First Normal Form (1NF)
- All attributes are atomic (no repeating groups)
- Each table has a primary key
- Example: Blood groups stored as single values in `BloodType`, not as comma-separated lists in `Donor`

### Second Normal Form (2NF)
- All non-key attributes are fully dependent on the entire primary key
- Example: `BloodInventory` uses surrogate key `inventory_id`; the natural composite key (bank + blood type) is enforced via UNIQUE constraint
- No partial dependencies exist

### Third Normal Form (3NF)
- No transitive dependencies (non-key attributes depend only on the primary key)
- Example: Hospital name and city are stored in `Hospital`, not duplicated in `Patient` or `EmergencyRequest` — only `hospital_id` FK is stored
- Blood group details are in `BloodType`, not repeated across Donor, Patient, and Inventory tables

---

## Cardinality Notation

| Parent | Child | Relationship |
|--------|-------|-------------|
| BloodType (1) | Donor (N) | One type, many donors |
| Donor (1) | Donation (N) | One donor, many donations |
| BloodBank (1) | BloodInventory (N) | One bank, many stock entries |
| EmergencyRequest (1) | BloodAllocation (N) | One request, many allocations |
| Hospital (1) | Patient (N) | One hospital, many patients |
