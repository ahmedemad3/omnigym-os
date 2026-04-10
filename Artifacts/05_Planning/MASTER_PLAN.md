# OmniGym OS - Master Project Plan

`Version 1.0` | `Author: @persona-project-manager`
`Phase: 3 (Master Planning)`

---

## 1. Executive Summary

This Master Plan orchestrates the delivery of the **OmniGym OS** SaaS platform. The project is structured into **2-week Agile sprints**. In strict accordance with `CONSTITUTION.md` Section 5, **Sprint 1 encapsulates the core MVP**, while Sprint 2 completes the operational feature set for the MVP release. 

**Velocity Estimation:** 
- Assumed capacity: 40 Story Points per Sprint
- Team: 1 Frontend Engineer, 1 Backend Engineer, QA/DevOps shared.

---

## 2. Sprint Dependency DAG

```mermaid
graph TD
    S1[Sprint 1: Core MVP & Tenant Identity] --> S2[Sprint 2: Operational CRM & Billing]
    S2 --> S3[Sprint 3: Advanced Features & Polish]
    
    subgraph "Sprint 1"
    Auth[Epic 1: Auth & RBAC] --> Gym[Epic 4: Gym CRUD]
    Gym --> Layout[Epic 2: Admin Layout]
    end
    
    subgraph "Sprint 2"
    Gym --> Member[Epic 5: Members & CRM]
    Member --> Plan[Epic 7: Plans & Billing]
    Member --> Attend[Epic 6: Attendance]
    Attend & Plan --> Dash[Epic 3: Dashboard KPIs]
    end
```

---

## 3. Sprint Breakdown

### Sprint 1: Core MVP & Tenant Identity (Weeks 1-2)
**Goal:** Deliver a secure, multi-tenant foundation where admins can log in, switch contexts between gyms, and manage their gym locations.

| ID | Feature | Priority | Est. Points |
|----|---------|----------|-------------|
| MVP-01 | Auth, Session, & Logout (OIDC) | 🔴 P0 | 8 |
| MVP-08 | RBAC Framework (Owner/Manager/Staff) | 🔴 P0 | 5 |
| MVP-03 | Gym Tenant CRUD & Setup | 🔴 P0 | 8 |
| MVP-02 | Responsive Admin Shell & Tenant Switcher | 🔴 P0 | 8 |
| MVP-08b | User Settings & Profile | 🟡 P1 | 5 |

**Sprint 1 Success Criteria (Definition of Done):**
- [ ] Users can securely log in via OIDC and have RBAC enforced.
- [ ] NextAuth.js v5 middleware successfully blocks unauthenticated access.
- [ ] Owners can create, edit, and deactivate gyms.
- [ ] The Tenant Context Switcher successfully updates the `gym_id` session context.
- [ ] RLS (Row Level Security) is fully operational for the `gym` and `user_gym` tables.
- [ ] >85% Test Coverage on all shipped code.

---

### Sprint 2: operational CRM & Billing (Weeks 3-4)
**Goal:** Enable gym operators to manage their members, track attendance, assign subscription plans, and view real-time business KPIs.

| ID | Feature | Priority | Est. Points |
|----|---------|----------|-------------|
| MVP-07 | Subscription Plans CRUD (Billing specs) | 🔴 P0 | 5 |
| MVP-05 | Member CRM (List, Search, Create, Profiles) | 🔴 P0 | 13 |
| MVP-05b | Member Status State Machine (Active/Frozen/Exp) | 🔴 P0 | 8 |
| MVP-06 | Attendance Check-in & History | 🟡 P1 | 8 |
| MVP-04 | Dashboard KPI Cards (Aggregating Sprint 2 data) | 🔴 P0 | 5 |

**Sprint 2 Success Criteria (Definition of Done):**
- [ ] Admins can create and edit subscription plans.
- [ ] Members can be registered, assigned plans, and their states transitioned.
- [ ] Staff can perform manual check-ins that respect the state machine (e.g. blocking frozen members).
- [ ] Dashboard accurately pulls aggregated KPI metrics based on the active Tenant Context.
- [ ] `CONSTITUTION.md` rules remain enforced (>85% coverage, zero lint warnings).

---

### Sprint 3: Polish & Future Horizons (Weeks 5-6)
**Goal:** Post-MVP enhancements, audit trails, and preparation for advanced features (payments, reports).

| Epic | Feature | Priority | Status |
|------|---------|----------|--------|
| Epic 3 | Activity Feed (Dashboard) | 🟡 P1 | Planned |
| Future | CSV Member Import | 🟢 P2 | Planned |
| Future | Invoice Generation | 🟢 P2 | Planned |
| Tech | Observability Polish (Grafana Dashboards) | 🟢 P2 | Planned |

**Sprint 3 Success Criteria:**
- [ ] Activity feed implemented via real-time hooks/WebSockets or polling.
- [ ] System is ready for integration with external payment gateways (Stripe/PayTabs).

---

## 4. Risks & Mitigations

| Risk | Impact | Mitigation Strategy |
|------|--------|---------------------|
| RLS Context Leakage | High | Strict integration testing on `tenant/switch` context using Testcontainers. |
| Scope Creep on Dashboards | Medium | Lock MVP Dashboard to explicitly the 4 defined KPIs & mock the feed if needed. |
| Test Coverage drop | Medium | CI pipeline block if SonarQube/Jest reports <85% coverage. |

---

> *@team-orchestrator, Phase 3 Master Plan initialized. Awaiting user approval to proceed with Sprint 1 Backlog.*
