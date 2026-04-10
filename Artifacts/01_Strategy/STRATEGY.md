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
