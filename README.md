# 🏋️ OmniGym OS

> **The definitive multi-tenant SaaS operating system for fitness clubs.**

OmniGym OS is a robust, multi-tenant administrative dashboard designed for gym operators managing 1–10 fitness locations. Built with a strict API-first approach and adhering to enterprise architecture standards, it provides a unified hub for member lifecycle management, attendance tracking, billing, and team role-based access control.

---

## 🌟 Key Features

* **🔐 Enterprise Authentication:** Secure OAuth2/OIDC integration with fine-grained Role-Based Access Control (Owner, Manager, Staff).
* **🏢 Multi-Tenant Data Isolation:** Robust PostgreSQL Row-Level Security (RLS) ensures absolute data privacy across different gym branches.
* **👥 Member CRM:** Complete lifecycle management from onboarding and plan assignment to freeze/cancel state machine handling.
* **📅 Attendance & Booking:** Check-in workflows including manual entry and QR scanning logic with real-time capacity updates.
* **💳 Subscription Billing:** Dynamic subscription plan management, billing cycles, and payment tracking.
* **📊 Dashboards:** Real-time KPI aggregation and activity feeds across single or multiple gym locations.

---

## 🏗️ Architecture & Tech Stack

OmniGym OS is structured around the **Hexagonal Architecture (Ports & Adapters)** model, rigorously ensuring the separation of concerns and testability.

### The Stack

* **Frontend:** React 19 & Next.js 15 (App Router)
* **Backend:** Next.js Route Handlers / API Layer
* **Authentication:** NextAuth.js v5 (Auth.js)
* **Database:** PostgreSQL 16+ (with strict 3NF and RLS)
* **ORM:** Prisma
* **Validation:** Zod for end-to-end type safety
* **Styling:** CSS-in-JS / Component-scoped styling

---

## 🛡️ Governance & Standards

This codebase operates under strict development and CI/CD policies defined in our `.specify/memory/constitution.md`:
* **Shift-Left Testing:** Test cases are written *before* implementation via TDD.
* **Coverage Mandate:** >85% code coverage is strictly enforced on all merges.
* **API First:** No backend code is generated without an approved OpenAPI/Swagger contract.
* **Strict Typing:** No `any` types permitted across the TypeScript codebase.

---

## 🚀 Quick Start

Ensure you have **Node 20+** and **Docker** installed.

```bash
# 1. Clone the repository
git clone https://github.com/your-org/omnigym-os.git
cd omnigym-os

# 2. Install dependencies
npm install

# 3. Start local infrastructure (PostgreSQL, Redis)
docker compose up -d

# 4. Configure environment variables
cp .env.example .env

# 5. Run database migrations
npx prisma migrate dev

# 6. Start the development server
npm run dev
```

The application will be available at `http://localhost:3000`.

---

## 📚 Project Repositories & Artifacts

All project specifications, architectural decisions (ADRs), DB schemas, and technical plans are located within the `Artifacts/` directory. For an overview of the development lifecycle, refer to the [Master Plan](Artifacts/05_Planning/MASTER_PLAN.md).

---

> *Developed with precision by the Super AI Agency Framework.*
