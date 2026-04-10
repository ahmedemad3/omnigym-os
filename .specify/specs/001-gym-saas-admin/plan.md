# System Architecture Document (SAD)
`Version 1.0 — 2026-04-10 | Author: @principal-architect-authority`
`Sources: STRATEGY.md, BRD.md (with §8 Clarifications)`

---

## 1. Executive Summary

OmniGym OS is a multi-tenant SaaS admin dashboard for gym operators. This SAD defines the system architecture for the MVP (Sprints 1-2), incorporating all 8 clarification decisions from BRD §8.

**Architecture Style**: Modular Monolith (Next.js App Router)
**Multi-Tenancy**: Shared DB + Row-Level Security (RLS)
**Deployment**: Vercel (serverless edge)

---

## 2. C4 Diagrams

### 2.1 Context Diagram (Level 1)

```mermaid
C4Context
    title OmniGym OS — System Context

    Person(gymOwner, "Gym Owner/Admin", "Manages gyms, members, billing")
    Person(gymStaff, "Gym Staff", "Checks in members, views attendance")

    System(omniGym, "OmniGym OS", "Multi-tenant SaaS admin dashboard for gym management")

    System_Ext(authProvider, "OAuth2/OIDC Provider", "Google/GitHub via NextAuth.js v5")
    System_Ext(emailService, "Email Service", "Transactional emails (v1.1)")
    System_Ext(vercel, "Vercel Platform", "Hosting, Edge Network, Serverless Functions")
    System_Ext(neonDb, "Neon (Vercel Postgres)", "PostgreSQL 16+ managed database")

    Rel(gymOwner, omniGym, "Uses", "HTTPS")
    Rel(gymStaff, omniGym, "Uses", "HTTPS")
    Rel(omniGym, authProvider, "Authenticates via", "OAuth2/OIDC")
    Rel(omniGym, neonDb, "Reads/Writes", "Prisma ORM / SQL")
    Rel(omniGym, vercel, "Deployed on", "Git push → auto-deploy")
    Rel(omniGym, emailService, "Sends notifications (v1.1)", "SMTP/API")
```

### 2.2 Container Diagram (Level 2)

```mermaid
C4Container
    title OmniGym OS — Container Diagram

    Person(user, "Admin User")

    System_Boundary(omnigym, "OmniGym OS (Monorepo)") {
        Container(nextApp, "Next.js 15 App", "React 19, TypeScript", "SSR pages + Route Handler APIs")
        Container(middleware, "Auth Middleware", "NextAuth.js v5", "JWT validation, RBAC, tenant context")
        Container(prismaClient, "Prisma ORM", "TypeScript", "Type-safe database access layer")
        ContainerDb(postgres, "PostgreSQL 16+", "Neon / Vercel Postgres", "Multi-tenant with RLS")
        Container(redis, "Redis", "Upstash Redis", "Session cache, rate limiting (v1.1)")
    }

    Rel(user, nextApp, "HTTPS", "Browser")
    Rel(nextApp, middleware, "Every request")
    Rel(middleware, prismaClient, "Role/tenant lookup")
    Rel(nextApp, prismaClient, "CRUD operations")
    Rel(prismaClient, postgres, "SQL queries with RLS")
    Rel(middleware, redis, "Session Cache (v1.1)")
```

### 2.3 Component Diagram (Level 3) — Next.js App

```mermaid
C4Component
    title Next.js 15 App — Component Diagram

    Container_Boundary(app, "apps/web") {
        Component(pages, "Page Components", "React 19 Server Components", "6 admin pages + auth pages")
        Component(layouts, "Layout System", "Root Layout + Admin Layout", "Sidebar, Header, Tenant Switcher")
        Component(routeHandlers, "Route Handlers", "app/api/*", "REST API endpoints for all CRUD")
        Component(serverActions, "Server Actions", "use server", "Form mutations (create/update)")
        Component(authModule, "Auth Module", "NextAuth.js v5", "Login, session, JWT, callbacks")
        Component(tenantMiddleware, "Tenant Middleware", "middleware.ts", "Read gym cookie, set RLS context")
        Component(providers, "Client Providers", "React Context", "Session, Theme, Toast, TanStack Query")
    }

    Container_Boundary(packages, "packages/") {
        Component(dbPackage, "packages/db", "Prisma 6", "Schema, client, migrations, seed")
        Component(sharedPackage, "packages/shared", "TypeScript", "Zod schemas, types, utils, constants")
    }

    Rel(pages, routeHandlers, "Client fetches via TanStack Query")
    Rel(pages, serverActions, "Form submissions")
    Rel(routeHandlers, dbPackage, "Prisma queries")
    Rel(serverActions, dbPackage, "Prisma mutations")
    Rel(routeHandlers, sharedPackage, "Zod validation")
    Rel(tenantMiddleware, authModule, "Validate session")
```

---

## 3. Tech Stack (Finalized per CLR decisions)

| Layer | Technology | Version | Justification |
|-------|-----------|---------|---------------|
| **Framework** | Next.js (App Router) | 15.x | CLR-03: Route Handlers for MVP; SSR + API in one |
| **UI Library** | React | 19.x | Constitution §4 default |
| **Language** | TypeScript | 5.x+ | Constitution §1: strict mode, no `any` |
| **State Mgmt** | Zustand (client) + TanStack Query (server) | latest | Lightweight client state + server cache |
| **Component Library** | shadcn/ui + Radix Primitives | latest | Accessible, composable, no vendor lock-in |
| **Styling** | Tailwind CSS | 4.x | Utility-first; pairs with shadcn/ui |
| **Validation** | Zod | 3.x | Constitution §3: input validation on ALL fields |
| **Auth** | NextAuth.js v5 (Auth.js) | 5.x | CLR-01: self-hosted OIDC, JWT sessions |
| **ORM** | Prisma | 6.x | Type-safe, auto-generated client, migrations |
| **Database** | PostgreSQL (Neon) | 16+ | Constitution §4; multi-tenant RLS |
| **Monorepo** | Turborepo | latest | CLR-02: shared types, single CI |
| **Package Manager** | pnpm | 9.x | Fast, disk-efficient, workspace-native |
| **Testing** | Vitest + Playwright | latest | Constitution §2: unit + E2E |
| **Deployment** | Vercel | — | CLR-08: zero-config Next.js hosting |
| **Charts** | Recharts | latest | Dashboard KPI visualizations (Sprint 3) |

---

## 4. Architecture Decisions

### ADR-001: Modular Monolith over Microservices
**Status**: Accepted
**Context**: MVP has 6 pages, ~20 API endpoints, 1-3 developers.
**Decision**: Deploy as a single Next.js application (modular monolith). Domain logic organized by feature modules but deployed as one unit.
**Consequences**: Simpler ops, faster development. Extract services later if scale demands.

### ADR-002: Row-Level Security for Multi-Tenancy
**Status**: Accepted
**Context**: Multiple gym tenants share one database. We need data isolation.
**Decision**: PostgreSQL RLS policies on all tenant-scoped tables. Middleware sets `app.current_gym_id` session variable on every request.
**Consequences**: DB-level isolation (not application-level). Every query is automatically filtered. Cannot accidentally leak cross-tenant data even if application code has bugs.

### ADR-003: Next.js Route Handlers over NestJS
**Status**: Accepted (CLR-03)
**Context**: MVP scope = 6 CRUD pages. NestJS adds separate server, deployment complexity.
**Decision**: Use Next.js Route Handlers for all API endpoints in MVP.
**Migration Path**: When API surface exceeds ~30 endpoints or requires WebSockets/queue workers, extract to NestJS. Prisma client and Zod schemas are already in shared packages — migration is straightforward.

### ADR-004: Cookie-based Tenant Context
**Status**: Accepted (CLR-04)
**Context**: Need to transmit active gym ID on every request transparently.
**Decision**: `active_gym_id` stored as HTTP-only, Secure, SameSite=Lax cookie.
**Consequences**: Automatic on every fetch. Middleware reads it, sets RLS context. No custom headers or URL params needed.

---

## 5. Multi-Tenancy Architecture

### 5.1 RLS Flow

```mermaid
sequenceDiagram
    participant Browser
    participant Middleware
    participant RouteHandler
    participant Prisma
    participant PostgreSQL

    Browser->>Middleware: Request + Cookie (active_gym_id=uuid-123)
    Middleware->>Middleware: Validate JWT session
    Middleware->>Middleware: Read active_gym_id from cookie
    Middleware->>Middleware: Verify user has access to gym_id (user_gym check)
    Middleware->>RouteHandler: Attach { userId, gymId, role } to request context

    RouteHandler->>Prisma: prisma.$executeRaw("SET app.current_gym_id = 'uuid-123'")
    RouteHandler->>Prisma: prisma.member.findMany() — NO where clause needed
    Prisma->>PostgreSQL: SELECT * FROM member — RLS auto-filters by gym_id
    PostgreSQL-->>Prisma: Only gym_id=uuid-123 rows
    Prisma-->>RouteHandler: Type-safe Member[]
    RouteHandler-->>Browser: JSON response
```

### 5.2 RLS Policy Example

```sql
-- Enable RLS on member table
ALTER TABLE member ENABLE ROW LEVEL SECURITY;

-- Create policy: users can only see rows for their active gym
CREATE POLICY tenant_isolation ON member
    USING (gym_id = current_setting('app.current_gym_id')::uuid);

-- "All Gyms" Dashboard aggregation:
-- Temporarily disable RLS for aggregate queries (admin must own all queried gyms)
-- Dashboard API validates ownership before running aggregate query WITHOUT RLS
```

### 5.3 Tenant Switcher Sequence

```mermaid
sequenceDiagram
    participant User
    participant TenantSwitcher
    participant SwitchAPI as "/api/tenant/switch"
    participant Cookie
    participant Page

    User->>TenantSwitcher: Select "Gym Beta"
    TenantSwitcher->>SwitchAPI: POST { gymId: "uuid-456" }
    SwitchAPI->>SwitchAPI: Validate user owns gym uuid-456
    SwitchAPI->>Cookie: Set active_gym_id = uuid-456 (HTTP-only)
    SwitchAPI-->>TenantSwitcher: 200 OK
    TenantSwitcher->>Page: router.refresh() — refetch all server components
    Page->>Page: All data now scoped to Gym Beta
```

---

## 6. Project Structure (Monorepo)

```
omnigym-os/                              # Turborepo root
├── apps/
│   └── web/                             # Next.js 15 App
│       ├── app/
│       │   ├── (auth)/                  # Auth layout group
│       │   │   ├── login/page.tsx
│       │   │   └── layout.tsx           # Minimal auth layout
│       │   ├── (dashboard)/             # Admin layout group
│       │   │   ├── layout.tsx           # Sidebar + Header + Tenant Switcher
│       │   │   ├── page.tsx             # Dashboard (/)
│       │   │   ├── gyms/
│       │   │   │   ├── page.tsx         # Gym list (/gyms)
│       │   │   │   └── [id]/page.tsx    # Gym detail (/gyms/[id])
│       │   │   ├── members/
│       │   │   │   ├── page.tsx         # Member list (/members)
│       │   │   │   └── [id]/page.tsx    # Member profile (/members/[id])
│       │   │   ├── attendance/
│       │   │   │   └── page.tsx         # Attendance & Check-in (/attendance)
│       │   │   ├── billing/
│       │   │   │   ├── page.tsx         # Billing overview (/billing)
│       │   │   │   └── plans/page.tsx   # Subscription plans (/billing/plans)
│       │   │   └── settings/
│       │   │       ├── page.tsx         # Profile settings (/settings)
│       │   │       ├── users/page.tsx   # User management (/settings/users)
│       │   │       └── roles/page.tsx   # Roles (v1.1) (/settings/roles)
│       │   ├── api/
│       │   │   ├── auth/[...nextauth]/  # NextAuth.js routes
│       │   │   ├── tenant/switch/       # POST: switch active gym
│       │   │   ├── gyms/               # GET, POST
│       │   │   │   └── [id]/           # GET, PATCH, DELETE
│       │   │   ├── members/            # GET, POST
│       │   │   │   └── [id]/           # GET, PATCH, DELETE
│       │   │   ├── attendance/
│       │   │   │   ├── route.ts        # GET (list), POST (check-in)
│       │   │   │   └── checkin/        # POST (dedicated check-in endpoint)
│       │   │   ├── billing/
│       │   │   │   ├── route.ts        # GET (overview)
│       │   │   │   └── plans/          # GET, POST, PATCH
│       │   │   ├── users/              # GET, POST, PATCH, DELETE
│       │   │   └── dashboard/
│       │   │       └── stats/          # GET (KPI aggregation)
│       │   ├── layout.tsx              # Root layout (providers)
│       │   └── globals.css             # Tailwind base
│       ├── components/
│       │   ├── ui/                     # shadcn/ui components
│       │   ├── layout/
│       │   │   ├── sidebar.tsx
│       │   │   ├── header.tsx
│       │   │   ├── tenant-switcher.tsx
│       │   │   └── user-menu.tsx
│       │   ├── dashboard/
│       │   │   ├── kpi-card.tsx
│       │   │   └── activity-feed.tsx
│       │   ├── gyms/
│       │   │   ├── gym-card.tsx
│       │   │   └── gym-form.tsx
│       │   ├── members/
│       │   │   ├── member-table.tsx
│       │   │   ├── member-form.tsx
│       │   │   └── member-status-badge.tsx
│       │   ├── attendance/
│       │   │   ├── checkin-search.tsx
│       │   │   └── attendance-table.tsx
│       │   ├── billing/
│       │   │   ├── billing-table.tsx
│       │   │   └── plan-form.tsx
│       │   └── settings/
│       │       ├── user-table.tsx
│       │       └── invite-form.tsx
│       ├── lib/
│       │   ├── auth.ts                 # NextAuth config
│       │   ├── prisma.ts              # Prisma client singleton
│       │   ├── tenant.ts             # Tenant context utilities
│       │   └── utils.ts              # Shared utilities (cn, formatCurrency)
│       ├── middleware.ts              # Auth + Tenant middleware
│       ├── next.config.ts
│       ├── tailwind.config.ts
│       └── tsconfig.json
│
├── packages/
│   ├── db/                            # Prisma package
│   │   ├── prisma/
│   │   │   ├── schema.prisma          # Database schema
│   │   │   ├── migrations/            # Prisma migrations
│   │   │   └── seed.ts                # Seed data (3 demo gyms)
│   │   ├── src/
│   │   │   ├── client.ts             # Prisma client export
│   │   │   └── rls.ts                # RLS helper functions
│   │   └── package.json
│   │
│   └── shared/                        # Shared types & validation
│       ├── src/
│       │   ├── schemas/               # Zod schemas
│       │   │   ├── gym.ts
│       │   │   ├── member.ts
│       │   │   ├── attendance.ts
│       │   │   ├── billing.ts
│       │   │   └── user.ts
│       │   ├── types/                 # TypeScript types (inferred from Zod)
│       │   │   └── index.ts
│       │   ├── constants/
│       │   │   ├── roles.ts           # OWNER, MANAGER, STAFF
│       │   │   └── statuses.ts        # Member statuses, invoice statuses
│       │   └── utils/
│       │       ├── currency.ts        # formatCurrency(amount, currency)
│       │       └── validation.ts      # Common validators (email, phone)
│       └── package.json
│
├── turbo.json                         # Turborepo pipeline config
├── pnpm-workspace.yaml                # pnpm workspace definition
├── package.json                       # Root package.json
├── .env.example                       # Environment template
├── .gitignore
└── README.md
```

---

## 7. API Contract Outline

> Full OpenAPI 3.1 spec will be produced in Phase 2, Step 5. Below is the endpoint summary.

### 7.1 Endpoint Map

| Method | Endpoint | Description | Auth | Roles |
|--------|----------|-------------|:---:|:---:|
| `POST` | `/api/auth/[...nextauth]` | NextAuth.js handler (login/logout/callback) | 🔓 | All |
| `POST` | `/api/tenant/switch` | Switch active gym (sets cookie) | 🔒 | Owner, Manager, Staff |
| `GET` | `/api/dashboard/stats` | KPI cards data (supports `?aggregate=true`) | 🔒 | Owner, Manager, Staff |
| `GET` | `/api/gyms` | List user's gyms | 🔒 | Owner |
| `POST` | `/api/gyms` | Create gym | 🔒 | Owner |
| `GET` | `/api/gyms/:id` | Get gym details | 🔒 | Owner |
| `PATCH` | `/api/gyms/:id` | Update gym | 🔒 | Owner |
| `DELETE` | `/api/gyms/:id` | Soft-delete gym | 🔒 | Owner |
| `GET` | `/api/members` | List members (paginated, searchable) | 🔒 | Owner, Manager |
| `POST` | `/api/members` | Create member | 🔒 | Owner, Manager |
| `GET` | `/api/members/:id` | Get member profile | 🔒 | Owner, Manager |
| `PATCH` | `/api/members/:id` | Update member | 🔒 | Owner, Manager |
| `PATCH` | `/api/members/:id/status` | Update member status (state machine) | 🔒 | Owner, Manager |
| `GET` | `/api/attendance` | List attendance records | 🔒 | Owner, Manager, Staff |
| `POST` | `/api/attendance/checkin` | Record check-in | 🔒 | Owner, Manager, Staff |
| `GET` | `/api/billing` | Billing overview (all members) | 🔒 | Owner, Manager |
| `GET` | `/api/billing/plans` | List subscription plans | 🔒 | Owner, Manager |
| `POST` | `/api/billing/plans` | Create subscription plan | 🔒 | Owner |
| `PATCH` | `/api/billing/plans/:id` | Update plan | 🔒 | Owner |
| `GET` | `/api/users` | List team users | 🔒 | Owner |
| `POST` | `/api/users/invite` | Invite user | 🔒 | Owner |
| `PATCH` | `/api/users/:id` | Update user role | 🔒 | Owner |
| `DELETE` | `/api/users/:id` | Remove user | 🔒 | Owner |

**Total: 23 endpoints** (within the ~30 limit for Route Handlers — see ADR-003)

---

## 8. Security Architecture

### 8.1 Auth Flow (NextAuth.js v5)

```mermaid
sequenceDiagram
    participant Browser
    participant NextJS as "Next.js (Middleware)"
    participant NextAuth as "NextAuth.js v5"
    participant OIDC as "Google/GitHub OIDC"
    participant DB as "PostgreSQL"

    Browser->>NextJS: GET /login
    NextJS->>NextAuth: signIn("google")
    NextAuth->>OIDC: Redirect to Google
    OIDC-->>NextAuth: Auth code + ID token
    NextAuth->>DB: Upsert user (email, name, auth_provider_id)
    NextAuth->>NextAuth: Generate JWT (userId, email, name)
    NextAuth->>Browser: Set session cookie (JWT, HTTP-only, Secure)
    Browser->>NextJS: Subsequent request + session cookie
    NextJS->>NextJS: middleware.ts: validate JWT, extract userId
    NextJS->>DB: Lookup user_gym for userId → get roles + gym access
    NextJS->>NextJS: Set request context { userId, gymId, role }
```

### 8.2 RBAC Middleware Pseudocode

```typescript
// middleware.ts
export async function middleware(request: NextRequest) {
  const session = await getToken({ req: request });
  if (!session) return redirect("/login");

  const gymId = request.cookies.get("active_gym_id")?.value;
  const path = request.nextUrl.pathname;

  // Route-level role check
  const routeConfig = ROUTE_PERMISSIONS[path]; // e.g., { roles: ["OWNER"] }
  if (routeConfig) {
    const userGym = await getUserGymRole(session.sub, gymId);
    if (!routeConfig.roles.includes(userGym.role)) {
      return new NextResponse("Forbidden", { status: 403 });
    }
  }

  // Set RLS context for database queries
  // (handled in API route/server component via Prisma middleware)
}
```

### 8.3 Security Checklist (Constitution §3)

| # | Security Control | Implementation |
|---|-----------------|----------------|
| 1 | OAuth2/OIDC only | NextAuth.js v5 — Google + GitHub providers |
| 2 | No PII in logs | Custom logger masks email, phone, name |
| 3 | Input validation | Zod on every API endpoint + every form |
| 4 | CORS | Vercel auto-manages; production = same-origin |
| 5 | Rate limiting | Vercel Edge rate limiting (MVP); Upstash Redis (v1.1) |
| 6 | Secrets management | Vercel env vars; never in code/git |
| 7 | CSP headers | `next.config.ts` security headers |
| 8 | SQL injection | Prisma parameterized queries (automatic) |
| 9 | XSS | React auto-escapes; CSP headers |
| 10 | CSRF | SameSite=Lax cookies; NextAuth CSRF token |

---

## 9. Data Architecture (ERD)

> Full database design (SCHEMA.sql + SEED_DATA.sql) will be produced by `@database-principal-authority` in Phase 2, Step 4. Below is the architectural ERD showing all entities, relationships, and key constraints.

### 9.1 Entity-Relationship Diagram

```mermaid
erDiagram
    GYM ||--o{ MEMBER : "has members"
    GYM ||--o{ SUBSCRIPTION_PLAN : "defines plans"
    GYM ||--o{ USER_GYM : "assigned users"
    GYM ||--o{ ATTENDANCE : "records check-ins"
    GYM ||--o{ INVOICE : "generates invoices"
    USER ||--o{ USER_GYM : "belongs to gyms"
    MEMBER ||--o{ MEMBERSHIP : "has memberships"
    MEMBER ||--o{ ATTENDANCE : "checks in"
    MEMBER ||--o{ INVOICE : "receives invoices"
    SUBSCRIPTION_PLAN ||--o{ MEMBERSHIP : "assigned via"
    INVOICE ||--o{ PAYMENT : "settled by"
    MEMBERSHIP }o--|| INVOICE : "billed through"

    GYM {
        uuid id PK "gen_random_uuid()"
        varchar name "NOT NULL, 2-100 chars"
        varchar address "NOT NULL"
        varchar city "NOT NULL"
        varchar phone "nullable"
        varchar email "nullable"
        varchar currency "DEFAULT 'EGP' (CLR-05)"
        text operating_hours "nullable, free-form"
        gym_status status "ACTIVE | INACTIVE"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
        timestamp deleted_at "nullable, soft-delete"
    }

    USER {
        uuid id PK "gen_random_uuid()"
        varchar email "UNIQUE, NOT NULL"
        varchar name "NOT NULL"
        varchar avatar_url "nullable"
        varchar auth_provider_id "OIDC sub claim (CLR-01)"
        timestamp created_at "DEFAULT now()"
    }

    USER_GYM {
        uuid user_id FK "→ user.id, ON DELETE CASCADE"
        uuid gym_id FK "→ gym.id, ON DELETE CASCADE"
        user_role role "OWNER | MANAGER | STAFF"
        timestamp assigned_at "DEFAULT now()"
    }

    MEMBER {
        uuid id PK "gen_random_uuid()"
        uuid gym_id FK "→ gym.id, NOT NULL (RLS key)"
        varchar first_name "NOT NULL, 1-50 chars"
        varchar last_name "NOT NULL, 1-50 chars"
        varchar email "NOT NULL"
        varchar phone "nullable"
        date date_of_birth "nullable, must be past"
        member_gender gender "MALE | FEMALE | OTHER"
        member_status status "ACTIVE | FROZEN | EXPIRED | CANCELLED"
        text emergency_contact "nullable"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    SUBSCRIPTION_PLAN {
        uuid id PK "gen_random_uuid()"
        uuid gym_id FK "→ gym.id, NOT NULL (RLS key)"
        varchar name "NOT NULL"
        decimal price "NOT NULL, precision(10,2)"
        varchar currency "inherited from gym.currency"
        int duration_days "NOT NULL"
        text description "nullable"
        boolean is_active "DEFAULT true"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    MEMBERSHIP {
        uuid id PK "gen_random_uuid()"
        uuid member_id FK "→ member.id, NOT NULL"
        uuid plan_id FK "→ subscription_plan.id, NOT NULL"
        date start_date "NOT NULL"
        date end_date "NOT NULL (start + plan.duration_days)"
        membership_status status "ACTIVE | EXPIRED | CANCELLED"
        timestamp created_at "DEFAULT now()"
    }

    ATTENDANCE {
        uuid id PK "gen_random_uuid()"
        uuid member_id FK "→ member.id, NOT NULL"
        uuid gym_id FK "→ gym.id, NOT NULL (RLS key)"
        timestamp check_in_at "NOT NULL, DEFAULT now()"
        timestamp check_out_at "nullable"
    }

    INVOICE {
        uuid id PK "gen_random_uuid()"
        uuid member_id FK "→ member.id, NOT NULL"
        uuid gym_id FK "→ gym.id, NOT NULL (RLS key)"
        uuid membership_id FK "→ membership.id, nullable"
        decimal amount "NOT NULL, precision(10,2)"
        varchar currency "inherited from gym.currency"
        invoice_status status "PENDING | PAID | OVERDUE | CANCELLED"
        date due_date "NOT NULL"
        date paid_date "nullable"
        timestamp created_at "DEFAULT now()"
    }

    PAYMENT {
        uuid id PK "gen_random_uuid()"
        uuid invoice_id FK "→ invoice.id, NOT NULL"
        decimal amount "NOT NULL, precision(10,2)"
        varchar payment_method "CASH | CARD | TRANSFER | OTHER"
        varchar transaction_id "nullable, external ref"
        timestamp paid_at "NOT NULL, DEFAULT now()"
    }
```

### 9.2 Key Constraints & Indexes

| Table | Constraint / Index | Purpose |
|-------|-------------------|---------|
| `member` | `UNIQUE(gym_id, email)` | Email unique per-gym (BRD §7 CLR-06/A-06) |
| `member` | `INDEX(gym_id, status)` | Fast filtered member lists |
| `user_gym` | `PRIMARY KEY(user_id, gym_id)` | Composite PK prevents duplicate assignments |
| `attendance` | `INDEX(gym_id, check_in_at DESC)` | Fast attendance queries by date (NFR-11) |
| `attendance` | `INDEX(member_id, check_in_at DESC)` | Duplicate check-in prevention (1-hour window) |
| `invoice` | `INDEX(gym_id, status, due_date)` | Overdue member highlighting |
| `membership` | `INDEX(member_id, status)` | Active membership lookup |
| `subscription_plan` | `INDEX(gym_id, is_active)` | Active plans dropdown |
| All tenant tables | `RLS POLICY USING (gym_id = current_setting('app.current_gym_id')::uuid)` | Multi-tenant isolation |

### 9.3 RLS-Scoped Tables

| Table | Has `gym_id`? | RLS Enabled? | Notes |
|-------|:---:|:---:|-------|
| `gym` | ❌ (IS the tenant) | No | Filtered by `user_gym` ownership |
| `user` | ❌ (cross-tenant) | No | Filtered by `user_gym` join |
| `user_gym` | ✅ | Yes | User ↔ Gym assignment |
| `member` | ✅ | Yes | Core tenant-scoped entity |
| `subscription_plan` | ✅ | Yes | Plans per gym |
| `membership` | Via `member.gym_id` | Indirect | Joined through member (RLS cascades) |
| `attendance` | ✅ | Yes | Direct gym_id for performance |
| `invoice` | ✅ | Yes | Direct gym_id for billing queries |
| `payment` | Via `invoice.gym_id` | Indirect | Joined through invoice |

### 9.4 Entity Lifecycle State Machines

#### Member Status

```mermaid
stateDiagram-v2
    [*] --> ACTIVE : Created with plan
    ACTIVE --> FROZEN : Admin freezes
    ACTIVE --> EXPIRED : Plan end_date reached
    ACTIVE --> CANCELLED : Admin cancels
    FROZEN --> ACTIVE : Admin unfreezes
    FROZEN --> CANCELLED : Admin cancels
    EXPIRED --> ACTIVE : Admin renews (new plan assigned)
    EXPIRED --> CANCELLED : Admin cancels
    CANCELLED --> ACTIVE : Admin reactivates (new plan)
    CANCELLED --> [*] : Archived (no further transitions)
```

#### Invoice Status

```mermaid
stateDiagram-v2
    [*] --> PENDING : Invoice created
    PENDING --> PAID : Payment received
    PENDING --> OVERDUE : Due date passed (cron check)
    OVERDUE --> PAID : Late payment received
    PENDING --> CANCELLED : Admin cancels
    OVERDUE --> CANCELLED : Admin writes off
```

---

## 10. Performance Strategy

| Concern | Strategy | Target |
|---------|----------|--------|
| **API Latency** | Prisma connection pooling (Neon), indexed queries | P95 < 300ms |
| **Dashboard Load** | Server Components (zero client JS for KPI cards) | FCP < 1.5s |
| **Member List** | Cursor-based pagination (20/page), debounced search | < 200ms per page |
| **Attendance Queries** | Composite index on `(gym_id, check_in_at)` | < 100ms for date range |
| **Bundle Size** | Tree-shaking, dynamic imports for modals/forms | < 200KB initial JS |
| **Image Optimization** | Next.js Image component, WebP format | Auto-optimized |

---

## 11. Observability Strategy

### 11.1 Logging Architecture

| Layer | Tool | Format | Retention |
|-------|------|--------|-----------|
| **Application Logs** | `pino` (structured JSON) | `{ level, timestamp, requestId, gymId, message }` | 90 days |
| **Access Logs** | Vercel built-in | HTTP access log format | 30 days |
| **Error Tracking** | Sentry (free tier) | Exception + stack trace + context | 90 days |

**PII Masking Rule (Constitution §3)**:
```typescript
// All log output masks PII fields
const maskPII = (data: Record<string, unknown>) => ({
  ...data,
  email: data.email ? '***@***.***' : undefined,
  phone: data.phone ? '***-***-****' : undefined,
  name: data.name ? '***' : undefined,
});
```

### 11.2 Tracing (Request ID Propagation)

```mermaid
flowchart LR
    A["Browser Request"] -->|X-Request-Id: uuid| B["middleware.ts"]
    B -->|propagate| C["Route Handler"]
    C -->|propagate| D["Prisma Query"]
    D -->|log with requestId| E["PostgreSQL"]

    style A fill:#f0f0f0,stroke:#333
    style B fill:#0070f3,color:white
    style E fill:#3ecf8e,color:white
```

- **Middleware** generates `X-Request-Id` (UUID) if not present
- All log lines include `requestId` for end-to-end tracing
- Prisma query logs include `requestId` for DB performance debugging
- **MVP**: structured logs with request ID. **v1.1**: OpenTelemetry auto-instrumentation

### 11.3 Metrics (Golden Signals)

| Signal | Metric | Source | Alert Threshold |
|--------|--------|--------|----------------|
| **Latency** | P95 API response time | Vercel Analytics | > 500ms |
| **Traffic** | Requests per minute | Vercel Analytics | > 1000 RPM (capacity) |
| **Errors** | 5xx error rate | Sentry | > 1% of requests |
| **Saturation** | DB connection pool usage | Neon dashboard | > 80% pool |

---

## 12. Resilience & Error Handling

### 12.1 Global Error Code Standard

All API errors follow a consistent envelope:

```json
{
  "error": {
    "code": "ERR_MEMBER_DUPLICATE_EMAIL",
    "message": "A member with this email already exists in this gym",
    "status": 409,
    "details": { "field": "email", "value": "ahmed@example.com" }
  }
}
```

| Error Code Pattern | HTTP Status | Example |
|-------------------|:---:|---------|
| `ERR_AUTH_*` | 401/403 | `ERR_AUTH_SESSION_EXPIRED`, `ERR_AUTH_FORBIDDEN` |
| `ERR_VALIDATION_*` | 400 | `ERR_VALIDATION_REQUIRED_FIELD`, `ERR_VALIDATION_INVALID_EMAIL` |
| `ERR_MEMBER_*` | 400/404/409 | `ERR_MEMBER_NOT_FOUND`, `ERR_MEMBER_DUPLICATE_EMAIL` |
| `ERR_GYM_*` | 400/404 | `ERR_GYM_HAS_ACTIVE_MEMBERS`, `ERR_GYM_NOT_FOUND` |
| `ERR_ATTENDANCE_*` | 400/409 | `ERR_ATTENDANCE_DUPLICATE_CHECKIN`, `ERR_ATTENDANCE_MEMBER_FROZEN` |
| `ERR_STATUS_*` | 400 | `ERR_STATUS_INVALID_TRANSITION` |
| `ERR_TENANT_*` | 403 | `ERR_TENANT_ACCESS_DENIED`, `ERR_TENANT_NOT_SELECTED` |
| `ERR_INTERNAL_*` | 500 | `ERR_INTERNAL_DATABASE`, `ERR_INTERNAL_UNKNOWN` |

### 12.2 Error Handling Strategy

```mermaid
flowchart TD
    A["API Request"] --> B{"Zod Validation"}
    B -- Invalid --> C["400 + ERR_VALIDATION_*"]
    B -- Valid --> D{"Auth Check"}
    D -- Unauthorized --> E["401 + ERR_AUTH_*"]
    D -- Forbidden --> F["403 + ERR_AUTH_FORBIDDEN"]
    D -- OK --> G{"Business Logic"}
    G -- Domain Error --> H["4xx + Domain Error Code"]
    G -- Success --> I["2xx Response"]
    G -- Unexpected --> J{"Global Error Handler"}
    J --> K["500 + ERR_INTERNAL_*"]
    J --> L["Log to Sentry with requestId"]
```

### 12.3 Resilience Patterns (MVP)

| Pattern | Implementation | When |
|---------|---------------|------|
| **Global Error Boundary** | React Error Boundary + fallback UI | Client-side crashes |
| **API Error Handler** | Centralized `try/catch` wrapper on all Route Handlers | Server-side errors |
| **Retry with Backoff** | TanStack Query automatic retry (3 attempts, exponential) | Transient network errors |
| **Graceful Degradation** | Dashboard shows cached/stale data if API is slow | Dashboard KPIs |
| **DB Connection Retry** | Prisma auto-reconnect with Neon connection pooling | DB connection drops |
| **Timeout** | 10s API timeout; 30s DB query timeout | Prevent hanging requests |

### 12.4 Resilience Patterns (v1.1+)

| Pattern | Implementation | When |
|---------|---------------|------|
| **Circuit Breaker** | Upstash Redis-based circuit breaker for external APIs | Payment gateway, email service |
| **Dead Letter Queue** | Failed email notifications → Redis queue for retry | Email delivery failures |
| **Health Check Endpoint** | `GET /api/health` → { status, db, uptime } | Load balancer liveness probe |

---

## 13. Deployment Architecture (MVP — Vercel)

```mermaid
flowchart LR
    subgraph Developer
        A[Local Dev] -->|git push| B[GitHub Repo]
    end
    subgraph Vercel
        B -->|Auto-trigger| C[Vercel Build]
        C -->|Preview| D[Preview Deployment]
        C -->|Production| E[Production Deployment]
        E --> F[Edge Network CDN]
        E --> G[Serverless Functions]
    end
    subgraph Database
        G -->|Prisma| H[(Neon PostgreSQL)]
    end

    style F fill:#0070f3,color:white
    style H fill:#3ecf8e,color:white
```

### 13.1 Environment Variables

```env
# .env.example
# Auth
NEXTAUTH_SECRET=<random-32-char-string>
NEXTAUTH_URL=http://localhost:3000
GOOGLE_CLIENT_ID=<oauth-client-id>
GOOGLE_CLIENT_SECRET=<oauth-client-secret>
GITHUB_ID=<github-oauth-app-id>
GITHUB_SECRET=<github-oauth-app-secret>

# Database
DATABASE_URL=postgresql://user:password@host:5432/omnigym?sslmode=require

# App
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

---

## 14. 3-Pass Refinement (Constitution §6)

### Pass 1: Functional Requirements ✅
- [x] All 8 BRD Epics mapped to pages and APIs
- [x] All 23 endpoints map to at least one user story
- [x] CRUD coverage for all 9 entities
- [x] Member status state machine enforced at API level

### Pass 2: NFRs + Security ✅
- [x] RLS policies on all tenant-scoped tables
- [x] Zod validation on every user input
- [x] NextAuth.js v5 for OIDC (Constitution §3)
- [x] No PII in logs; CSP headers; CSRF protection
- [x] Rate limiting at edge (Vercel) and app level

### Pass 3: Resilience + Edge Cases ✅
- [x] Tenant switcher handles "no gyms" state (onboarding)
- [x] "All Gyms" aggregate mode limited to Dashboard only (CLR-06)
- [x] Soft-delete with `deleted_at` prevents data loss
- [x] Duplicate check-in prevention (1-hour window)
- [x] Plan price changes don't affect existing memberships
- [x] Gym deletion blocked if active members exist
- [x] Invalid status transitions rejected with clear error messages

---

## 15. Migration Path (NestJS — v1.1+)

When to migrate from Next.js Route Handlers to standalone NestJS:

| Trigger | Threshold |
|---------|-----------|
| API endpoints exceed | 30+ endpoints |
| Need background jobs / cron | Membership expiry cron |
| Need WebSocket connections | Real-time notifications |
| Need queue workers | Email sending, PDF generation |
| Team grows beyond | 3+ backend developers |

**Migration steps** (pre-planned in monorepo):
1. Add `apps/api` (NestJS) to Turborepo
2. Move Route Handler logic → NestJS controllers
3. `packages/db` and `packages/shared` remain unchanged (shared)
4. Frontend switches from `/api/*` calls to `NEXT_PUBLIC_API_URL`
5. Deploy API separately (Docker on Railway/VPS)

---

> *@team-orchestrator, SAD.md saved to `Artifacts/03_Architecture/`. Please pass to the DBA for database design.*
