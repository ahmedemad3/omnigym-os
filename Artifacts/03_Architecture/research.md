# Architecture Research & Technology Decisions
`Version 1.0 — 2026-04-10 | Author: @principal-architect-authority`

---

## 1. Multi-Tenancy Strategy Research

### Options Evaluated

| Strategy | Description | Isolation | Cost | Complexity | Chosen? |
|----------|------------|:---:|:---:|:---:|:---:|
| **DB per tenant** | Separate database per gym | 🟢 Full | 🔴 High | 🔴 High | ❌ |
| **Schema per tenant** | Separate PostgreSQL schema per gym | 🟢 Full | 🟡 Medium | 🟡 Medium | ❌ |
| **Shared DB + RLS** | One database, Row-Level Security policies | 🟡 Strong | 🟢 Low | 🟢 Low | ✅ |
| **Application-level filter** | WHERE gym_id = ? in every query | 🔴 Weak | 🟢 Low | 🟢 Low | ❌ |

### Why RLS?
- **DB-level isolation**: Even if application code is buggy, PostgreSQL enforces the policy
- **Single migration path**: One schema change applies to all tenants
- **Prisma compatibility**: Works with Prisma's `$executeRaw` for session variable setting
- **Scale**: Supports 1,000+ tenants in a single database
- **Reference**: [Neon multi-tenant guide](https://neon.tech/docs/guides/multi-tenant)

---

## 2. Auth Framework Comparison

| Framework | Type | RBAC | Multi-tenant | Cost | Chosen? |
|-----------|------|:---:|:---:|:---:|:---:|
| **NextAuth.js v5** | Self-hosted | Custom | Custom (user_gym) | Free | ✅ |
| **Clerk** | Managed | Built-in | Built-in Orgs | $25+/mo | ❌ |
| **Keycloak** | Self-hosted | Built-in | Realms | Free (heavy infra) | ❌ |
| **Auth0** | Managed | Built-in | Organizations | $23+/mo | ❌ |

### Decision: NextAuth.js v5
- Zero cost at any scale
- JWT strategy = stateless, edge-compatible
- Custom `user_gym` table gives us exactly the RBAC matrix defined in BRD
- Google + GitHub providers configured in minutes
- Session callback injects `userId` into JWT for fast middleware access

---

## 3. ORM Comparison

| ORM | Type Safety | Migrations | Raw SQL | RLS Support | Chosen? |
|-----|:---:|:---:|:---:|:---:|:---:|
| **Prisma 6** | 🟢 Full | 🟢 Built-in | 🟢 `$executeRaw` | 🟢 Via session vars | ✅ |
| **Drizzle** | 🟢 Full | 🟢 Built-in | 🟢 Native | 🟢 Via session vars | ❌ |
| **TypeORM** | 🟡 Partial | 🟡 Fragile | 🟢 | 🟡 Custom | ❌ |
| **Knex** | 🔴 None | 🟢 Built-in | 🟢 | 🟢 | ❌ |

### Decision: Prisma 6
- Auto-generated TypeScript types from schema = zero type drift
- Migration system is reliable and well-documented
- `$executeRaw` for setting RLS session variables before queries
- Ecosystem: Prisma Studio for debugging, Prisma Accelerate for edge caching (future)
- Drizzle was close second — could swap if Prisma performance is insufficient

---

## 4. State Management Research

| Library | Server State | Client State | Bundle Size | Chosen? |
|---------|:---:|:---:|:---:|:---:|
| **TanStack Query + Zustand** | 🟢 Excellent | 🟢 Lightweight | ~15KB | ✅ |
| **Redux Toolkit + RTK Query** | 🟢 Good | 🟢 Full-featured | ~40KB | ❌ |
| **SWR + Jotai** | 🟢 Good | 🟢 Atomic | ~12KB | ❌ |

### Decision: TanStack Query + Zustand
- TanStack Query handles all server state (fetching, caching, invalidation, pagination)
- Zustand for minimal client state (sidebar open/closed, current theme)
- Combined bundle is ~15KB — smallest of the full-featured options
- Both are well-maintained with strong TypeScript support

---

## 5. Component Library Selection

| Library | Accessibility | Customization | Bundle | Chosen? |
|---------|:---:|:---:|:---:|:---:|
| **shadcn/ui** | 🟢 Radix-based | 🟢 Full source code | 🟢 Only what you use | ✅ |
| **Ant Design** | 🟡 Partial | 🔴 Hard to customize | 🔴 ~1MB | ❌ |
| **MUI** | 🟢 Good | 🟡 Theme system | 🟡 ~300KB | ❌ |
| **Mantine** | 🟢 Good | 🟢 Good | 🟡 ~200KB | ❌ |

### Decision: shadcn/ui
- Not a dependency — code is copied into your project (no version lock)
- Built on Radix UI primitives (WCAG 2.1 AA compliant — Constitution §5 / NFR-14)
- Tailwind CSS integration = consistent design tokens
- Components are composable and fully customizable
- Used by Vercel, Cal.com, and many Next.js projects

---

## 6. Database Hosting Research

| Provider | PostgreSQL | Free Tier | Branching | Connection Pooling | Chosen? |
|----------|:---:|:---:|:---:|:---:|:---:|
| **Neon (Vercel Postgres)** | 16+ | 🟢 0.5GB | 🟢 Yes | 🟢 Built-in | ✅ |
| **Supabase** | 15+ | 🟢 500MB | 🔴 No | 🟢 PgBouncer | ❌ |
| **Railway** | 16+ | 🟡 $5/mo | 🔴 No | 🔴 Manual | ❌ |
| **Self-hosted (Docker)** | 16+ | 🟢 Free | 🔴 No | 🔴 Manual | ❌ |

### Decision: Neon (via Vercel Postgres integration)
- Native Vercel integration = one-click setup
- Free tier: 0.5GB storage, 3GB transfer — sufficient for MVP (50K members ≈ ~50MB)
- Database branching for preview deployments
- Built-in connection pooling (critical for serverless where each request = new connection)
- Automatic scaling for production

---

## 7. References

- [Next.js 15 App Router docs](https://nextjs.org/docs/app)
- [NextAuth.js v5 beta docs](https://authjs.dev)
- [Prisma with PostgreSQL RLS](https://www.prisma.io/docs)
- [Neon multi-tenancy guide](https://neon.tech/docs/guides/multi-tenant)
- [shadcn/ui component library](https://ui.shadcn.com)
- [Turborepo docs](https://turbo.build/repo/docs)
- [Vercel deployment](https://vercel.com/docs)
