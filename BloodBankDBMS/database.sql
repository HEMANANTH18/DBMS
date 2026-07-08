-- ============================================================================
-- Government Blood Bank & Emergency Blood Request Management System
-- Database Schema (MySQL 8.0+)
-- ============================================================================
-- Author: DBMS Semester Project
-- Description: Creates database and all normalized tables (3NF)
-- ============================================================================

DROP DATABASE IF EXISTS blood_bank_db;
CREATE DATABASE blood_bank_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE blood_bank_db;

-- ----------------------------------------------------------------------------
-- 1. BloodType (Reference / Lookup Table)
-- ----------------------------------------------------------------------------
CREATE TABLE BloodType (
    blood_type_id   INT             NOT NULL AUTO_INCREMENT,
    type_code       VARCHAR(5)      NOT NULL,
    description     VARCHAR(100)    NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (blood_type_id),
    UNIQUE KEY uq_blood_type_code (type_code)
) ENGINE=InnoDB COMMENT='Master list of blood groups (A+, O-, etc.)';

-- ----------------------------------------------------------------------------
-- 2. Hospital
-- ----------------------------------------------------------------------------
CREATE TABLE Hospital (
    hospital_id     INT             NOT NULL AUTO_INCREMENT,
    hospital_name   VARCHAR(150)    NOT NULL,
    address         VARCHAR(255)    NOT NULL,
    city            VARCHAR(80)     NOT NULL,
    state           VARCHAR(80)     NOT NULL,
    pincode         VARCHAR(10)     NOT NULL,
    phone           VARCHAR(15)     NOT NULL,
    email           VARCHAR(120)    NOT NULL,
    license_number  VARCHAR(50)     NOT NULL,
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (hospital_id),
    UNIQUE KEY uq_hospital_license (license_number),
    UNIQUE KEY uq_hospital_email (email),
    INDEX idx_hospital_city (city),
    INDEX idx_hospital_state (state)
) ENGINE=InnoDB COMMENT='Registered government and private hospitals';

-- ----------------------------------------------------------------------------
-- 3. BloodBank
-- ----------------------------------------------------------------------------
CREATE TABLE BloodBank (
    blood_bank_id   INT             NOT NULL AUTO_INCREMENT,
    bank_name       VARCHAR(150)    NOT NULL,
    address         VARCHAR(255)    NOT NULL,
    city            VARCHAR(80)     NOT NULL,
    state           VARCHAR(80)     NOT NULL,
    pincode         VARCHAR(10)     NOT NULL,
    phone           VARCHAR(15)     NOT NULL,
    email           VARCHAR(120)    NOT NULL,
    license_number  VARCHAR(50)     NOT NULL,
    storage_capacity INT            NOT NULL,
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (blood_bank_id),
    UNIQUE KEY uq_bloodbank_license (license_number),
    UNIQUE KEY uq_bloodbank_email (email),
    INDEX idx_bloodbank_city (city),
    CONSTRAINT chk_bloodbank_capacity CHECK (storage_capacity > 0)
) ENGINE=InnoDB COMMENT='Government-authorized blood banks';

-- ----------------------------------------------------------------------------
-- 4. Donor
-- ----------------------------------------------------------------------------
CREATE TABLE Donor (
    donor_id            INT             NOT NULL AUTO_INCREMENT,
    first_name          VARCHAR(60)     NOT NULL,
    last_name           VARCHAR(60)     NOT NULL,
    email               VARCHAR(120)    NOT NULL,
    phone               VARCHAR(15)     NOT NULL,
    date_of_birth       DATE            NOT NULL,
    gender              ENUM('Male','Female','Other') NOT NULL,
    blood_type_id       INT             NOT NULL,
    address             VARCHAR(255)    NOT NULL,
    city                VARCHAR(80)     NOT NULL,
    state               VARCHAR(80)     NOT NULL,
    pincode             VARCHAR(10)     NOT NULL,
    registration_date   DATE            NOT NULL,
    last_donation_date  DATE            NULL,
    is_active           TINYINT(1)      NOT NULL DEFAULT 1,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (donor_id),
    UNIQUE KEY uq_donor_email (email),
    UNIQUE KEY uq_donor_phone (phone),
    INDEX idx_donor_blood_type (blood_type_id),
    INDEX idx_donor_city (city),
    CONSTRAINT fk_donor_blood_type
        FOREIGN KEY (blood_type_id) REFERENCES BloodType (blood_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Registered voluntary blood donors';

-- ----------------------------------------------------------------------------
-- 5. Patient
-- ----------------------------------------------------------------------------
CREATE TABLE Patient (
    patient_id          INT             NOT NULL AUTO_INCREMENT,
    first_name          VARCHAR(60)     NOT NULL,
    last_name           VARCHAR(60)     NOT NULL,
    phone               VARCHAR(15)     NOT NULL,
    blood_type_id       INT             NOT NULL,
    hospital_id         INT             NOT NULL,
    admission_date      DATE            NOT NULL,
    medical_condition   VARCHAR(255)    NOT NULL,
    is_active           TINYINT(1)      NOT NULL DEFAULT 1,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (patient_id),
    INDEX idx_patient_hospital (hospital_id),
    INDEX idx_patient_blood_type (blood_type_id),
    CONSTRAINT fk_patient_blood_type
        FOREIGN KEY (blood_type_id) REFERENCES BloodType (blood_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_patient_hospital
        FOREIGN KEY (hospital_id) REFERENCES Hospital (hospital_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Patients requiring blood transfusion';

-- ----------------------------------------------------------------------------
-- 6. Appointment
-- ----------------------------------------------------------------------------
CREATE TABLE Appointment (
    appointment_id      INT             NOT NULL AUTO_INCREMENT,
    donor_id            INT             NOT NULL,
    blood_bank_id       INT             NOT NULL,
    appointment_date    DATE            NOT NULL,
    appointment_time    TIME            NOT NULL,
    status              ENUM('Scheduled','Completed','Cancelled','No-Show')
                                        NOT NULL DEFAULT 'Scheduled',
    notes               VARCHAR(255)    NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (appointment_id),
    INDEX idx_appointment_donor (donor_id),
    INDEX idx_appointment_bank_date (blood_bank_id, appointment_date),
    INDEX idx_appointment_status (status),
    CONSTRAINT fk_appointment_donor
        FOREIGN KEY (donor_id) REFERENCES Donor (donor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_bloodbank
        FOREIGN KEY (blood_bank_id) REFERENCES BloodBank (blood_bank_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Donor donation appointment scheduling';

-- ----------------------------------------------------------------------------
-- 7. Donation
-- ----------------------------------------------------------------------------
CREATE TABLE Donation (
    donation_id         INT             NOT NULL AUTO_INCREMENT,
    donor_id            INT             NOT NULL,
    blood_bank_id       INT             NOT NULL,
    appointment_id      INT             NULL,
    donation_date       DATE            NOT NULL,
    units_donated       INT             NOT NULL DEFAULT 1,
    hemoglobin_level    DECIMAL(4,1)    NOT NULL,
    blood_pressure      VARCHAR(20)     NOT NULL,
    donation_status     ENUM('Accepted','Rejected','Deferred')
                                        NOT NULL DEFAULT 'Accepted',
    remarks             VARCHAR(255)    NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (donation_id),
    INDEX idx_donation_donor (donor_id),
    INDEX idx_donation_date (donation_date),
    INDEX idx_donation_bank (blood_bank_id),
    CONSTRAINT fk_donation_donor
        FOREIGN KEY (donor_id) REFERENCES Donor (donor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_donation_bloodbank
        FOREIGN KEY (blood_bank_id) REFERENCES BloodBank (blood_bank_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_donation_appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment (appointment_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_donation_units CHECK (units_donated BETWEEN 1 AND 2),
    CONSTRAINT chk_donation_hemoglobin CHECK (hemoglobin_level BETWEEN 7.0 AND 20.0)
) ENGINE=InnoDB COMMENT='Records of completed blood donations';

-- ----------------------------------------------------------------------------
-- 8. BloodInventory
-- ----------------------------------------------------------------------------
CREATE TABLE BloodInventory (
    inventory_id        INT             NOT NULL AUTO_INCREMENT,
    blood_bank_id       INT             NOT NULL,
    blood_type_id       INT             NOT NULL,
    units_available     INT             NOT NULL DEFAULT 0,
    expiry_date         DATE            NOT NULL,
    minimum_threshold   INT             NOT NULL DEFAULT 5,
    last_updated        TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (inventory_id),
    UNIQUE KEY uq_inventory_bank_type (blood_bank_id, blood_type_id),
    INDEX idx_inventory_expiry (expiry_date),
    INDEX idx_inventory_units (units_available),
    CONSTRAINT fk_inventory_bloodbank
        FOREIGN KEY (blood_bank_id) REFERENCES BloodBank (blood_bank_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_inventory_blood_type
        FOREIGN KEY (blood_type_id) REFERENCES BloodType (blood_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_inventory_units CHECK (units_available >= 0),
    CONSTRAINT chk_inventory_threshold CHECK (minimum_threshold >= 0)
) ENGINE=InnoDB COMMENT='Blood stock levels per bank and blood group';

-- ----------------------------------------------------------------------------
-- 9. EmergencyRequest
-- ----------------------------------------------------------------------------
CREATE TABLE EmergencyRequest (
    request_id          INT             NOT NULL AUTO_INCREMENT,
    patient_id          INT             NOT NULL,
    hospital_id         INT             NOT NULL,
    blood_type_id       INT             NOT NULL,
    units_requested     INT             NOT NULL,
    urgency_level       ENUM('Critical','High','Medium') NOT NULL,
    request_date        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    required_by_date    DATE            NOT NULL,
    status              ENUM('Pending','Partially_Fulfilled','Fulfilled','Cancelled')
                                        NOT NULL DEFAULT 'Pending',
    reason              VARCHAR(255)    NOT NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (request_id),
    INDEX idx_request_status (status),
    INDEX idx_request_urgency (urgency_level),
    INDEX idx_request_hospital (hospital_id),
    INDEX idx_request_date (request_date),
    CONSTRAINT fk_request_patient
        FOREIGN KEY (patient_id) REFERENCES Patient (patient_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_request_hospital
        FOREIGN KEY (hospital_id) REFERENCES Hospital (hospital_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_request_blood_type
        FOREIGN KEY (blood_type_id) REFERENCES BloodType (blood_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_request_units CHECK (units_requested > 0)
) ENGINE=InnoDB COMMENT='Emergency blood requests from hospitals';

-- ----------------------------------------------------------------------------
-- 10. BloodAllocation
-- ----------------------------------------------------------------------------
CREATE TABLE BloodAllocation (
    allocation_id       INT             NOT NULL AUTO_INCREMENT,
    request_id          INT             NOT NULL,
    blood_bank_id       INT             NOT NULL,
    blood_type_id       INT             NOT NULL,
    units_allocated     INT             NOT NULL,
    allocation_date     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    allocated_by        VARCHAR(100)    NOT NULL,
    remarks             VARCHAR(255)    NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (allocation_id),
    INDEX idx_allocation_request (request_id),
    INDEX idx_allocation_bank (blood_bank_id),
    INDEX idx_allocation_date (allocation_date),
    CONSTRAINT fk_allocation_request
        FOREIGN KEY (request_id) REFERENCES EmergencyRequest (request_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_allocation_bloodbank
        FOREIGN KEY (blood_bank_id) REFERENCES BloodBank (blood_bank_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_allocation_blood_type
        FOREIGN KEY (blood_type_id) REFERENCES BloodType (blood_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_allocation_units CHECK (units_allocated > 0)
) ENGINE=InnoDB COMMENT='Blood units allocated against emergency requests';

-- ----------------------------------------------------------------------------
-- 11. Notification
-- Uses nullable FK columns (one recipient per row) instead of polymorphic
-- recipient_id, which MySQL Workbench cannot enforce as a foreign key.
-- ----------------------------------------------------------------------------
CREATE TABLE `Notification` (
    notification_id     INT             NOT NULL AUTO_INCREMENT,
    donor_id            INT             NULL,
    hospital_id         INT             NULL,
    blood_bank_id       INT             NULL,
    is_admin            TINYINT(1)      NOT NULL DEFAULT 0,
    message             TEXT            NOT NULL,
    notification_type   ENUM('Appointment','Donation','Emergency','Inventory','Feedback','General') NOT NULL,
    is_read             TINYINT(1)      NOT NULL DEFAULT 0,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (notification_id),
    INDEX idx_notification_donor (donor_id),
    INDEX idx_notification_hospital (hospital_id),
    INDEX idx_notification_bloodbank (blood_bank_id),
    INDEX idx_notification_read (is_read),
    INDEX idx_notification_type (notification_type),
    CONSTRAINT fk_notification_donor
        FOREIGN KEY (donor_id) REFERENCES Donor (donor_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_notification_hospital
        FOREIGN KEY (hospital_id) REFERENCES Hospital (hospital_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_notification_bloodbank
        FOREIGN KEY (blood_bank_id) REFERENCES BloodBank (blood_bank_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_notification_is_admin
        CHECK (is_admin IN (0, 1)),
    CONSTRAINT chk_notification_recipient
        CHECK (
            (donor_id IS NOT NULL)
            + (hospital_id IS NOT NULL)
            + (blood_bank_id IS NOT NULL)
            + (is_admin = 1) = 1
        )
) ENGINE=InnoDB COMMENT='System notifications for donors, hospitals, and banks';

-- ----------------------------------------------------------------------------
-- 12. Feedback
-- At least one of donor_id, patient_id, or hospital_id must be set (CHECK).
-- FK uses ON DELETE RESTRICT to avoid CHECK conflicts with ON DELETE SET NULL.
-- ----------------------------------------------------------------------------
CREATE TABLE `Feedback` (
    feedback_id         INT             NOT NULL AUTO_INCREMENT,
    donor_id            INT             NULL,
    patient_id          INT             NULL,
    hospital_id         INT             NULL,
    rating              INT             NOT NULL,
    comments            TEXT            NULL,
    feedback_date       DATE            NOT NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (feedback_id),
    INDEX idx_feedback_donor (donor_id),
    INDEX idx_feedback_patient (patient_id),
    INDEX idx_feedback_hospital (hospital_id),
    INDEX idx_feedback_rating (rating),
    INDEX idx_feedback_date (feedback_date),
    CONSTRAINT fk_feedback_donor
        FOREIGN KEY (donor_id) REFERENCES Donor (donor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_patient
        FOREIGN KEY (patient_id) REFERENCES Patient (patient_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_hospital
        FOREIGN KEY (hospital_id) REFERENCES Hospital (hospital_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_feedback_rating
        CHECK (rating >= 1 AND rating <= 5),
    CONSTRAINT chk_feedback_entity
        CHECK (
            (donor_id IS NOT NULL)
            + (patient_id IS NOT NULL)
            + (hospital_id IS NOT NULL) >= 1
        )
) ENGINE=InnoDB COMMENT='Feedback from donors, patients, and hospitals';

-- ============================================================================
-- End of database.sql
-- ============================================================================
