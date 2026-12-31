# Cloud7 Restaurant — System Architecture

**Version:** 1.0  
**Status:** Initial architecture baseline  
**Architecture Style:** Modular monorepo with independently deployed frontends and a shared backend.

---

## 1. Architecture Objectives

The architecture must provide:

- Simple development and maintenance.
- Reliable restaurant operations.
- Secure data access.
- Independent frontend deployments.
- Real-time order synchronization.
- Low initial infrastructure costs.
- Clear separation of responsibilities.
- Future AWS migration capability.
- Future billing and POS integration.

Avoid unnecessary distributed systems, frameworks and infrastructure.

## 2. High-Level Architecture

Cloud7 Restaurant consists of:

1. Customer frontend.
2. Admin frontend.
3. Python FastAPI backend.
4. Shared Supabase backend services.
5. GitHub-based development and deployment workflows.

The customer and admin frontends must be independently buildable and deployable.

The kitchen display is a protected route inside the admin frontend.

Both frontends share the same centralized restaurant data.

The menu source of truth is always `menu_categories` and `menu_dishes`. Waiter
ordering searches those records by name or optional restaurant-scoped item code;
customers, kitchen, billing and reports consume persisted order/bill snapshots.
No role-specific menu database or duplicate image catalog is permitted.

## 3. Approved Technology Stack

| Layer | Technology |
|---|---|
| Frontend framework | React |
| Frontend language | TypeScript |
| Build tool | Vite |
| Styling | Tailwind CSS |
| Routing | React Router |
| Local state | React Context and component state |
| Temporary persistence | localStorage |
| Menu transitions | CSS or lightweight page-flip implementation |
| Backend language | Python |
| Backend framework | FastAPI |
| Data validation | Pydantic |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| Object storage | Supabase Storage |
| Real-time communication | Supabase Realtime |
| Containerization | Docker |
| Local orchestration | Docker Compose where useful |
| Version control | Git and GitHub |
| CI/CD | GitHub Actions |
| Frontend hosting | Cloudflare |
| Backend hosting | To be finalized |
| Frontend testing | Vitest |
| Backend testing | Pytest |
| Browser testing | Playwright |

Use compatible stable dependency versions verified during implementation.

Do not introduce additional dependencies unless they solve a specific project requirement.

## 4. Repository Structure

Use a single Git repository with independently managed applications.

```text
cloud7-restaurant/
├── AGENTS.md
├── README.md
├── .gitignore
├── .env.example
├── docker-compose.yml
│
├── docs/
│   ├── PRD.md
│   ├── ARCHITECTURE.md
│   ├── ROADMAP.md
│   ├── DATABASE.md
│   ├── API.md
│   ├── TESTING.md
│   └── DEPLOYMENT.md
│
├── customer/
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── features/
│   │   ├── context/
│   │   ├── hooks/
│   │   ├── services/
│   │   ├── lib/
│   │   ├── types/
│   │   └── styles/
│   ├── public/
│   ├── package.json
│   └── .env.example
│
├── admin/
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── features/
│   │   ├── hooks/
│   │   ├── services/
│   │   ├── lib/
│   │   ├── types/
│   │   └── styles/
│   ├── public/
│   ├── package.json
│   └── .env.example
│
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── config.py
│   │   ├── routes/
│   │   ├── services/
│   │   └── schemas/
│   ├── tests/
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .env.example
│
├── supabase/
│   ├── migrations/
│   └── seed.sql
│
├── tests/
│   └── e2e/
│
└── .github/
    └── workflows/
        ├── ci.yml
        └── deploy.yml
```

This structure is a baseline, not a requirement to create empty folders prematurely.

Create files and directories only when needed by the approved development phase.

## 5. Customer Frontend Architecture

### 5.1 Responsibilities

The customer application handles:

- Public menu browsing.
- Category navigation.
- Digital menu book rendering.
- Table session identification.
- My Plate state.
- Order submission.
- Order confirmation.
- Loading and error handling.

It must not contain privileged database credentials or authoritative business logic.

### 5.2 Proposed Routes

| Route | Purpose |
|---|---|
| / | General restaurant menu |
| /menu | Digital menu |
| /t/:token | Table-specific menu access |
| /plate | My Plate |
| /order/confirmation | Successful order confirmation |

Routes are proposed implementation defaults and may be simplified without changing product requirements.

### 5.3 State Management

Use React Context and local component state.

Persist temporary My Plate selections using localStorage.

Persist only necessary information:

- Menu item identifiers.
- Quantities.
- Relevant table session reference.

Do not treat locally stored prices, availability or table information as authoritative.

Separate cart state between different table sessions.

Avoid Redux or other global state libraries unless justified by actual complexity.

### 5.4 Menu Data

The customer frontend may read public menu data directly from Supabase using its public client key and restricted database policies.

Retrieve only customer-visible data.

Do not expose internal table tokens, staff records, administrative settings or other customers' orders.

Use appropriate refresh or real-time synchronization to reflect menu changes.

### 5.5 Digital Menu Rendering

Use responsive React components and CSS.

The menu must:

- Support touch gestures.
- Support accessible navigation controls.
- Preserve readable content across screen sizes.
- Load images efficiently.
- Support dishes without images.
- Respect reduced-motion preferences.

Do not use heavyweight 3D rendering for the menu.

## 6. Admin Frontend Architecture

### 6.1 Responsibilities

The admin application handles:

- Staff authentication.
- Dashboard.
- Category management.
- Menu management.
- Image management.
- Table management.
- QR code management.
- Live orders.
- Kitchen display.
- Order history.
- Restaurant settings.

### 6.2 Proposed Routes

| Route | Purpose |
|---|---|
| /login | Staff authentication |
| / | Dashboard |
| /menu | Menu management |
| /categories | Category management |
| /tables | Table and QR management |
| /orders | Live orders |
| /orders/history | Historical orders |
| /kitchen | Kitchen display |
| /settings | Restaurant settings |

Protected routes must require a valid staff session.

Frontend route protection improves usability but does not replace backend authorization.

### 6.3 Direct Supabase Operations

Authorized staff may perform suitable operations directly through Supabase:

- Category CRUD.
- Menu item CRUD.
- Restaurant branding updates.
- Authorized image uploads.
- Authorized menu reads.
- Authorized order reads.
- Real-time subscriptions.

All operations must be protected by appropriate Row Level Security and storage policies.

Critical order mutations must use controlled server-side operations.

### 6.4 Kitchen Display

The kitchen display is a dedicated full-screen admin route.

It uses the same authenticated backend and order data as the admin dashboard.

No separate kitchen frontend deployment is required.

## 7. Python FastAPI Architecture

### 7.1 Responsibilities

FastAPI handles critical business logic that should not be trusted to frontend applications.

Primary responsibilities:

- Table token validation.
- Order request validation.
- Authoritative price calculation.
- Menu availability verification.
- Quantity validation.
- Idempotency handling.
- Controlled order creation.
- Order status transitions.
- Operational abuse protection.
- Future billing and reporting logic.

FastAPI must remain lightweight.

Do not duplicate all Supabase functionality through unnecessary Python endpoints.

### 7.2 Application Organization

- main.py: Application initialization and middleware.
- config.py: Validated environment configuration.
- routes/: HTTP endpoint definitions.
- schemas/: Pydantic request and response models.
- services/: Business logic and database operation coordination.
- tests/: Backend tests.

Keep route handlers focused on HTTP concerns.

Place reusable business logic inside services.

### 7.3 Proposed API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /health | Service health |
| POST | /api/v1/tables/validate | Validate table token |
| POST | /api/v1/orders | Create customer order |
| PATCH | /api/v1/orders/{id}/status | Authorized status transition |

These are proposed initial endpoints.

Additional endpoints must be introduced only when required.

The finalized API contract must be documented in API.md.

### 7.4 API Error Handling

Use consistent HTTP status codes and structured error responses.

Distinguish:

- Invalid input.
- Invalid table session.
- Unavailable menu items.
- Changed prices.
- Unauthorized access.
- Invalid order transitions.
- Duplicate request conflicts.
- Temporary service failures.

Never expose internal stack traces, database credentials or sensitive debugging information to customers.

## 8. Supabase Architecture

Supabase provides:

- PostgreSQL database.
- Staff authentication.
- Object storage.
- Real-time subscriptions.
- Database security policies.
- Database functions for atomic operations.

Use official documentation and verified Supabase skills during implementation.

Database changes must be version-controlled through migrations.

Do not rely on undocumented manual dashboard modifications.

## 9. Database Architecture

### 9.1 Core Entities

Initial core tables:

1. restaurant_settings
2. categories
3. menu_items
4. restaurant_tables
5. orders
6. order_items

Staff identity is managed through Supabase Auth.

Additional staff authorization data may be introduced only when required by the approved access model.

### 9.2 Relationships

- One category may contain multiple menu items.
- One restaurant table may have multiple orders.
- One order contains multiple order items.
- Order items may reference menu items while retaining historical snapshots.

Historical orders must not depend on the continued existence of an active menu item.

### 9.3 Data Conventions

- Use UUID identifiers where appropriate.
- Store monetary amounts as integer paise.
- Store timestamps consistently using timezone-aware database types.
- Use foreign keys and appropriate constraints.
- Validate positive quantities.
- Enforce unique table identifiers.
- Use indexes for common order and menu queries.
- Use soft deletion or safe archival where necessary.

The final schema and migration definitions belong in DATABASE.md.

### 9.4 Atomic Order Creation

Order creation must execute as one database transaction.

The transaction must:

1. Validate the table and current menu state.
2. Resolve authoritative prices.
3. Calculate totals.
4. Create the order record.
5. Create all order item records.
6. Enforce idempotency.
7. Commit only when all required operations succeed.

Use a suitable PostgreSQL transaction or restricted database function.

Multiple unrelated client-side insert requests must not be used to create an order.

## 10. Security Architecture

### 10.1 Trust Boundaries

Treat all frontend input as untrusted.

The customer frontend is public.

The admin frontend is protected through staff authentication.

The backend and database enforce authoritative access and business rules.

### 10.2 Authentication

- Use Supabase Auth for staff.
- Do not implement a custom password storage system.
- Customers do not require accounts.
- Verify staff access tokens before protected backend operations.
- Validate token signature, expiration and relevant issuer or audience claims.

### 10.3 Authorization

- Use trusted staff authorization data.
- Do not trust user-editable metadata for privileged roles.
- Use trusted app metadata or an appropriate database-backed authorization model.
- Enforce access through database policies and backend validation.
- Deny unauthorized operations by default.

The exact staff permission matrix must be finalized before production.

### 10.4 Row Level Security

Enable RLS on exposed application tables.

Initial access principles:

| Resource | Public customer | Authorized staff |
|---|---|---|
| Public menu | Read | Manage |
| Public restaurant branding | Read | Manage |
| Table records and tokens | No direct unrestricted access | Controlled management |
| Orders | No direct unrestricted access | Authorized read and controlled updates |
| Order items | No direct unrestricted access | Authorized read |
| Dish images | Read | Authorized management |

Public menu access must expose only information required for customer browsing.

### 10.5 Privileged Credentials

- Never expose privileged Supabase keys in frontend applications.
- Store backend credentials securely.
- Use the least privileged access suitable for each operation.
- If a service-role credential is required, restrict its use to explicitly authorized backend operations.
- Remember that privileged database credentials may bypass RLS.
- Never assume RLS protects an operation performed with a bypass credential.

### 10.6 Table Token Security

- Generate high-entropy, unpredictable table tokens.
- Validate tokens on the server.
- Allow token rotation and revocation.
- Reject inactive table sessions.
- Avoid exposing all table tokens through public database queries.
- Avoid recording complete tokens in unnecessary logs.

QR codes can be photographed or copied.

Table tokens identify ordering sessions but do not prove physical presence.

### 10.7 API Protection

Implement proportionate protection against:

- Invalid payloads.
- Excessive request sizes.
- Duplicate submissions.
- Order spam.
- Unauthorized status changes.
- Cross-origin misuse.

Configure CORS for approved frontend origins.

CORS must not be treated as an authentication or authorization mechanism.

## 11. Order Processing Flow

1. Customer scans a table QR code.
2. Customer website opens the associated menu.
3. Backend validates the table token when ordering requires it.
4. Customer browses menu data from Supabase.
5. Customer adds dishes to My Plate.
6. Customer submits item identifiers, quantities, table token and an idempotency key.
7. FastAPI validates the request.
8. A database transaction resolves current prices and availability.
9. The database creates the order and order items atomically.
10. The API returns the confirmed order reference and authoritative total.
11. Supabase Realtime notifies authorized staff applications.
12. Admin and kitchen displays reconcile their order data.
13. Staff update order status through controlled operations.
14. Completed orders remain available in order history.

The client must never be responsible for authoritative price calculation.

## 12. Idempotency Architecture

Each intentional order submission must have a unique idempotency key.

Retries of the same submission must reuse the same key.

The database must enforce uniqueness within the appropriate request scope.

If a request succeeds but the response is lost, retrying must return the existing order rather than creating another one.

Reuse of the same key with a conflicting payload must be rejected.

Frontend button disabling is useful but insufficient as the only duplicate-order protection.

## 13. Real-Time Architecture

Use Supabase Realtime for authorized order synchronization.

The admin dashboard and kitchen display subscribe to relevant order changes.

Requirements:

- Fetch initial order data.
- Subscribe to authorized changes.
- Handle duplicate events safely.
- Reconnect after interruptions.
- Reconcile missed events with a fresh database query.
- Avoid duplicate order cards.
- Clean up subscriptions when no longer required.
- Display connection status when operationally useful.

The database is the authoritative source of truth.

Real-time events are synchronization signals, not the sole permanent record of orders.

## 14. Image Storage Architecture

Use a Supabase Storage bucket named dish-images.

### 14.1 Access Model

- Public read access for published dish images.
- Authorized staff-only uploads, replacements and deletions.
- Appropriate storage policies for each operation.

### 14.2 Image Processing

1. Staff selects an image.
2. Validate file type and upload size.
3. Resize oversized images.
4. Convert to WebP where practical.
5. Compress while preserving acceptable visual quality.
6. Upload the optimized file.
7. Save the storage path in the menu item record.
8. Render the image using lazy loading.

Initial optimization targets:

- Maximum input size: 10 MB.
- Maximum optimized dimension: approximately 1200 pixels.
- Preferred optimized size: approximately 100–200 KB.

These are configurable targets, not guaranteed output sizes.

### 14.3 Image Replacement

Use unique object paths where practical to avoid stale cached images.

Do not remove an existing image before the replacement has been uploaded and its database reference successfully updated.

Handle orphaned files through controlled cleanup.

Do not store Base64 image content inside PostgreSQL.

## 15. Environment Configuration

Maintain separate configuration for development and production.

### 15.1 Frontend Configuration

Example public configuration:

```env
VITE_SUPABASE_URL=
VITE_SUPABASE_PUBLISHABLE_KEY=
VITE_API_BASE_URL=
```

All VITE-prefixed variables must be treated as publicly visible.

Never place privileged credentials in these variables.

### 15.2 Backend Configuration

Example server configuration:

```env
APP_ENV=development
SUPABASE_URL=
SUPABASE_SERVER_KEY=
ALLOWED_ORIGINS=
```

The final server credential strategy must follow least-privilege requirements.

### 15.3 Secret Management

- Commit .env.example files containing placeholders only.
- Exclude actual secret-bearing environment files from Git.
- Configure production secrets through approved hosting platforms.
- Use GitHub Secrets only where required.
- Never print credentials in command output or reports.
- Never hardcode credentials in source code.

## 16. Local Development

Customer and admin applications must run independently during development.

Proposed local defaults:

| Service | Port |
|---|---|
| Customer frontend | 5173 |
| Admin frontend | 5174 |
| FastAPI backend | 8000 |

Ports may be adjusted if conflicts exist.

Use a dedicated development Supabase project or an appropriate local Supabase environment.

Never use production data for routine development.

Docker Compose may simplify local orchestration but must not become an unnecessary requirement for basic frontend development.

## 17. Docker Architecture

Containerize the FastAPI backend.

Requirements:

- Use a suitable supported Python base image.
- Install only required dependencies.
- Use reproducible dependency versions.
- Exclude secrets and unnecessary files.
- Run as a non-root user where practical.
- Configure service health checks.
- Keep persistent application data outside the container.
- Document container build and startup procedures.

The customer and admin frontends may use static hosting without production containers.

Do not containerize components solely to increase architectural complexity.

## 18. CI/CD Architecture

Use GitHub Actions.

### 18.1 Continuous Integration

Relevant workflows must verify:

- Frontend dependency installation.
- TypeScript checking.
- Linting.
- Frontend builds.
- Frontend unit tests.
- Backend tests.
- Relevant integration tests.
- End-to-end tests where environment access is available.

Use committed dependency lockfiles.

Report skipped or blocked checks explicitly.

### 18.2 Continuous Deployment

Customer and admin websites must be independently deployable.

Deployment workflows must:

- Build the correct application.
- Use the correct environment configuration.
- Require successful relevant checks.
- Avoid exposing secrets.
- Support controlled production deployment.
- Preserve deployment traceability.

Do not enable automatic production deployment before explicit approval.

## 19. Cloud Deployment Architecture

### 19.1 Initial Hosting

| Component | Proposed hosting |
|---|---|
| Customer website | Cloudflare static frontend hosting |
| Admin website | Cloudflare static frontend hosting |
| Database | Supabase |
| Authentication | Supabase Auth |
| Image storage | Supabase Storage |
| Realtime | Supabase Realtime |
| Python backend | To be finalized |
| Source repository | GitHub |

Customer and admin websites must have separate deployment configurations.

Evaluate backend hosting for:

- FastAPI and Docker compatibility.
- Cold-start behavior.
- Request limits.
- Service availability.
- Security.
- Operating cost.
- Suitability for actual restaurant operations.

Do not assume free hosting guarantees uninterrupted availability.

### 19.2 Future AWS Migration

The system should remain portable enough to support future AWS infrastructure.

Potential services:

- AWS Amplify Hosting.
- AWS Lambda and API Gateway where compatible.
- Amazon ECS or another suitable container service if required.
- Amazon CloudWatch.
- AWS IAM.
- AWS Budgets.

These services are future options, not current implementation requirements.

Do not introduce AWS services solely for portfolio value.

## 20. Testing Architecture

### 20.1 Frontend Testing

Use Vitest for relevant component and business-state tests.

Cover:

- Menu rendering.
- My Plate operations.
- Quantity updates.
- Error states.
- Authentication-related UI behavior.
- Table session separation.

### 20.2 Backend Testing

Use Pytest.

Cover:

- Request validation.
- Table validation.
- Price calculation.
- Availability validation.
- Idempotency.
- Authentication and authorization.
- Invalid status transitions.
- Error handling.

### 20.3 Database Integration Testing

Verify:

- RLS policies.
- Public access restrictions.
- Staff access permissions.
- Transaction rollback.
- Unique constraints.
- Historical order preservation.
- Storage authorization.

Use an isolated test or development environment.

### 20.4 End-to-End Testing

Use Playwright.

Critical workflow:

Customer menu → My Plate → Order submission → Admin live orders → Kitchen display → Status update.

Additional coverage:

- Mobile layouts.
- Desktop layouts.
- Invalid QR tokens.
- Duplicate order submission.
- Network failure recovery.
- Staff authentication.
- Unauthorized administrative access.

Do not claim successful tests without actual execution.

## 21. Observability and Recovery

Implement practical operational visibility.

Initial requirements:

- Backend health endpoint.
- Structured application logs.
- Request or order correlation identifiers.
- Meaningful frontend error states.
- Database error reporting.
- Real-time connection recovery.

Never log passwords, privileged credentials or unnecessary sensitive tokens.

Before production, document backup availability, recovery procedures and hosting limitations.

Do not introduce heavyweight monitoring infrastructure without demonstrated need.

## 22. Architectural Constraints

Do not introduce the following during the initial release:

- Kubernetes.
- Microservices.
- Redis without demonstrated need.
- Message brokers without demonstrated need.
- GraphQL without demonstrated need.
- Multiple primary databases.
- Separate kitchen frontend deployment.
- Custom authentication systems.
- Heavyweight 3D menu rendering.
- Unnecessary paid cloud services.
- Premature multi-tenant architecture.

Prefer simple, measurable solutions.

## 23. Phase-Based Implementation

### Phase 1

- Customer and admin frontend foundations.
- Supabase database and storage integration.
- Staff authentication.
- Digital menu.
- Menu and category management.
- Image management.
- Sample data.
- Menu synchronization.

### Phase 2

- FastAPI backend.
- Table tokens and QR codes.
- My Plate.
- Transactional order creation.
- Idempotency.
- Live orders.
- Kitchen display.
- Order history.

### Phase 3

- Security verification.
- Comprehensive testing.
- Docker configuration.
- CI/CD.
- Hosting configuration.
- Production deployment.
- Physical restaurant verification.

Do not implement future phases without approval.

## 24. Unresolved Architecture Decisions

The following decisions require validation before production:

- Python backend hosting provider.
- Final staff permission matrix.
- Production website domains.
- Table token rotation and operational procedures.
- Order cancellation rules.
- Production backup and recovery requirements.
- Rate-limiting thresholds.
- Final database schema and API contracts.

Document significant decisions and their justification.

## 25. Architecture Governance

This document defines the approved technical baseline.

All implementation must follow:

- AGENTS.md
- PRD.md
- ARCHITECTURE.md
- ROADMAP.md

If these documents conflict, stop and request clarification.

Do not silently change the approved architecture.

The existence of this document does not authorize implementation or deployment.

---

**End of System Architecture Document**
## Phase 2.1 ordering foundation

Phase 2.1 uses a single FastAPI modular monolith over Supabase PostgreSQL.
Tables, orders, order items and status history remain tenant-scoped with RLS.
The backend validates QR tokens, availability, prices, quantities and totals;
the browser never supplies authoritative restaurant or pricing data.
