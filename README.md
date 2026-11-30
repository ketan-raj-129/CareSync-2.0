# CareSync — Centralized Modern Hospital Management System (HMS)

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen.svg)]()
[![Java Version](https://img.shields.io/badge/Java-17%2F21-orange.svg)]()
[![Jakarta EE](https://img.shields.io/badge/Jakarta%20EE-10-blue.svg)]()
[![Tomcat](https://img.shields.io/badge/Apache%20Tomcat-10.1-yellowgreen.svg)]()
[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue.svg)]()
[![License](https://img.shields.io/badge/License-MIT-green.svg)]()

CareSync is an enterprise-grade, centralized Java Web-based Hospital Management System (HMS) built using **Java 17/21, JSP, Java Servlets (Jakarta EE 10), JDBC, and MySQL**, deployed on **Apache Tomcat 10**.

The application features a modern, responsive healthcare SaaS interface styled with **Aceternity UI & React Bits aesthetics**, including dark/light mode switching, glassmorphic navigation, real-time clinical workflows, and high-contrast accessibility.

---

## 🌟 Key Features & Hospital Modules

- **Outpatient Care & Appointments:** Conflict-free doctor consultation booking with row-level transaction isolation preventing overlapping slots.
- **Inpatient Wards & Bed Admissions:** Interactive floor and bed census (General, ICU, Surgery, Pediatrics) with automated bed state transitions (`AVAILABLE` ↔ `OCCUPIED`) and length-of-stay room billing.
- **Diagnostic Pathology Laboratory:** Clinical test investigations catalog, specimen collection tracking, quantitative findings certification, and direct patient portal report delivery.
- **Pharmacy & Drug Formulary:** Real-time medicine inventory, reorder threshold alerts, and one-click prescription dispensing with atomic stock deductions.
- **Central Billing & Cashier Desk:** Itemized facility billing (`INV-YYYY-XXXX`), multi-channel payment reconciliation (Cash, Card, UPI, Insurance), and printable patient receipts.
- **Security & Activity Audit Trail:** Immutable chronological journal recording every administrative, clinical, pharmacy, and financial operation with actor emails, IP addresses, and timestamps.
- **Role-Based Access Control (RBAC):** Security isolation across 6 hospital roles (Admin, Doctor, Patient, Pharmacist, Lab Technician, Receptionist).

---

## 🏛️ Hospital System Architecture & Workflows

```
[ Patient Portal ]
       │
       ▼ (Book Appointment)
[ Outpatient Doctor Consultation ] ────────┐
       │                                   │ (Order Diagnostic Test)
       ▼ (Issue E-Prescription)            ▼
[ Pharmacy Dispensary ]              [ Pathology Laboratory ]
  • Verifies formulation stock         • Collects blood/tissue specimen
  • Auto-deducts inventory units       • Certifies quantitative findings
  • Reorder threshold tracking         • Real-time delivery to Patient Portal
       │                                   │
       └──────────────┬────────────────────┘
                      ▼ (Itemized Services)
         [ Central Billing & Cashier Desk ]
           • Generates official invoice
           • Inpatient ward bed occupancy charges
           • Multi-channel payments (Cash, Card, UPI, Insurance)
           • Printable statements & receipts
                      ▲
                      │ (Discharge calculation)
         [ Inpatient Wards & Bed Management ]
           • Floor census (General, ICU, Surgery, Pediatrics)
           • Real-time vacant/occupied bed status
           • Clinical admission & discharge summaries
```

---

## 🛠️ Technology Stack

| Layer | Technology |
| :--- | :--- |
| **Language** | Java 17 / Java 21 |
| **Web Tier** | Jakarta Servlets 6.0 (`jakarta.servlet.*`), JSP 3.1, JSTL 3.0 |
| **Persistence** | JDBC with `PreparedStatement`, ACID Transactions, `DBConnection` pooling |
| **Database** | MySQL 8.0 |
| **App Server** | Apache Tomcat 10.1 (Embedded Runner & WAR deployment) |
| **Build Tool** | Apache Maven 3.9+ |
| **Security** | BCrypt password hashing (`jbcrypt`), Session Management & `AuthFilter` |
| **Frontend** | HTML5, CSS3, JavaScript (ES6), Bootstrap 5.3, Bootstrap Icons |
| **Testing** | JUnit 5 (`junit-jupiter`), Surefire Plugin |
| **Containerization** | Docker, Docker Compose |

---

## 👥 Default Accounts & Role Credentials

All accounts are pre-seeded in the database with secure BCrypt hashes:

| Role | Email | Password | Dashboard URL | Primary Responsibilities |
| :--- | :--- | :--- | :--- | :--- |
| **Hospital Administrator** | `admin@caresync.com` | `Demo@123` | `/admin/dashboard` | Hospital overview, users, departments, and audit logs |
| **Attending Doctor** | `doctor1@caresync.com` | `Demo@123` | `/doctor/dashboard` | Consultations, schedule slots, medical records, and lab orders |
| **Registered Patient** | `patient1@caresync.com` | `Demo@123` | `/patient/dashboard` | Specialist search, appointment booking, Rx, lab reports, invoices |
| **Pharmacist** | `pharmacist@caresync.com` | `Demo@123` | `/pharmacy/dashboard` | Drug formulary, stock inventory, reorder alerts, dispensing |
| **Laboratory Technician** | `lab@caresync.com` | `Demo@123` | `/laboratory/dashboard` | Specimen collection, test execution, results certification |
| **Receptionist / Cashier** | `reception@caresync.com` | `Demo@123` | `/billing/dashboard` | Inpatient admissions, bed census, patient billing, payments |

---

## 🚀 Quick Start & Deployment Guide

### Option 1: Docker Compose (Recommended - 1 Command)

Ensure Docker is installed, then run:

```bash
docker compose up -d --build
```

- Web Application: **[http://localhost:8080](http://localhost:8080)**
- MySQL Database: **`localhost:3306`** (DB: `caresync_db`, User: `root`, Password: `root`)

---

### Option 2: Local Maven & Embedded Tomcat

#### 1. Start MySQL
```bash
docker run --name caresync-mysql -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=caresync_db -p 3306:3306 -d mysql:8.0
```

#### 2. Run Test Suite
```bash
mvn clean test
```
*Executes all 12 unit and integration tests verifying authentication, concurrency locks, pharmacy stock, lab workflows, billing reconciliation, and bed management.*

#### 3. Launch Application
```bash
mvn compile exec:java
```
Tomcat starts up immediately on **`http://localhost:8080/`**.

---

## 🧪 Automated Testing

The project includes unit and integration tests covering:
- **Authentication & Security:** BCrypt hashing, salt rounds, password verification.
- **Concurrency & Transactions:** Multi-threaded appointment booking with row-level locks.
- **Clinical & Financial Logic:** Admission charges calculation, pharmacy dispensing transactions, and balance reconciliation.

Run tests anytime with:
```bash
mvn test
```

---

## 📁 Project Structure

```
CareSync/
├── src/
│   ├── main/
│   │   ├── java/com/caresync/
│   │   │   ├── controller/      # Jakarta Servlets (Auth, Admin, Doctor, Patient, Billing, etc.)
│   │   │   ├── dao/             # Data Access Objects with JDBC
│   │   │   ├── filter/          # AuthFilter & role-based route security
│   │   │   ├── model/           # Domain entity classes
│   │   │   ├── service/         # Business logic layer
│   │   │   └── util/            # DBConnection, PasswordUtil, DBInitializer
│   │   ├── resources/           # Database schema.sql, seed.sql, db.properties
│   │   └── webapp/              # JSP views, assets (CSS, JS, images), WEB-INF/web.xml
│   └── test/java/com/caresync/  # JUnit 5 test suites
├── Dockerfile                   # Multi-stage production container build
├── docker-compose.yml           # Container orchestration with MySQL
├── pom.xml                      # Maven project configuration
├── .gitignore                   # Version control ignore rules
└── README.md                    # Project documentation
```

---

## 📄 License

This project is licensed under the MIT License.
