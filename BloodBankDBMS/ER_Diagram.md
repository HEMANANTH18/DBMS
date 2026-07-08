# ER Diagram — Government Blood Bank System

## Mermaid ER Diagram

```mermaid
erDiagram
    BloodType ||--o{ Donor : "has"
    BloodType ||--o{ Patient : "requires"
    BloodType ||--o{ BloodInventory : "stores"
    BloodType ||--o{ EmergencyRequest : "requests"
    BloodType ||--o{ BloodAllocation : "allocates"

    Hospital ||--o{ Patient : "admits"
    Hospital ||--o{ EmergencyRequest : "submits"
    Hospital ||--o{ Feedback : "provides"
    Hospital ||--o{ Notification : "receives"
    BloodBank ||--o{ Notification : "receives"
    Donor ||--o{ Notification : "receives"

    BloodBank ||--o{ Appointment : "hosts"
    BloodBank ||--o{ Donation : "receives"
    BloodBank ||--o{ BloodInventory : "maintains"
    BloodBank ||--o{ BloodAllocation : "supplies"

    Donor ||--o{ Appointment : "schedules"
    Donor ||--o{ Donation : "donates"
    Donor ||--o{ Feedback : "gives"

    Patient ||--o{ EmergencyRequest : "needs"
    Patient ||--o{ Feedback : "gives"

    Appointment ||--o| Donation : "results_in"

    EmergencyRequest ||--o{ BloodAllocation : "fulfilled_by"

    BloodType {
        int blood_type_id PK
        varchar type_code UK
        varchar description
    }

    Hospital {
        int hospital_id PK
        varchar hospital_name
        varchar city
        varchar license_number UK
    }

    BloodBank {
        int blood_bank_id PK
        varchar bank_name
        varchar city
        int storage_capacity
    }

    Donor {
        int donor_id PK
        varchar first_name
        varchar email UK
        int blood_type_id FK
        date last_donation_date
    }

    Patient {
        int patient_id PK
        int blood_type_id FK
        int hospital_id FK
        varchar medical_condition
    }

    Appointment {
        int appointment_id PK
        int donor_id FK
        int blood_bank_id FK
        date appointment_date
        enum status
    }

    Donation {
        int donation_id PK
        int donor_id FK
        int blood_bank_id FK
        int appointment_id FK
        int units_donated
    }

    BloodInventory {
        int inventory_id PK
        int blood_bank_id FK
        int blood_type_id FK
        int units_available
        int minimum_threshold
    }

    EmergencyRequest {
        int request_id PK
        int patient_id FK
        int hospital_id FK
        int blood_type_id FK
        int units_requested
        enum urgency_level
        enum status
    }

    BloodAllocation {
        int allocation_id PK
        int request_id FK
        int blood_bank_id FK
        int blood_type_id FK
        int units_allocated
    }

    Notification {
        int notification_id PK
        int donor_id FK
        int hospital_id FK
        int blood_bank_id FK
        tinyint is_admin
        text message
        enum notification_type
    }

    Feedback {
        int feedback_id PK
        int donor_id FK
        int patient_id FK
        int hospital_id FK
        int rating
    }
```

---

## Entity Descriptions

### BloodType
Lookup table for the 8 standard blood groups. Eliminates redundancy by storing blood group information once.

### Hospital
Government and authorized hospitals that admit patients and submit emergency blood requests.

### BloodBank
Licensed blood collection and storage centers with defined storage capacity.

### Donor
Registered voluntary blood donors with personal details, blood type, and donation history.

### Patient
Patients admitted to hospitals who may require blood transfusion.

### Appointment
Links a donor to a blood bank for a scheduled donation visit.

### Donation
Records each donation event including health screening results (hemoglobin, blood pressure).

### BloodInventory
Tracks available blood units per blood bank and blood group, with expiry dates and low-stock thresholds.

### EmergencyRequest
Urgent blood requests from hospitals with urgency levels (Critical, High, Medium).

### BloodAllocation
Records blood units allocated from a blood bank to fulfill an emergency request.

### Notification
System-generated alerts sent to exactly one recipient per row: a donor, hospital, blood bank, or admin (`is_admin = 1`). Uses real foreign keys instead of a generic `recipient_id`.

### Feedback
Ratings and comments from donors, patients, or hospitals about the service.

---

## Relationship Summary

| Relationship | Cardinality | Description |
|-------------|-------------|-------------|
| BloodType → Donor | 1:N | One blood type, many donors |
| Donor → Appointment | 1:N | One donor, many appointments |
| Donor → Donation | 1:N | One donor, many donations |
| BloodBank → Donation | 1:N | One bank receives many donations |
| BloodBank → BloodInventory | 1:N | One bank holds many inventory rows |
| Hospital → EmergencyRequest | 1:N | One hospital submits many requests |
| EmergencyRequest → BloodAllocation | 1:N | One request may have multiple allocations |
| Appointment → Donation | 1:0..1 | An appointment may result in one donation |

---

## ER Diagram Explanation (For Viva)

1. **BloodType** is a weak entity used as a reference by Donor, Patient, Inventory, Request, and Allocation — avoiding repeated blood group strings.

2. **Donor** and **Patient** are separate entities because they serve different roles in the workflow (supply vs. demand).

3. **Appointment** is an associative entity connecting Donor and BloodBank for scheduling.

4. **Donation** depends on Donor and BloodBank; optionally links to Appointment when the donation follows a scheduled visit.

5. **BloodInventory** uses a composite unique key (blood_bank_id + blood_type_id) ensuring one inventory row per blood group per bank.

6. **EmergencyRequest** connects Patient, Hospital, and BloodType — representing the demand side.

7. **BloodAllocation** is the fulfillment bridge between EmergencyRequest and BloodInventory (via BloodBank).

8. **Notification** and **Feedback** are supporting entities for communication and quality measurement.

---

## Key Design Decisions

- **Separation of Request and Allocation**: A single emergency request can be partially fulfilled from multiple blood banks.
- **Inventory as separate entity**: Stock is tracked independently from donations to support expiry, thresholds, and real-time availability.
- **Soft status fields**: ENUM types for appointment, donation, and request status enable workflow tracking without deleting records.
