# AGENTS.md — Cloud7 Restaurant

Canonical workspace: `C:\Projects\cloud7-restaurant`.
The former OneDrive directory is retained only as a backup and must not be used for development.

## 1. Project Objective

Build a production-oriented, reliable, secure, mobile-first restaurant management and QR ordering system.

Prioritize simplicity, reliability, maintainability, performance and low operational cost. Avoid unnecessary engineering complexity.

## 2. Approved Architecture

Maintain one repository containing two independently deployable websites and a shared backend.

- `customer/`: Digital menu, table-specific QR access, My Plate and ordering.
- `admin/`: Menu management, table management, live orders and kitchen display.
- `backend/`: Python FastAPI for critical business logic.
- `supabase/`: Database migrations, storage policies and seed data.
- `tests/`: End-to-end testing.
- `.github/workflows/`: CI/CD automation.

## 3. Technology Stack

- Frontend: React, TypeScript, Vite, Tailwind CSS and React Router.
- Backend: Python, FastAPI and Pydantic.
- Database: Supabase PostgreSQL.
- Authentication: Supabase Auth for staff.
- Storage: Supabase Storage.
- Real-time updates: Supabase Realtime.
- Containerization: Docker.
- CI/CD: GitHub Actions.
- Testing: Vitest, Pytest and Playwright.
- Initial frontend hosting: Cloudflare.
- Future cloud migration: AWS where justified.

Do not introduce additional frameworks, services or infrastructure without justification and approval.

## 4. Development Rules

- Work only on the approved development phase.
- Inspect the existing implementation before modifying it.
- Preserve working functionality and unrelated changes.
- Use reusable components and clear naming.
- Avoid duplicate logic, unnecessary abstractions and hardcoded business data.
- Verify dependency compatibility.
- Never silently replace the approved technology stack.
- Do not implement future features prematurely.

## 5. UI/UX Standards

- Mobile-first responsive design.
- Premium restaurant-style visual experience.
- Realistic digital menu book with smooth page transitions.
- Clear navigation, readable typography and accessible controls.
- Support mobile, tablet, desktop and kitchen TV screens.
- Include loading, empty, error and offline states where appropriate.
- Avoid excessive animations and unnecessary visual clutter.
- All implemented buttons and controls must function correctly.

## 6. Database and Security

- Enable Row Level Security on exposed Supabase tables.
- Require staff authentication and authorization for administrative operations.
- Customers must not require accounts to browse the menu.
- Validate table tokens and order requests server-side.
- Never expose privileged Supabase keys or credentials.
- Store monetary values as integer paise.
- Validate prices and availability server-side.
- Preserve historical order price snapshots.
- Use atomic transactions and idempotency for order creation.
- Prevent unauthorized access and duplicate orders.
- Manage database changes through version-controlled migrations.
- Never modify production data without explicit approval.

### Single Menu Data Source

Customer menu, waiter POS, admin management, kitchen, billing and reports must
use the restaurant-scoped `menu_categories` and `menu_dishes` records. Never
create duplicate menu catalogs. Order and bill snapshots preserve historical
names and integer-paise prices when menu records change.

## 7. Image Management

- Store dish images in Supabase Storage.
- Support JPG, PNG and WebP uploads.
- Validate file types and sizes.
- Optimize images and convert to WebP where appropriate.
- Use lazy loading.
- Do not store Base64 images in the database.
- Restrict image modification and deletion to authorized staff.

## 8. Skill Usage

Use relevant installed and verified skills when applicable:

- Supabase: Database, authentication, storage, RLS and Realtime.
- Frontend Design: Customer and admin interface development.
- Playwright: Browser testing and responsive verification.
- Security Best Practices: Security-sensitive changes.
- GitHub Fix CI: GitHub Actions failures.

Verify skill availability before invoking it. Never install untrusted alternatives.

## 9. Testing and Quality

Run relevant checks after implementation:

- TypeScript type checking.
- Linting.
- Frontend build.
- Unit and integration tests.
- Backend API tests.
- Playwright end-to-end tests.
- Responsive UI verification.
- Security and authorization checks.

Never claim a test passed unless it was actually executed successfully.

Report failed, skipped and blocked checks separately.

## 10. Development Phases

### Phase 1 — Foundation

Project structure, premium digital menu, admin dashboard, Supabase integration, menu CRUD and image management.

### Phase 2 — Restaurant Operations

FastAPI, table QR codes, My Plate, order processing, real-time orders and kitchen display.

### Phase 3 — Production Readiness

Security hardening, comprehensive testing, Docker, CI/CD, deployment and physical restaurant testing.

Billing and POS functionality are outside the initial scope.

## 11. Approval Boundaries

Explicit approval is required before:

- Starting a new development phase.
- Changing the approved architecture.
- Introducing paid services.
- Applying remote database migrations.
- Performing destructive operations.
- Pushing changes to remote repositories.
- Deploying applications.

Local implementation and relevant non-destructive testing are permitted within an approved phase.

## 12. Completion Report

Canonical workspace: `C:\Projects\cloud7-restaurant`. Do not edit the older
Codex detached worktree; use it only as a reviewed recovery source.

After each approved phase, report:

- Implemented functionality.
- Files created or modified.
- Commands executed.
- Test results.
- Security findings.
- Known limitations.
- Unresolved blockers.
- Decisions and assumptions.
- Phase completion status.

Stop and wait for approval before proceeding to the next phase.

## 13. Current Authorization

Phase 0 environment verification is complete. Phase 1 remains pending explicit approval.

Do not initialize the application, install application dependencies, create database tables or deploy services until Phase 1 is explicitly approved.
