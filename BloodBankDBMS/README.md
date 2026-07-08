# Government Blood Bank & Emergency Blood Request Management System

A complete **DBMS semester project** for managing government blood banks, donors, hospitals, blood inventory, emergency requests, and blood allocation. Built with **MySQL 8.0** and normalized to **Third Normal Form (3NF)**.

---

## Problem Statement

Blood is a critical life-saving resource. Government blood banks must coordinate donors, hospitals, and emergency requests efficiently. Manual record-keeping leads to delays, stock mismatches, duplicate appointments, and poor emergency response. This system provides a centralized database solution for the entire blood bank workflow.

---

## Objectives

1. Design a normalized relational database with 12 interconnected tables
2. Implement donor registration, appointments, donations, and inventory management
3. Support emergency blood requests and allocation across hospitals and blood banks
4. Automate inventory updates using triggers
5. Provide stored procedures and functions for common business operations
6. Enable reporting through views and analytical SQL queries
7. Demonstrate transactions for data consistency

---

## Scope

**In Scope:**
- Database design (ER model, relational schema, normalization)
- SQL DDL, DML, procedures, functions, triggers, views
- Sample data and 30 reporting queries
- Transaction management examples
- Complete project documentation

**Out of Scope:**
- Web/mobile frontend application
- User authentication and role-based UI
- Payment or billing modules

---

## Modules

| Module | Description |
|--------|-------------|
| **Donor Management** | Register donors, track eligibility, manage profiles |
| **Appointment Scheduling** | Schedule, complete, cancel donation appointments |
| **Blood Donation** | Record donations with health vitals and status |
| **Inventory Management** | Track blood stock per bank and blood group |
| **Emergency Requests** | Hospitals request blood for critical patients |
| **Blood Allocation** | Allocate units from blood banks to fulfill requests |
| **Notifications** | Alerts for appointments, emergencies, low stock |
| **Feedback** | Collect ratings from donors, patients, hospitals |
| **Reporting** | Views and queries for inventory, donors, requests |

---

## Project Structure

```
BloodBankDBMS/
├── README.md              # Project overview and setup guide
├── Documentation.md       # Full project report
├── ER_Diagram.md          # ER diagram (Mermaid) and explanation
├── Relational_Schema.md   # Table definitions and relationships
├── database.sql           # CREATE DATABASE and CREATE TABLE
├── sample_data.sql        # Sample data (10+ records per table)
├── procedures.sql         # 6 stored procedures
├── functions.sql          # 5 SQL functions
├── triggers.sql           # 4 triggers
├── views.sql              # 4 views
├── queries.sql            # 30 SQL queries
└── transactions.sql       # Transaction examples
```

---

## Database Tables (12)

1. **BloodType** – Blood group reference (A+, O-, etc.)
2. **Hospital** – Registered hospitals
3. **BloodBank** – Government blood banks
4. **Donor** – Voluntary blood donors
5. **Patient** – Patients needing transfusion
6. **Appointment** – Donation appointments
7. **Donation** – Donation records
8. **BloodInventory** – Stock per bank and blood group
9. **EmergencyRequest** – Emergency blood requests
10. **BloodAllocation** – Allocated blood units
11. **Notification** – System notifications
12. **Feedback** – User feedback and ratings

---

## Setup Instructions (MySQL 8.0)

### Prerequisites
- MySQL Server 8.0 or later
- MySQL Workbench or command-line client

### Execution Order

Run scripts in this **exact order** to avoid trigger side effects on sample data:

```bash
mysql -u root -p < database.sql
mysql -u root -p < sample_data.sql
mysql -u root -p < procedures.sql
mysql -u root -p < functions.sql
mysql -u root -p < views.sql
mysql -u root -p < triggers.sql
```

Optional (run separately for demos):

```bash
mysql -u root -p blood_bank_db < queries.sql
mysql -u root -p blood_bank_db < transactions.sql
```

### MySQL Workbench
1. Open each `.sql` file
2. Execute scripts in the order listed above
3. Verify with: `USE blood_bank_db; SHOW TABLES;`

---

## Quick Verification

```sql
USE blood_bank_db;

-- Check table counts
SELECT 'Donor' AS tbl, COUNT(*) AS cnt FROM Donor
UNION ALL SELECT 'Hospital', COUNT(*) FROM Hospital
UNION ALL SELECT 'BloodBank', COUNT(*) FROM BloodBank
UNION ALL SELECT 'Donation', COUNT(*) FROM Donation
UNION ALL SELECT 'EmergencyRequest', COUNT(*) FROM EmergencyRequest;

-- Test a function
SELECT CalculateDonorAge(1);
SELECT CountPendingEmergencyRequests();

-- Test a view
SELECT * FROM PendingEmergencyRequests;

-- Test a procedure
CALL GenerateInventoryReport(NULL);
```

---

## Key DBMS Concepts Demonstrated

> **Note:** The pending-requests function is named `CountPendingEmergencyRequests()` because MySQL does not allow a function and view to share the same name (`PendingEmergencyRequests`).

| Concept | Implementation |
|---------|----------------|
| Normalization (1NF–3NF) | 12 normalized tables |
| Primary / Foreign Keys | All tables with referential integrity |
| Constraints | NOT NULL, UNIQUE, CHECK, ENUM |
| Indexes | On frequently queried columns |
| Stored Procedures | 6 business logic procedures |
| Functions | 5 reusable functions |
| Triggers | 4 automated triggers |
| Views | 4 virtual tables |
| Transactions | COMMIT, ROLLBACK, SAVEPOINT |
| Joins & Subqueries | 30 demonstration queries |

---

## Viva Preparation Tips

1. Explain the ER relationships between Donor → Donation → BloodInventory
2. Describe how triggers maintain inventory consistency
3. Walk through the `AllocateBlood()` procedure logic
4. Explain 3NF with an example (e.g., blood type stored only in BloodType table)
5. Demonstrate a pending emergency request query and view

---

## License

Educational project for academic use.
