# Product Strategy Document (PSD)
`Version 1.0 — 2026-04-10 | Author: @product-manager-authority`

---

## 1. Executive Summary

* **Product Name**: **OmniGym OS**
* **Vision Statement**: To be the single command center that empowers gym owners to manage every aspect of their fitness business — from member sign-ups to revenue — across multiple locations from one login.
* **The "Why"**:
  - **Why now?** Post-pandemic gym operators are consolidating locations, needing unified multi-location management. Legacy gym software (MindBody, GloFox) is expensive, monolithic, and doesn't offer true multi-tenant admin isolation.
  - **Why us?** We build with modern SaaS architecture (multi-tenant, API-first) enabling faster iteration, lower cost, and data isolation. No vendor lock-in — operators own their data.
  - **Why this problem?** Gym operators managing 2-10 locations waste 15+ hours/week reconciling data across separate systems. A unified admin workspace eliminates this.

---

## 2. Market & User

### 2.1 Problem Statement
* **Pain Point**: Gym owners managing multiple locations lack a unified dashboard. They log into separate systems per gym, can't compare KPIs across locations, and lose visibility into attendance, revenue, and member churn across their portfolio.
* **Who**: Independent gym owners (2-10 locations), boutique fitness chain operators, franchise managers.
* **Impact**: Estimated $2.3B global gym management software market (2025), growing 11.4% CAGR. Multi-location operators are the fastest-growing segment.

### 2.2 Target Audience (Personas)

| Persona | Role | Pain | Goal |
|---------|------|------|------|
| **Ahmed (Primary)** | Multi-gym owner (5 locations) | Switches between 3 different tools daily; can't see cross-location metrics | One login, one dashboard, all gyms |
| **Sara (Secondary)** | Gym front-desk manager | Manually tracks attendance on paper/Excel; slow check-in process | Digital check-in, instant member lookup |
| **Omar (Tertiary)** | Finance/billing admin | Chases late payments manually; no automated invoicing | Automated billing, real-time revenue visibility |

### 2.3 Competitive Landscape

| Competitor | Strength | Weakness | Our Edge |
|-----------|----------|----------|----------|
| MindBody | Market leader, huge API ecosystem | Expensive ($300+/mo per location), slow UI, no true multi-tenant | True multi-tenant, modern stack, 10× cheaper |
| GloFox | Good mobile experience | Limited multi-location, poor billing | Real multi-location dashboard, integrated billing |
| Zen Planner | Good for martial arts/specialty | Niche, aging tech stack | Modern SaaS, broader feature set |
| Spreadsheets | "Free", familiar | Zero automation, error-prone, no insights | Everything — we replace the spreadsheet |

---

## 3. The Solution (Value Prop)

* **Core Value**: A single admin workspace where gym operators manage all locations, members, billing, and schedules — with cross-location analytics.
* **Unfair Advantage**: True multi-tenant architecture with data isolation at the database level (Row-Level Security). Operators scale from 1 to 100 locations without migration. Modern, fast, extensible.
* **High-Level Solution**: A 6-page SaaS admin dashboard:

| # | Page | Core Function |
|---|------|---------------|
| 1 | **Dashboard** | Cross-location KPIs, alerts, trends |
| 2 | **Gym Management** | Add/edit gyms (tenants), location details, operating hours |
| 3 | **Members** | CRM — member records, status, membership plans, fees |
| 4 | **Attendance & Booking** | Check-ins, class schedules, bookings |
| 5 | **Billing & Subscriptions** | Plans, invoices, payments, usage tracking |
| 6 | **Settings & Users** | Roles, permissions, integrations, profile |

### 3.1 Lean Canvas

```
┌─────────────────┬───────────────────┬──────────────────┐
│    PROBLEM       │  SOLUTION          │ UNIQUE VALUE PROP│
│ • Multi-system   │ • Unified SaaS     │ One login.       │
│   management     │   dashboard        │ All gyms.        │
│ • No cross-gym   │ • Multi-tenant     │ Real-time data.  │
│   visibility     │   with RLS         │ 10× cheaper.     │
│ • Manual billing │ • Automated billing│                  │
├─────────────────┼───────────────────┼──────────────────┤
│ KEY METRICS      │ UNFAIR ADVANTAGE   │ CHANNELS         │
│ • MAU (admin)    │ • True multi-tenant│ • Direct sales   │
│ • Revenue/gym    │ • Modern stack     │ • Gym expos      │
│ • Churn rate     │ • Data isolation   │ • Partner network│
├─────────────────┼───────────────────┼──────────────────┤
│ COST STRUCTURE   │                   │ REVENUE STREAMS   │
│ • Cloud hosting  │                   │ • Per-gym/mo SaaS │
│ • Dev team       │                   │ • Premium tiers   │
│ • Support        │                   │ • Transaction fee │
└─────────────────┴───────────────────┴──────────────────┘
```

---

## 4. MVP Scope (MoSCoW)

### 4.1 Must Haves (MVP — Sprint 1-2)

| # | Feature | Page | Justification |
|---|---------|------|---------------|
| M-01 | Multi-tenant gym CRUD (create/read/update/delete gyms) | Gym Management | Core value — managing multiple gyms |
| M-02 | Tenant-scoped dashboard with KPI cards (members, revenue, attendance) | Dashboard | First thing admin sees; validates cross-gym value |
| M-03 | Member CRUD with search/filter + membership status | Members | Core CRM — operators can't function without member records |
| M-04 | Role-based access control (Owner > Manager > Staff) | Settings & Users | Security baseline — OWASP requirement; multi-tenant data isolation |
| M-05 | Auth (login/logout) with OAuth2/OIDC | All | Constitution §3 mandates OAuth2; no custom auth |
| M-06 | Attendance check-in (manual + QR code scan) | Attendance & Booking | Daily operational need; proves attendance tracking value |
| M-07 | Subscription plan management (define plans, assign to members) | Billing & Subscriptions | Revenue model — operators must manage what members pay for |
| M-08 | Responsive admin layout with sidebar navigation | All | Usability — operators use tablets at the front desk |

### 4.2 Should Haves (v1.1 — Sprint 3-4)

| # | Feature | Page | Justification |
|---|---------|------|---------------|
| S-01 | Class scheduling (create/manage class timetables) | Attendance & Booking | High demand; enhances attendance page into full booking |
| S-02 | Invoice generation + payment status tracking | Billing & Subscriptions | Revenue visibility; automates manual follow-up |
| S-03 | Dashboard charts (revenue trends, attendance heatmaps) | Dashboard | Data visualization upgrades; "wow factor" |
| S-04 | Member import (CSV upload) | Members | Onboarding accelerator for existing gyms |
| S-05 | Audit log (who changed what, when) | Settings | Enterprise requirement; trust and compliance |
| S-06 | Email notifications (welcome, payment reminders) | System | Engagement and retention driver |

### 4.3 Could Haves (v2.0+)

| # | Feature | Justification |
|---|---------|---------------|
| C-01 | Payment gateway integration (Stripe/PayTabs) | Requires PCI compliance work |
| C-02 | Mobile companion app (member-facing) | Different product scope |
| C-03 | AI-powered churn prediction | Requires ML infrastructure |
| C-04 | Multi-language support (i18n) | Localization effort |
| C-05 | Custom reporting / report builder | Complex; analytics product |

### 4.4 Won't Have (Out of Scope)

| Feature | Reason |
|---------|--------|
| Member-facing mobile app | Separate product; different user persona |
| Point-of-Sale (POS) hardware integration | Hardware dependency; out of SaaS scope |
| Live video streaming (virtual classes) | Requires CDN/streaming infrastructure |
| Social media management | Unrelated to gym operations |
| Payroll / HR management | Different domain entirely |

### 4.5 RICE Prioritization (MVP Features)

| Feature | Reach (1-10) | Impact (1-3) | Confidence (%) | Effort (person-weeks) | RICE Score | Priority |
|---------|:---:|:---:|:---:|:---:|:---:|:---:|
| M-01: Gym CRUD | 10 | 3 | 95% | 1 | **28.5** | 🔴 P0 |
| M-05: Auth + RBAC | 10 | 3 | 90% | 1.5 | **18.0** | 🔴 P0 |
| M-02: Dashboard KPIs | 9 | 3 | 85% | 1 | **22.9** | 🔴 P0 |
| M-03: Member CRUD | 9 | 3 | 90% | 1.5 | **16.2** | 🔴 P0 |
| M-06: Attendance | 8 | 2 | 80% | 1 | **12.8** | 🟡 P1 |
| M-07: Subscriptions | 7 | 2 | 75% | 1.5 | **7.0** | 🟡 P1 |
| M-08: Responsive layout | 10 | 2 | 95% | 0.5 | **38.0** | 🔴 P0 |

---

## 5. Tech Stack Decisions

> Aligned with **CONSTITUTION.md §4** — all choices pre-approved by governance.

| Layer | Technology | Justification |
|-------|-----------|---------------|
| **Frontend** | Next.js 15 (App Router) + React 19 | Constitution §4 default. SSR for SEO, App Router for layouts, Server Components for performance |
| **State Mgmt** | Zustand + React Query (TanStack Query) | Lightweight state (Zustand) + server-state caching (React Query). No Redux overhead |
| **Styling** | Tailwind CSS 4 + shadcn/ui | Rapid UI development, consistent design tokens, accessible components |
| **API Protocol** | REST (OpenAPI 3.1) | Standard, well-tooled, matches gym industry integrations. GraphQL is overkill for admin CRUD |
| **Backend** | Node.js 20+ / NestJS + TypeScript 5+ | Constitution §4 approved. NestJS gives enterprise structure (modules, DI, guards) |
| **Database** | PostgreSQL 16+ | Constitution §4 mandated. JSONB for flexible metadata, Row-Level Security for multi-tenancy |
| **Cache** | Redis Stack | Constitution §4. Session cache, rate limiting, real-time dashboard data |
| **Auth** | Clerk or NextAuth.js v5 (OAuth2/OIDC) | Constitution §3 mandates OAuth2/OIDC. Clerk provides managed RBAC + multi-tenant org support |
| **ORM** | Prisma 6 | Type-safe schema, auto-migrations, excellent Next.js integration |
| **Testing** | Vitest (unit) + Playwright (E2E) | Constitution §2. Fast unit tests + real browser E2E |
| **Validation** | Zod | Constitution §3 mandates input validation on every user-facing field |
| **Infra** | Docker + Docker Compose (MVP) | Constitution §7. Multi-stage builds, non-root containers |
| **CI/CD** | GitHub Actions | Constitution §7. Lint → Test → Scan → Build → Deploy pipeline |

### 5.1 Multi-Tenancy Strategy

```
Strategy: Shared Database, Shared Schema, Row-Level Security (RLS)

┌──────────────────────────────────────────────┐
│             PostgreSQL 16+                     │
│  ┌──────────────────────────────────┐         │
│  │  All tables have `gym_id` FK     │         │
│  │  RLS Policy: current_gym_id()    │         │
│  │  SET app.current_gym_id = ?      │         │
│  └──────────────────────────────────┘         │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐        │
│  │Gym A │ │Gym B │ │Gym C │ │Gym D │        │
│  │Data  │ │Data  │ │Data  │ │Data  │        │
│  └──────┘ └──────┘ └──────┘ └──────┘        │
└──────────────────────────────────────────────┘

Benefits:
- Single DB = lower cost, simpler ops
- RLS = DB-level isolation (not application-level)
- Scale: supports 1,000+ tenants in one DB
- Migration: one schema migration applies to all tenants
```

---

## 6. Success Metrics (KPIs)

| Metric | Definition | Goal (MVP) | Goal (6 months) |
|--------|-----------|:---:|:---:|
| **North Star** | Weekly active admin sessions (unique logins performing ≥1 action) | 50 WAU | 500 WAU |
| **Activation** | % of sign-ups that add ≥1 gym + ≥5 members within 7 days | 30% | 60% |
| **Engagement** | Avg. admin session duration | >5 min | >8 min |
| **Retention** | Monthly churn rate (admin account cancellation) | <15% | <5% |
| **Revenue** | MRR (Monthly Recurring Revenue) per gym | $29/gym/mo | $49/gym/mo |
| **NPS** | Net Promoter Score | >20 | >50 |
| **Performance** | P95 API response time | <300ms | <200ms |
| **Uptime** | Service availability SLA | 99.5% | 99.9% |

---

## 7. Risks & Mitigations

| # | Risk | Severity | Probability | Mitigation |
|---|------|:---:|:---:|------------|
| R-01 | Low adoption — gym operators resist new software | 🔴 High | Medium | Aggressive onboarding wizard; CSV import; free trial; in-app tours |
| R-02 | Multi-tenant data leak (gym A sees gym B's data) | 🔴 Critical | Low | PostgreSQL RLS enforced at DB level; penetration testing; automated RLS tests in CI |
| R-03 | Performance degradation with scale (100+ gyms, 50K+ members) | 🟡 Medium | Medium | Database indexing strategy; Redis caching; pagination on all list endpoints; load testing before launch |
| R-04 | Auth/security vulnerabilities | 🔴 Critical | Low | Managed auth (Clerk/NextAuth OIDC); no custom auth; regular dependency audits; Trivy scans |
| R-05 | Scope creep — adding features before MVP validation | 🟡 Medium | High | Strict MoSCoW enforcement; RICE scoring gatekeeps every new feature request |
| R-06 | Team velocity lower than estimated | 🟡 Medium | Medium | 2-week sprint buffer; automated CI/CD from day 1; reusable component library |

---

## 8. Phased Delivery Roadmap

```mermaid
gantt
    title OmniGym OS — Delivery Roadmap
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d

    section Sprint 1 (MVP Core)
    Auth + Layout + Navigation           :s1a, 2026-04-14, 3d
    Gym Management CRUD                  :s1b, after s1a, 3d
    Dashboard (KPI Cards)                :s1c, after s1b, 2d
    Member CRUD + Search                 :s1d, after s1c, 3d
    Sprint 1 Review                      :milestone, after s1d, 0d

    section Sprint 2 (MVP Complete)
    Attendance Check-in                  :s2a, after s1d, 3d
    Billing - Subscription Plans         :s2b, after s2a, 3d
    Settings - RBAC + User Management    :s2c, after s2b, 2d
    MVP Polish + E2E Tests               :s2d, after s2c, 2d
    MVP Launch                           :milestone, after s2d, 0d

    section Sprint 3 (Enhancement)
    Class Scheduling                     :s3a, after s2d, 4d
    Invoice Generation                   :s3b, after s3a, 3d
    Dashboard Charts                     :s3c, after s3b, 3d

    section Sprint 4 (Growth)
    CSV Import                           :s4a, after s3c, 2d
    Audit Log                            :s4b, after s4a, 3d
    Email Notifications                  :s4c, after s4b, 3d
    v1.1 Release                         :milestone, after s4c, 0d
```

---

## 9. Routing Plan & Access Control

### 9.1 Route Map (6 Pages)

| Route | Page | Auth | Roles Allowed | Layout |
|-------|------|:---:|:---:|:---:|
| `/login` | Login | 🔓 Public | All | Auth Layout |
| `/` | Dashboard | 🔒 Private | Owner, Manager, Staff | Admin Layout |
| `/gyms` | Gym Management | 🔒 Private | Owner | Admin Layout |
| `/gyms/[id]` | Gym Detail/Edit | 🔒 Private | Owner | Admin Layout |
| `/members` | Members List | 🔒 Private | Owner, Manager | Admin Layout |
| `/members/[id]` | Member Detail | 🔒 Private | Owner, Manager | Admin Layout |
| `/attendance` | Attendance & Booking | 🔒 Private | Owner, Manager, Staff | Admin Layout |
| `/billing` | Billing & Subscriptions | 🔒 Private | Owner, Manager | Admin Layout |
| `/billing/plans` | Subscription Plans | 🔒 Private | Owner | Admin Layout |
| `/settings` | Settings & Users | 🔒 Private | Owner | Admin Layout |
| `/settings/users` | User Management | 🔒 Private | Owner | Admin Layout |
| `/settings/roles` | Roles & Permissions | 🔒 Private | Owner | Admin Layout |

### 9.2 RBAC Matrix

| Permission | Owner | Manager | Staff |
|-----------|:---:|:---:|:---:|
| View Dashboard | ✅ | ✅ | ✅ (own gym only) |
| Manage Gyms (CRUD) | ✅ | ❌ | ❌ |
| Manage Members | ✅ | ✅ | ❌ (view only) |
| Attendance Check-in | ✅ | ✅ | ✅ |
| Manage Billing/Plans | ✅ | ✅ (view) | ❌ |
| Manage Settings/Users | ✅ | ❌ | ❌ |
| View Audit Log | ✅ | ✅ | ❌ |
| Delete Data | ✅ | ❌ | ❌ |

---

## 10. Next Steps

1. **→ IMMEDIATE**: Pass to `@business-analyst-authority` for BRD.md decomposition (User Stories + Gherkin)
2. **→ NEXT**: Architectural design (SAD.md) — multi-tenancy RLS schema, API-first design
3. **→ THEN**: Database schema design (SCHEMA.sql) with seed data for 3 demo gyms

---

> *@team-orchestrator, STRATEGY.md saved to `Artifacts/01_Strategy/`. Please pass this to the Business Analyst for specification.*


---

# Business Requirements Document (BRD)
`Version 1.0 — 2026-04-10 | Author: @business-analyst-authority`
`Source: Artifacts/01_Strategy/STRATEGY.md`

---

## 1. Executive Summary

* **Project Name**: OmniGym OS
* **Goal**: Deliver a multi-tenant SaaS admin dashboard enabling gym operators to manage all locations, members, attendance, billing, and settings from a single workspace.
* **Target Audience**: Gym owners/administrators managing 1–10 fitness locations.
* **Success Metrics**: 50 WAU (MVP), <15% churn, P95 API <300ms, >85% test coverage.

---

## 2. Scope

### 2.1 In-Scope (MVP — Sprints 1–2)

| ID | Feature | Page |
|----|---------|------|
| MVP-01 | Authentication (OAuth2/OIDC login/logout) | Auth |
| MVP-02 | Admin layout with responsive sidebar navigation | All |
| MVP-03 | Multi-tenant gym CRUD | Gym Management |
| MVP-04 | Dashboard KPI cards (members, revenue, attendance, alerts) | Dashboard |
| MVP-05 | Member CRUD with search/filter + membership status | Members |
| MVP-06 | Attendance check-in (manual + QR code) | Attendance & Booking |
| MVP-07 | Subscription plan management (create/assign plans) | Billing & Subscriptions |
| MVP-08 | RBAC (Owner / Manager / Staff) + user management | Settings & Users |

### 2.2 Out-of-Scope (Future)

* Class scheduling & booking calendar
* Invoice generation & PDF export
* Payment gateway integration (Stripe/PayTabs)
* CSV member import
* Audit log
* Email notifications
* Mobile companion app
* AI-powered churn prediction

---

## 3. Functional Requirements

---

### Epic 1: Authentication & Authorization
**Description**: Secure multi-tenant access with OAuth2/OIDC and role-based access control.

#### Story 1.1: User Login
* **As a** gym administrator, **I want to** log in with my email and password (via OIDC provider), **So that** I can securely access the admin dashboard.
* **Priority**: 🔴 P0 — Critical
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: User Login

  Scenario: Successful login with valid credentials
    Given the user is on the "/login" page
    And has a valid account with email "admin@omnigym.com"
    When they enter valid credentials and click "Sign In"
    Then the system should redirect them to "/" (Dashboard)
    And display a welcome message with their name
    And set a secure HTTP-only session cookie

  Scenario: Failed login with invalid credentials
    Given the user is on the "/login" page
    When they enter an invalid password
    Then the system should display "Invalid email or password"
    And NOT create a session cookie
    And increment the failed login counter

  Scenario: Account lockout after repeated failures
    Given the user has failed login 5 times within 15 minutes
    When they attempt a 6th login
    Then the system should display "Account temporarily locked. Try again in 15 minutes."
    And send a security alert email to the account owner

  Scenario: Redirect unauthenticated users
    Given the user is NOT logged in
    When they attempt to access any protected route (e.g., "/members")
    Then the system should redirect them to "/login"
    And preserve the original URL for post-login redirect
```

#### Story 1.2: User Logout
* **As a** logged-in user, **I want to** log out, **So that** my session is terminated and the workspace is secured.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: User Logout

  Scenario: Successful logout
    Given the user is logged in
    When they click "Sign Out" in the user menu
    Then the session cookie should be destroyed
    And the user should be redirected to "/login"
    And any cached tenant data should be cleared from the browser
```

#### Story 1.3: Role-Based Access Control (RBAC)
* **As a** platform administrator, **I want** the system to enforce role-based permissions, **So that** each user can only access features appropriate to their role.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Role-Based Access Control

  Scenario: Owner accesses all pages
    Given the user has the "OWNER" role
    When they navigate to any admin page
    Then the system should grant access to all 6 pages

  Scenario: Manager cannot access Gym Management
    Given the user has the "MANAGER" role
    When they navigate to "/gyms"
    Then the system should display a "403 Forbidden" page
    And log the access attempt

  Scenario: Staff can only check in members
    Given the user has the "STAFF" role
    When they navigate to "/attendance"
    Then the system should grant access
    When they navigate to "/members"
    Then the system should display member list in read-only mode
    When they navigate to "/billing"
    Then the system should display a "403 Forbidden" page

  Scenario: Tenant data isolation
    Given "User A" is OWNER of "Gym Alpha" (gym_id=1)
    And "User B" is OWNER of "Gym Beta" (gym_id=2)
    When "User A" requests GET /api/members
    Then the response should contain ONLY members belonging to gym_id=1
    And contain zero members from gym_id=2
```

---

### Epic 2: Admin Layout & Navigation
**Description**: A responsive admin shell with sidebar navigation, tenant context switcher, and user menu.

#### Story 2.1: Sidebar Navigation
* **As a** logged-in admin, **I want** a persistent sidebar with navigation links to all 6 pages, **So that** I can quickly switch between sections.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Sidebar Navigation

  Scenario: Display navigation items based on role
    Given the user is logged in with the "OWNER" role
    When the admin layout renders
    Then the sidebar should display exactly these items:
      | Icon | Label                | Route        |
      | 📊   | Dashboard            | /            |
      | 🏢   | Gym Management       | /gyms        |
      | 👥   | Members              | /members     |
      | 📋   | Attendance & Booking | /attendance  |
      | 💳   | Billing              | /billing     |
      | ⚙️   | Settings             | /settings    |
    And the current page item should have an "active" visual indicator

  Scenario: Responsive collapse on mobile
    Given the viewport width is less than 768px
    When the admin layout renders
    Then the sidebar should be collapsed by default
    And display a hamburger menu button in the header
    When the user taps the hamburger menu
    Then the sidebar should slide in as an overlay
```

#### Story 2.2: Tenant Context Switcher
* **As a** gym owner managing multiple gyms, **I want** a dropdown in the header to switch between my gyms, **So that** all page data refreshes to show the selected gym's data.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Tenant Context Switcher

  Scenario: Switch active gym
    Given the user owns gyms ["Gym Alpha", "Gym Beta", "Gym Gamma"]
    And the active gym is "Gym Alpha"
    When they select "Gym Beta" from the tenant switcher dropdown
    Then the Dashboard KPIs should refresh to show Gym Beta's data
    And the Members list should show only Gym Beta's members
    And the URL should NOT change (context is session-level, not route-level)
    And the header should display "Gym Beta" as the active tenant

  Scenario: "All Gyms" aggregate view
    Given the user owns multiple gyms
    When they select "All Gyms" from the tenant switcher
    Then the Dashboard should aggregate KPIs across all owned gyms
    And member lists should include a "Gym" column showing which gym each member belongs to
```

---

### Epic 3: Dashboard (Overview & Metrics)
**Description**: A real-time overview of the operator's gym portfolio with KPIs, alerts, and trends.

#### Story 3.1: Dashboard KPI Cards
* **As a** gym owner, **I want to** see key metrics (total members, active members, monthly revenue, today's check-ins) at a glance, **So that** I can monitor my business health.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Dashboard KPI Cards

  Scenario: Display 4 KPI cards
    Given the user is on the Dashboard page "/"
    And the active gym is "Gym Alpha" with:
      | Metric          | Value |
      | Total Members   | 342   |
      | Active Members  | 289   |
      | Monthly Revenue | $14,200 |
      | Today Check-ins | 47    |
    When the page loads
    Then the dashboard should display 4 KPI cards with the above values
    And each card should show a trend indicator (↑ or ↓ vs last period)

  Scenario: KPI cards show loading state
    Given the user navigates to the Dashboard
    When the API request is in-flight
    Then each KPI card should display a skeleton/shimmer placeholder
    And NOT show stale data from a previous gym context

  Scenario: KPI cards handle empty gym
    Given the active gym has zero members and zero revenue
    When the Dashboard loads
    Then all KPI cards should display "0" (not "N/A" or errors)
    And show an onboarding prompt: "Get started by adding your first member"
```

#### Story 3.2: Recent Activity Feed
* **As a** gym admin, **I want** a feed of recent events (new sign-ups, check-ins, payment received), **So that** I have real-time awareness of gym activity.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Recent Activity Feed

  Scenario: Display last 10 activities
    Given the active gym has recent activity
    When the Dashboard loads
    Then the activity feed should display the 10 most recent events
    And each event should show: icon, description, timestamp (relative: "5 min ago")
    And events should be sorted newest-first

  Scenario: Empty activity feed
    Given the active gym has no activity
    When the Dashboard loads
    Then the activity feed should display "No recent activity"
```

---

### Epic 4: Gym Management
**Description**: CRUD operations for managing gym locations (tenants) and their operational details.

#### Story 4.1: List Gyms
* **As a** gym owner, **I want to** see a list of all my gyms, **So that** I can manage my locations.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Gym Listing

  Scenario: Display gym list
    Given the user is an OWNER with 3 gyms
    When they navigate to "/gyms"
    Then the page should display a table/grid with 3 gym cards
    And each card should show: gym name, address, member count, status (Active/Inactive)
    And display an "Add Gym" button

  Scenario: Empty gym list for new account
    Given the user has not created any gyms yet
    When they navigate to "/gyms"
    Then the page should display an empty state illustration
    And show a prominent "Create Your First Gym" CTA button
```

#### Story 4.2: Create Gym
* **As a** gym owner, **I want to** add a new gym location, **So that** I can manage it within my OmniGym workspace.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Create Gym

  Scenario: Successfully create a new gym
    Given the owner is on the "/gyms" page
    When they click "Add Gym"
    Then a modal/form should appear with fields:
      | Field           | Type      | Required | Validation            |
      | Gym Name        | text      | yes      | 2-100 chars           |
      | Address         | text      | yes      | Non-empty             |
      | City            | text      | yes      | Non-empty             |
      | Phone           | tel       | no       | Valid phone format    |
      | Email           | email     | no       | Valid email format    |
      | Operating Hours | text      | no       | Free-form             |
      | Status          | select    | yes      | Active / Inactive     |
    When they fill in required fields and click "Save"
    Then the system should create the gym in the database
    And assign the gym a unique gym_id
    And add the new gym to the owner's tenant list
    And display a success toast: "Gym created successfully"
    And the gym should appear in the gym list

  Scenario: Validation errors on create
    Given the owner is on the create gym form
    When they submit the form with an empty "Gym Name"
    Then the form should display "Gym name is required" below the field
    And NOT submit the form to the API
```

#### Story 4.3: Edit Gym
* **As a** gym owner, **I want to** edit a gym's details, **So that** I can keep location information up to date.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Edit Gym

  Scenario: Successfully update gym details
    Given the owner navigates to "/gyms/1" (Gym Alpha)
    When they update the phone number to "+20-123-456-7890"
    And click "Save Changes"
    Then the system should update the record in the database
    And display a success toast: "Gym updated successfully"
    And the gym list should reflect the updated phone number

  Scenario: Deactivate a gym
    Given the owner is editing "Gym Alpha" (status: Active)
    When they change status to "Inactive"
    And click "Save Changes"
    Then "Gym Alpha" should no longer appear in the tenant switcher dropdown
    And members of "Gym Alpha" should NOT be able to check in
    And the gym should show with a "Inactive" badge in the gym list
```

#### Story 4.4: Delete Gym
* **As a** gym owner, **I want to** delete a gym, **So that** I can remove locations I no longer operate.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Delete Gym

  Scenario: Soft-delete a gym with confirmation
    Given the owner is on "/gyms" and "Gym Gamma" has 0 active members
    When they click "Delete" on "Gym Gamma"
    Then a confirmation dialog should appear: "Are you sure? This action is irreversible."
    When they confirm deletion
    Then the gym should be soft-deleted (marked deleted_at, NOT physically removed)
    And removed from the gym list and tenant switcher
    And display a success toast: "Gym deleted"

  Scenario: Prevent deletion of gym with active members
    Given "Gym Alpha" has 50 active members
    When the owner attempts to delete "Gym Alpha"
    Then the system should display: "Cannot delete gym with active members. Deactivate or transfer members first."
    And NOT delete the gym
```

---

### Epic 5: Members Management (CRM)
**Description**: Full member lifecycle management — create, search, filter, view, update, and manage membership status.

#### Story 5.1: List Members with Search & Filter
* **As a** gym manager, **I want to** see a paginated list of members with search and filters, **So that** I can quickly find and manage member records.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Member List

  Scenario: Display paginated member list
    Given the active gym has 250 members
    When the user navigates to "/members"
    Then the page should display a table with 20 members per page
    And show columns: Name, Email, Phone, Status, Membership Plan, Join Date
    And show pagination controls (page 1 of 13)

  Scenario: Search members by name or email
    Given the user is on "/members"
    When they type "ahmed" in the search box
    Then the table should filter to show only members whose name or email contains "ahmed"
    And debounce the search by 300ms to avoid excessive API calls

  Scenario: Filter by membership status
    Given the user is on "/members"
    When they select "Active" from the status filter dropdown
    Then the table should display only members with status = "ACTIVE"
    And the URL should update to "/members?status=active" for shareability
```

#### Story 5.2: Create Member
* **As a** gym manager, **I want to** add a new member to my gym, **So that** they are registered in the system.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Create Member

  Scenario: Successfully register a new member
    Given the user clicks "Add Member" on "/members"
    When a form appears with fields:
      | Field            | Type   | Required | Validation               |
      | First Name       | text   | yes      | 1-50 chars               |
      | Last Name        | text   | yes      | 1-50 chars               |
      | Email            | email  | yes      | Valid email, unique per gym |
      | Phone            | tel    | no       | Valid phone format        |
      | Date of Birth    | date   | no       | Must be in the past      |
      | Gender           | select | no       | Male/Female/Other        |
      | Membership Plan  | select | yes      | From gym's active plans  |
      | Start Date       | date   | yes      | Today or future          |
      | Emergency Contact| text   | no       | Name + phone             |
    And they fill in required fields and click "Save"
    Then the member should be created with status "ACTIVE"
    And assigned to the currently active gym (gym_id)
    And a success toast should appear: "Member added successfully"

  Scenario: Duplicate email within same gym
    Given "ahmed@example.com" is already a member of "Gym Alpha"
    When the user tries to add another member with "ahmed@example.com" to "Gym Alpha"
    Then the system should display: "A member with this email already exists in this gym"
    And NOT create a duplicate record

  Scenario: Same email allowed across different gyms
    Given "ahmed@example.com" is a member of "Gym Alpha"
    When the user adds "ahmed@example.com" as a member of "Gym Beta"
    Then the system should allow it (email uniqueness is per-gym, not global)
```

#### Story 5.3: View & Edit Member Profile
* **As a** gym manager, **I want to** view and edit a member's profile, **So that** I can update their information or membership.
* **Priority**: 🔴 P0
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Member Profile

  Scenario: View member detail page
    Given the user clicks on member "Ahmed Emad" in the member list
    When they navigate to "/members/42"
    Then the page should display:
      - Personal info section (name, email, phone, DOB, gender)
      - Membership section (plan name, start date, expiry date, status)
      - Attendance history (last 10 check-ins with timestamps)
      - Billing summary (last 3 invoices/payments)

  Scenario: Update member status
    Given the user is on "/members/42" (status: ACTIVE)
    When they click "Freeze Membership"
    Then a confirmation dialog should appear
    When confirmed, the member status should change to "FROZEN"
    And check-in should be blocked for this member
    And a success toast: "Membership frozen"
```

#### Story 5.4: Member Status Lifecycle
* **As a** system, **I need to** enforce the member status state machine, **So that** members transition through valid states only.
* **Priority**: 🔴 P0

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : Member Created
    ACTIVE --> FROZEN : Freeze Membership
    ACTIVE --> EXPIRED : Plan End Date Passed
    ACTIVE --> CANCELLED : Cancel by Admin
    FROZEN --> ACTIVE : Unfreeze
    FROZEN --> CANCELLED : Cancel
    EXPIRED --> ACTIVE : Renew Plan
    EXPIRED --> CANCELLED : Cancel
    CANCELLED --> [*] : Soft Delete (archived)
    CANCELLED --> ACTIVE : Reactivate (new plan)
```

```gherkin
Feature: Member Status Transitions

  Scenario Outline: Valid status transitions
    Given a member with current status "<current>"
    When the admin sets the status to "<target>"
    Then the system should accept the transition
    And update the member's status to "<target>"
    And log the status change in the audit trail

    Examples:
      | current   | target    |
      | ACTIVE    | FROZEN    |
      | ACTIVE    | CANCELLED |
      | FROZEN    | ACTIVE    |
      | FROZEN    | CANCELLED |
      | EXPIRED   | ACTIVE    |
      | EXPIRED   | CANCELLED |
      | CANCELLED | ACTIVE    |

  Scenario: Invalid status transition
    Given a member with current status "EXPIRED"
    When the admin attempts to set the status to "FROZEN"
    Then the system should reject the transition
    And display: "Cannot freeze an expired membership. Renew first."
```

---

### Epic 6: Attendance & Booking
**Description**: Track member check-ins, support manual and QR check-in flows, and display attendance data.

#### Story 6.1: Manual Check-in
* **As a** front-desk staff member, **I want to** check in a member by searching their name or scanning their QR code, **So that** attendance is recorded.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Manual Check-in

  Scenario: Check-in by name search
    Given the staff member is on "/attendance"
    When they type "Ahmed" in the check-in search box
    Then a dropdown should display matching members: "Ahmed Emad (Active), Ahmed Hassan (Frozen)"
    When they select "Ahmed Emad"
    Then the system should record a check-in with timestamp = now
    And display a green confirmation: "✅ Ahmed Emad checked in"
    And update Today's Check-in count on the dashboard

  Scenario: Block check-in for frozen member
    Given "Ahmed Hassan" has status "FROZEN"
    When the staff selects "Ahmed Hassan" for check-in
    Then the system should display: "❌ Cannot check in — membership is frozen"
    And NOT record the check-in

  Scenario: Prevent duplicate check-in within 1 hour
    Given "Ahmed Emad" checked in 30 minutes ago
    When the staff attempts to check in "Ahmed Emad" again
    Then the system should display: "⚠️ Already checked in at 10:30 AM"
    And NOT record a duplicate check-in
```

#### Story 6.2: Attendance History
* **As a** gym manager, **I want to** view attendance records by date range, **So that** I can analyze gym utilization.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Attendance History

  Scenario: View today's attendance log
    Given the user is on "/attendance"
    Then a table should display all check-ins for today
    With columns: Member Name, Check-in Time, Check-out Time (if applicable), Duration
    And sorted by check-in time (most recent first)

  Scenario: Filter attendance by date range
    Given the user selects date range "Apr 1, 2026" to "Apr 7, 2026"
    When the filter is applied
    Then the table should show only check-ins within that range
    And display a summary: "Total check-ins: 312 | Unique members: 98"
```

---

### Epic 7: Billing & Subscriptions
**Description**: Manage subscription plans, assign plans to members, and track payment status.

#### Story 7.1: Manage Subscription Plans
* **As a** gym owner, **I want to** create and manage subscription plans (e.g., Monthly, Annual, Pay-per-visit), **So that** I can define what members pay for.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Subscription Plan Management

  Scenario: Create a new subscription plan
    Given the owner navigates to "/billing/plans"
    When they click "Add Plan" and fill in:
      | Field       | Value       |
      | Plan Name   | Monthly Pro |
      | Price       | 299.00      |
      | Currency    | EGP         |
      | Duration    | 30 (days)   |
      | Description | Full access |
    And click "Save"
    Then the plan should be created and appear in the plans list
    And be available for member assignment

  Scenario: Edit an existing plan
    Given the plan "Monthly Basic" exists with price = 199.00
    When the owner changes the price to 249.00 and saves
    Then the plan's price should be updated
    And members currently on "Monthly Basic" should NOT be affected until renewal

  Scenario: Deactivate a plan
    Given the plan "Trial Week" exists
    When the owner sets its status to "Inactive"
    Then "Trial Week" should no longer be selectable when adding new members
    But members currently on this plan should remain active until expiry
```

#### Story 7.2: Member Billing Overview
* **As a** gym manager, **I want to** see each member's billing status (active plan, next payment, overdue amount), **So that** I can track revenue and follow up on payments.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Billing Overview

  Scenario: Display billing summary
    Given the user navigates to "/billing"
    Then the page should display a table of all members with:
      | Column        | Description                                |
      | Member Name   | Full name + link to profile                |
      | Plan          | Current subscription plan name             |
      | Status        | Paid / Overdue / Pending                   |
      | Amount        | Plan price                                 |
      | Next Due      | Next payment date                          |
      | Last Payment  | Date of last successful payment            |

  Scenario: Highlight overdue members
    Given a member's payment is more than 7 days overdue
    When the billing page loads
    Then that member's row should be highlighted in red/warning color
    And the overdue count should appear in a badge on the sidebar "Billing" nav item
```

---

### Epic 8: Settings & Users
**Description**: System configuration, user management, and role assignment.

#### Story 8.1: User Management
* **As a** gym owner, **I want to** invite and manage staff users (assign roles, remove access), **So that** my team has appropriate access.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: User Management

  Scenario: Invite a new user
    Given the owner is on "/settings/users"
    When they click "Invite User" and fill in:
      | Field | Value                |
      | Email | sara@omnigym.com     |
      | Role  | MANAGER              |
      | Gym   | Gym Alpha            |
    And click "Send Invitation"
    Then an invitation email should be sent (or queued)
    And the user should appear in the list with status "Pending"
    And upon accepting, the user should have MANAGER access to Gym Alpha only

  Scenario: Change a user's role
    Given "Sara" has the "MANAGER" role
    When the owner changes her role to "STAFF"
    Then Sara's access should be immediately restricted to STAFF-level permissions
    And her active session should reflect the new role on next API call

  Scenario: Remove a user
    Given the owner clicks "Remove" on user "Omar"
    When they confirm deletion
    Then Omar's access should be revoked immediately
    And his session should be invalidated
    And he should be removed from the users list
```

#### Story 8.2: Profile Settings
* **As a** logged-in user, **I want to** update my profile information, **So that** my account details are current.
* **Priority**: 🟡 P1
* **Acceptance Criteria (Gherkin)**:

```gherkin
Feature: Profile Settings

  Scenario: Update display name
    Given the user is on "/settings"
    When they update their display name to "Ahmed Emad"
    And click "Save"
    Then the header should immediately reflect the new name
    And a success toast should appear: "Profile updated"
```

---

## 4. Process Workflows (BPMN)

### 4.1 Member Registration Flow

```mermaid
flowchart TD
    A([Admin opens /members]) --> B{Click Add Member?}
    B -- Yes --> C[Display Member Form]
    C --> D{All required fields valid?}
    D -- No --> E[Show validation errors]
    E --> C
    D -- Yes --> F{Email unique in this gym?}
    F -- No --> G[Show duplicate error]
    G --> C
    F -- Yes --> H[POST /api/members]
    H --> I{API Response 201?}
    I -- Yes --> J[Show success toast]
    J --> K[Redirect to member list]
    I -- No --> L[Show API error message]
    L --> C
```

### 4.2 Attendance Check-in Flow

```mermaid
flowchart TD
    A([Staff opens /attendance]) --> B[Search member by name]
    B --> C{Member found?}
    C -- No --> D[Show "No results"]
    C -- Yes --> E{Member status = ACTIVE?}
    E -- No --> F["Show: Cannot check in — status = {status}"]
    E -- Yes --> G{Already checked in within 1 hour?}
    G -- Yes --> H["Show: Already checked in at {time}"]
    G -- No --> I["POST /api/attendance/checkin"]
    I --> J{API Response 201?}
    J -- Yes --> K["✅ Show: {name} checked in"]
    K --> L[Update dashboard check-in count]
    J -- No --> M[Show API error]
```

### 4.3 Gym Tenant Switching Flow

```mermaid
flowchart TD
    A([User clicks tenant switcher]) --> B[Display gym dropdown]
    B --> C{Selected "All Gyms"?}
    C -- Yes --> D[Set context = aggregate mode]
    D --> E[Refresh all page data with cross-gym aggregation]
    C -- No --> F[Set context = selected gym_id]
    F --> G["Store active gym_id in session/cookie"]
    G --> H[Refetch current page data with new gym_id filter]
    H --> I[Update header to show selected gym name]
```

### 4.4 Member Status State Machine

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : Created with plan
    ACTIVE --> FROZEN : Admin freezes
    ACTIVE --> EXPIRED : Plan end date reached (cron)
    ACTIVE --> CANCELLED : Admin cancels
    FROZEN --> ACTIVE : Admin unfreezes
    FROZEN --> CANCELLED : Admin cancels
    EXPIRED --> ACTIVE : Admin renews / assigns new plan
    EXPIRED --> CANCELLED : Admin cancels
    CANCELLED --> ACTIVE : Admin reactivates with new plan
    CANCELLED --> [*] : Permanently archived
```

---

## 5. Non-Functional Requirements (NFRs)

| ID | Category | Requirement | Success Metric |
|----|----------|------------|----------------|
| NFR-01 | **Performance** | API response time (P95) | < 300ms (MVP), < 200ms (v1.1) |
| NFR-02 | **Performance** | Dashboard page load (FCP) | < 1.5 seconds |
| NFR-03 | **Performance** | Member list pagination | 20 items/page, server-side cursor pagination |
| NFR-04 | **Security** | Authentication | OAuth2/OIDC — no custom auth (Constitution §3) |
| NFR-05 | **Security** | Data Isolation | PostgreSQL RLS on every tenant-scoped table |
| NFR-06 | **Security** | Input Validation | Zod validation on ALL user-facing fields (Constitution §3) |
| NFR-07 | **Security** | No PII in Logs | All log output must mask email, phone, name (Constitution §3) |
| NFR-08 | **Security** | CORS | Per-environment configuration; never `*` in production |
| NFR-09 | **Security** | Rate Limiting | 100 req/min per user on all API endpoints |
| NFR-10 | **Scalability** | Concurrent Users | Support 500 concurrent admin sessions (MVP) |
| NFR-11 | **Scalability** | Data Volume | 100 gyms × 500 members = 50,000 member records, sub-200ms queries |
| NFR-12 | **Availability** | Uptime SLA | 99.5% (MVP), 99.9% (v1.1) |
| NFR-13 | **Usability** | Responsive Design | Fully functional on 768px+ (tablet) and 1280px+ (desktop) |
| NFR-14 | **Usability** | Accessibility | WCAG 2.1 AA — keyboard navigation, screen reader labels |
| NFR-15 | **Maintainability** | Code Coverage | > 85% (unit + integration combined) — Constitution §1 |
| NFR-16 | **Maintainability** | TypeScript | Strict mode — no `any` types — Constitution §1 |

---

## 6. Data Requirements

### 6.1 Key Entities

| Entity | Description | Estimated Rows (1 Year, 100 Gyms) |
|--------|------------|:---:|
| `gym` | Tenant/location record | 100 |
| `user` | Admin/staff account | 500 |
| `user_gym` | User ↔ Gym assignment (many-to-many with role) | 800 |
| `member` | Gym member profile | 50,000 |
| `membership` | Active plan assignment for a member | 55,000 (includes renewals) |
| `subscription_plan` | Plan definition (Monthly, Annual, etc.) | 500 |
| `attendance` | Check-in records | 2,000,000 |
| `invoice` | Billing records | 600,000 |
| `payment` | Payment transactions | 500,000 |

### 6.2 Simplified Data Model (ERD)

```mermaid
erDiagram
    GYM ||--o{ MEMBER : "has"
    GYM ||--o{ SUBSCRIPTION_PLAN : "defines"
    GYM ||--o{ USER_GYM : "assigned via"
    USER ||--o{ USER_GYM : "belongs to"
    MEMBER ||--o{ MEMBERSHIP : "subscribes"
    MEMBER ||--o{ ATTENDANCE : "checks in"
    MEMBER ||--o{ INVOICE : "billed"
    SUBSCRIPTION_PLAN ||--o{ MEMBERSHIP : "assigned as"
    INVOICE ||--o{ PAYMENT : "paid by"

    GYM {
        uuid id PK
        string name
        string address
        string city
        string phone
        string email
        string operating_hours
        enum status "ACTIVE | INACTIVE"
        timestamp created_at
        timestamp deleted_at "nullable, soft-delete"
    }

    USER {
        uuid id PK
        string email "unique"
        string name
        string avatar_url
        string auth_provider_id "OIDC sub"
        timestamp created_at
    }

    USER_GYM {
        uuid user_id FK
        uuid gym_id FK
        enum role "OWNER | MANAGER | STAFF"
        timestamp assigned_at
    }

    MEMBER {
        uuid id PK
        uuid gym_id FK
        string first_name
        string last_name
        string email
        string phone
        date date_of_birth
        enum gender "MALE | FEMALE | OTHER"
        enum status "ACTIVE | FROZEN | EXPIRED | CANCELLED"
        string emergency_contact
        timestamp created_at
        timestamp updated_at
    }

    SUBSCRIPTION_PLAN {
        uuid id PK
        uuid gym_id FK
        string name
        decimal price
        string currency
        int duration_days
        string description
        boolean is_active
        timestamp created_at
    }

    MEMBERSHIP {
        uuid id PK
        uuid member_id FK
        uuid plan_id FK
        date start_date
        date end_date
        enum status "ACTIVE | EXPIRED | CANCELLED"
        timestamp created_at
    }

    ATTENDANCE {
        uuid id PK
        uuid member_id FK
        uuid gym_id FK
        timestamp check_in_at
        timestamp check_out_at "nullable"
    }

    INVOICE {
        uuid id PK
        uuid member_id FK
        uuid gym_id FK
        uuid membership_id FK
        decimal amount
        string currency
        enum status "PENDING | PAID | OVERDUE | CANCELLED"
        date due_date
        date paid_date "nullable"
        timestamp created_at
    }

    PAYMENT {
        uuid id PK
        uuid invoice_id FK
        decimal amount
        string payment_method
        string transaction_id
        timestamp paid_at
    }
```

### 6.3 Retention Policy

| Data Type | Retention | Reason |
|-----------|----------|--------|
| Member records | Indefinite (soft-delete) | Business continuity |
| Attendance logs | 2 years | Performance analysis |
| Invoices/Payments | 7 years | Financial compliance |
| Application logs | 90 days | Debugging |
| Session data | 24 hours | Security |

---

## 7. Assumptions & Risks

### 7.1 Assumptions

| # | Assumption | Impact if Wrong |
|---|-----------|----------------|
| A-01 | Gym operators have internet access at all times | Offline mode needed (significant scope) |
| A-02 | English-only for MVP | i18n effort if Arabic/other languages needed early |
| A-03 | Manual payment tracking (no gateway integration in MVP) | Lower automation; operators track payments manually |
| A-04 | Max 10 gyms per owner in MVP | Schema supports more, but UI optimized for ≤10 |
| A-05 | One timezone per deployment (not per-gym) | Need timezone handling if gyms span regions |
| A-06 | Email uniqueness is per-gym, not global | Same person can be a member of multiple gyms |

### 7.2 Risks

| # | Risk | Severity | Mitigation |
|---|------|:---:|------------|
| R-01 | Multi-tenant data leak (Gym A sees Gym B data) | 🔴 Critical | PostgreSQL RLS + automated RLS tests in CI |
| R-02 | Session hijacking / auth bypass | 🔴 Critical | Managed OIDC provider; HTTP-only cookies; CSP headers |
| R-03 | Performance drops with 2M+ attendance rows | 🟡 Medium | Composite indexes on (gym_id, check_in_at); pagination |
| R-04 | Operators resist switching from spreadsheets | 🟡 Medium | CSV import in v1.1; onboarding wizard; in-context help |

---

## 8. Clarifications
`Resolved: 2026-04-10 | Phase 1b — Structured Clarification`

> All decisions below are **binding** for Phase 2 (Architecture) and Phase 4 (Implementation). Any deviation requires a new clarification cycle.

### CLR-01: Auth Provider → **NextAuth.js v5 (Auth.js)**
* **Decision**: Self-hosted OAuth2/OIDC via NextAuth.js v5 (Auth.js).
* **Rationale**: Zero vendor cost. Custom RBAC built on the `user_gym` junction table with role column. Full control over session management. Constitution §3 compliant (OAuth2/OIDC, no custom auth schemes).
* **Impact**: No external auth dependency. Session strategy = JWT + HTTP-only cookie. RBAC middleware is custom (role checked per-request from `user_gym`).

### CLR-02: Repository Strategy → **Monorepo (Turborepo)**
* **Decision**: Single monorepo using Turborepo.
* **Rationale**: 1-3 dev team benefits from shared types, single CI pipeline, atomic PRs. Zod schemas shared between API validation and frontend forms. Prisma types auto-available to all packages.
* **Impact**: Project structure = `apps/web` (Next.js) + `packages/db` (Prisma) + `packages/shared` (Zod schemas, types, utils).

### CLR-03: Backend Architecture → **Next.js Route Handlers (MVP)**
* **Decision**: Use Next.js 15 Route Handlers (App Router API routes) instead of standalone NestJS for MVP.
* **Rationale**: 6 CRUD pages with Prisma + Zod = ideal for Route Handlers. Single `npm run dev`. One deployment target (Vercel). NestJS migration path documented in SAD for when API surface exceeds ~30 endpoints.
* **Impact**: No separate backend server. All API endpoints live under `app/api/`. Server Actions used for mutations where appropriate. Prisma client initialized in `packages/db`.

### CLR-04: Tenant Context → **Secure HTTP-only Cookie (`active_gym_id`)**
* **Decision**: Store active gym ID as a secure, HTTP-only cookie.
* **Rationale**: Automatic on every fetch (no custom headers needed). Persists across page reloads and tab switches. Server-side middleware reads it and sets PostgreSQL RLS session variable. No tenant ID in URLs (security).
* **Impact**: Middleware at `middleware.ts` reads cookie → sets RLS context. Tenant switcher UI sets cookie via a `/api/tenant/switch` endpoint. Dashboard "All Gyms" mode uses a special sentinel value (e.g., `all`).

### CLR-05: Currency → **Per-gym Currency**
* **Decision**: Each gym sets its own currency (stored on the `gym` entity, default: EGP).
* **Rationale**: Minimal extra effort (one column). Plans inherit the gym's currency. No conversion logic — display formatting only. Opens market flexibility without architectural changes.
* **Impact**: `gym.currency` column added (VARCHAR, default 'EGP'). `subscription_plan` inherits gym currency. Invoice amounts displayed with gym's currency symbol. Frontend uses `Intl.NumberFormat` for locale-aware formatting.

### CLR-06: "All Gyms" Aggregate → **Dashboard KPIs Only (MVP)**
* **Decision**: "All Gyms" mode aggregates data ONLY on the Dashboard page. All other pages (Members, Attendance, Billing, Settings) require a specific gym to be selected.
* **Rationale**: Cross-gym member lists require bypassing single-tenant RLS policies — security and performance risk. Dashboard KPI aggregation is simple (SUM/COUNT across gym_ids the user owns). Matches industry standard (e.g., Shopify multi-store).
* **Impact**: Dashboard API has an `aggregate` mode when `active_gym_id = 'all'`. Other pages show "Please select a gym" prompt if no specific gym is active. Tenant switcher shows "All Gyms" option only when user has 2+ gyms.

### CLR-07: QR Code Check-in → **Deferred (Manual Only for MVP)**
* **Decision**: MVP implements manual name-search check-in only. QR code check-in is deferred to Sprint 3.
* **Rationale**: Manual check-in validates the core attendance flow without camera integration or QR generation libraries. Reduces Sprint 1-2 scope significantly.
* **Impact**: Story 6.1 updated — remove QR references from MVP acceptance criteria. QR generation + scanning moved to "Should Have" (S-07) in STRATEGY.md.

### CLR-08: MVP Deployment → **Vercel**
* **Decision**: Deploy MVP to Vercel (Next.js native platform).
* **Rationale**: Zero-config deployment for Next.js. Free tier covers MVP load. Vercel Postgres (powered by Neon) for the database. Automatic preview deployments for PRs. Move to Docker + VPS when NestJS is introduced.
* **Impact**: No Dockerfile needed for MVP. CI/CD = Vercel's built-in pipeline (push to main → auto-deploy). Environment variables managed in Vercel dashboard. Docker configuration prepared in SAD for v1.1 migration.

---

### Clarification Summary Matrix

| # | Question | Decision | Scope Impact |
|---|---------|----------|:---:|
| CLR-01 | Auth Provider | NextAuth.js v5 | No vendor cost; custom RBAC |
| CLR-02 | Repo Strategy | Monorepo (Turborepo) | Shared types; single CI |
| CLR-03 | Backend | Next.js Route Handlers | No separate server; single deploy |
| CLR-04 | Tenant Context | HTTP-only Cookie | Auto on every request; secure |
| CLR-05 | Currency | Per-gym | `gym.currency` column |
| CLR-06 | "All Gyms" | Dashboard KPIs only | Other pages → single gym required |
| CLR-07 | QR Check-in | Deferred to Sprint 3 | MVP = manual check-in only |
| CLR-08 | Deployment | Vercel | Zero-config; free tier |

---

> *@team-orchestrator, Clarifications recorded in BRD.md §8. Phase 1 complete. Ready to proceed to Phase 2: Plan & Design.*
