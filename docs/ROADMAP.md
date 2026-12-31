# Cloud7 Restaurant — Development Roadmap

**Version:** 1.0  
**Development Strategy:** Phase-based incremental implementation  
**Current Phase:** Phase 0 — Environment Verification  
**Implementation Status:** Phase 0 complete; Phase 1 pending approval

---

## 1. Roadmap Objective

Build Cloud7 Restaurant incrementally through three controlled implementation phases following environment verification.

Each phase must produce working, testable functionality before the next phase begins.

Prioritize:

- Reliability.
- Security.
- Simplicity.
- Maintainability.
- User experience.
- Low operating costs.
- Verified functionality.

Do not prioritize the number of generated files, lines of code or implemented technologies over actual product quality.

## 2. Mandatory Development Rules

Before starting any implementation:

1. Read AGENTS.md.
2. Read docs/PRD.md.
3. Read docs/ARCHITECTURE.md.
4. Read docs/ROADMAP.md.
5. Inspect the existing workspace.
6. Verify the currently authorized phase.
7. Identify relevant installed skills.
8. Resolve conflicting requirements before implementation.

During implementation:

- Use relevant verified skills.
- Follow the approved architecture.
- Implement features incrementally.
- Test functionality as it is developed.
- Fix underlying causes rather than hiding errors.
- Preserve existing working functionality.
- Avoid unnecessary dependencies.
- Never expose credentials.
- Do not silently expand the scope.

After implementation:

- Execute relevant verification commands.
- Report actual test results.
- Document unresolved problems.
- Stop at the approval gate.

## 3. Phase 0 — Environment Verification

**Objective:** Establish a verified development environment before generating application code.

### 3.1 Workspace Verification

- Confirm the root folder is cloud7-restaurant.
- Inspect existing files and directories.
- Check for conflicting project files.
- Verify documentation availability.
- Confirm the approved technology stack.
- Inspect Git status if a repository already exists.

### 3.2 Development Tools

Verify actual availability and versions of:

- Node.js.
- npm.
- Python.
- Git.
- Docker CLI.
- Docker daemon.
- Docker Compose.

Check compatibility with the proposed development stack.

Do not treat Docker CLI installation as proof that the Docker daemon is running.

### 3.3 Skill Verification

Discover and verify the availability of:

- Supabase.
- Playwright.
- Frontend Design.
- Security Best Practices.
- GitHub Fix CI.

Use the installed Skill Installer where available.

Verify source authenticity before installation.

Skip duplicates.

Report unavailable skills without installing untrusted alternatives.

### 3.4 Supabase Verification

- Verify Supabase MCP configuration.
- Verify actual authenticated connectivity.
- Confirm the intended development project.
- Identify missing permissions or manual setup.
- Do not create or modify database tables.

Do not expose credentials or access tokens.

### 3.5 Documentation Verification

Confirm the following documents exist and are consistent:

- AGENTS.md
- docs/PRD.md
- docs/ARCHITECTURE.md
- docs/ROADMAP.md

### 3.6 Phase 0 Restrictions

Do not:

- Initialize frontend applications.
- Initialize the FastAPI application.
- Install application dependencies.
- Create database tables.
- Apply migrations.
- Deploy services.
- Push repository changes.

### 3.7 Phase 0 Acceptance Criteria

- Development environment verified.
- Required tools available or blockers documented.
- Docker daemon status verified.
- Supabase MCP connectivity verified or explicitly blocked.
- Skill availability reported.
- Project documentation reviewed.
- No unauthorized application changes.

### 3.8 Approval Gate

Return an actual environment readiness report.

Status:

- READY
- READY WITH LIMITATIONS
- NOT READY

Stop and wait for explicit Phase 1 approval.

---

## 4. Phase 1 — Foundation and Digital Menu

**Objective:** Deliver a working customer menu and administrative menu management system connected to Supabase.

### 4.1 Step 1 — Project Foundation

- Initialize the approved monorepo structure.
- Create independent customer and admin React applications.
- Configure TypeScript.
- Configure Vite.
- Configure Tailwind CSS.
- Configure React Router.
- Configure linting and formatting.
- Create environment variable templates.
- Configure Git exclusions.
- Establish dependency lockfiles.
- Create initial README.md.

Do not implement ordering or kitchen operations yet.

### 4.2 Step 2 — Supabase Foundation

- Verify the development Supabase project.
- Design the Phase 1 database schema.
- Create version-controlled migrations.
- Define database constraints.
- Configure Row Level Security.
- Configure staff authorization.
- Configure the dish-images storage bucket.
- Define storage access policies.
- Create appropriate sample data scripts.

Prepare and review migrations before applying them to a remote project.

Remote migration execution requires explicit approval.

### 4.3 Step 3 — Customer Website

Implement:

- Premium restaurant menu design.
- Responsive mobile-first layout.
- Menu book presentation.
- Swipe or page-turn navigation.
- Category navigation.
- Dish names and prices.
- Optional dish descriptions.
- Optional dish images.
- Availability indicators.
- Loading states.
- Empty states.
- Error states.
- Accessible navigation.
- Reduced-motion support.

Use verified frontend design skills where available.

The menu must remain fast and readable.

Do not implement unnecessary animations or heavyweight rendering.

### 4.4 Step 4 — Admin Website

Implement:

- Staff login.
- Protected routes.
- Dashboard foundation.
- Category management.
- Menu item management.
- Price editing.
- Availability controls.
- Display ordering.
- Restaurant branding settings.

Administrative actions must be enforced through appropriate authorization and database policies.

### 4.5 Step 5 — Image Management

Implement:

- Image selection.
- File type validation.
- File size validation.
- Image optimization.
- WebP conversion where practical.
- Supabase Storage integration.
- Image replacement.
- Safe image removal.
- Lazy loading.
- Missing-image fallback.

Initial optimization targets:

- Maximum input size: 10 MB.
- Maximum optimized dimension: approximately 1200 pixels.
- Preferred optimized image size: approximately 100–200 KB.

Do not sacrifice acceptable image quality to meet a fixed compression target.

### 4.6 Step 6 — Sample Data

Create realistic editable sample content:

- Categories.
- Menu items.
- Prices.
- Dish descriptions.
- Optional photographs.

Sample data must follow the same database and storage workflows as real restaurant data.

Do not permanently embed demonstration content in frontend components.

### 4.7 Step 7 — Menu Synchronization

Verify that:

- New dishes appear on the customer website.
- Updated prices become visible.
- Category changes are reflected.
- Sold-out items are correctly displayed.
- Removed or archived items are handled safely.
- Image replacements are displayed correctly.

Menu updates must not require application redeployment.

### 4.8 Step 8 — Phase 1 Testing

Execute relevant:

- TypeScript checks.
- Linting.
- Frontend builds.
- Vitest tests.
- Supabase integration checks.
- RLS authorization tests.
- Storage permission tests.
- Playwright browser tests.
- Mobile responsiveness tests.

Verify unauthorized users cannot modify menu data.

### 4.9 Phase 1 Acceptance Criteria

- Customer website runs independently.
- Admin website runs independently.
- Both applications use the shared development database.
- Digital menu works on mobile and desktop.
- Staff authentication works.
- Category CRUD works.
- Menu CRUD works.
- Price updates work.
- Sold-out controls work.
- Image upload, replacement and removal work.
- Customer menu reflects administrative changes.
- Sample data can be removed safely.
- Relevant security checks pass.
- No unresolved critical defects.

### 4.10 Documentation Deliverables

Create or update:

- README.md
- docs/DATABASE.md
- Environment variable templates.
- Database migration files.
- Relevant test documentation.

### 4.11 Phase 1 Approval Gate

Demonstrate the following workflow:

Staff login → Add dish → Upload image → Set price → Publish dish → Customer menu displays updated dish.

Return:

- Implementation summary.
- Actual test results.
- Screenshots where useful.
- Known limitations.
- Security findings.
- Outstanding blockers.

Stop and wait for explicit Phase 2 approval.

---

## 5. Phase 2 — Live Restaurant Operations

**Objective:** Deliver the complete customer-to-kitchen ordering workflow.

### 5.1 Step 1 — FastAPI Foundation

- Initialize the Python backend.
- Configure FastAPI.
- Configure Pydantic.
- Configure validated environment settings.
- Establish API routing.
- Establish service-layer organization.
- Configure database connectivity.
- Configure CORS.
- Implement structured error responses.
- Implement a health endpoint.
- Establish Pytest testing.

Keep the backend lightweight.

Do not duplicate routine Supabase CRUD operations unnecessarily.

### 5.2 Step 2 — Table Management

Implement:

- Table creation.
- Table editing.
- Unique table identification.
- Table activation and deactivation.
- Secure table token generation.
- Token validation.
- Token rotation and revocation.

Protect table information from unauthorized public access.

### 5.3 Step 3 — QR Code Management

Implement:

- Unique QR codes for active tables.
- Correct customer website URLs.
- Table-specific access tokens.
- QR code preview.
- Downloadable QR codes.
- Printable QR code output.
- Invalid or inactive table handling.

Test generated QR codes.

Do not assume QR possession proves physical presence.

### 5.4 Step 4 — My Plate

Implement:

- Add item.
- Remove item.
- Increase quantity.
- Decrease quantity.
- Display subtotals.
- Display estimated totals.
- Clear selection.
- Persistent local cart state.
- Table-session isolation.
- Order summary.

Customers must remain able to browse without placing an order.

### 5.5 Step 5 — Secure Order Processing

Implement:

- Server-side table validation.
- Item identifier validation.
- Quantity validation.
- Availability validation.
- Authoritative price calculation.
- Price-change handling.
- Atomic order creation.
- Historical price snapshots.
- Historical item name snapshots.
- Idempotency keys.
- Duplicate request protection.
- Order confirmation.
- Recoverable submission failures.

Never trust client-provided totals.

Never create orders through unrelated frontend insert operations.

### 5.6 Step 6 — Live Admin Orders

Implement:

- Initial order loading.
- Authorized real-time subscriptions.
- Incoming order cards.
- Table identification.
- Order references.
- Item quantities.
- Order totals.
- Order timestamps.
- Status indicators.
- Connection recovery.
- Missed-event reconciliation.

The database remains the authoritative source of order information.

### 5.7 Step 7 — Order Status Workflow

Implement the approved workflow:

New → Accepted → Preparing → Ready → Served

Requirements:

- Validate status transitions.
- Restrict updates to authorized staff.
- Preserve relevant timestamps.
- Synchronize changes across connected displays.
- Reject invalid transitions.

Finalize cancellation and rejection rules before implementing those operations.

### 5.8 Step 8 — Kitchen Display

Implement a protected kitchen route within the admin website.

Requirements:

- Full-screen mode.
- Large readable order cards.
- Table identification.
- Item quantities.
- Preparation status.
- Elapsed order time.
- Simple status controls.
- Real-time updates.
- Connection recovery.
- Optional sound notifications.
- Mute controls if sound notifications are implemented.

Do not create a third frontend application.

### 5.9 Step 9 — Order History

Implement:

- Historical order listing.
- Order detail viewing.
- Date filtering.
- Status filtering.
- Historical price display.
- Historical item information.
- Table references.
- Order timestamps.

Historical records must remain accurate after menu changes.

### 5.10 Step 10 — Phase 2 Testing

Execute relevant:

- Frontend unit tests.
- Backend API tests.
- Database integration tests.
- Authorization tests.
- Transaction rollback tests.
- Idempotency tests.
- Invalid table tests.
- Unavailable dish tests.
- Price manipulation tests.
- Real-time synchronization tests.
- Playwright end-to-end tests.

Verify failure scenarios:

- Network disconnects during order submission.
- Successful order creation with a lost response.
- Repeated submission requests.
- Invalid or revoked table tokens.
- Price changes before order confirmation.
- Dishes becoming unavailable.
- Unauthorized status updates.
- Real-time connection interruption.

### 5.11 Phase 2 Acceptance Criteria

- Each active table has a usable QR code.
- Customer menu identifies the correct table.
- My Plate works across normal navigation.
- Orders are created using authoritative prices.
- Invalid orders are rejected.
- Duplicate requests do not create duplicate orders.
- Orders appear on admin and kitchen displays.
- Staff can update valid order statuses.
- Status changes synchronize across connected displays.
- Order history preserves accurate information.
- Failed submissions are handled safely.
- No unresolved critical data-integrity or authorization defects.

### 5.12 Documentation Deliverables

Create or update:

- docs/API.md
- docs/DATABASE.md
- README.md
- Database migrations.
- API request and response examples.
- Relevant test documentation.

### 5.13 Phase 2 Approval Gate

Demonstrate:

Scan QR → Browse menu → Add dishes to My Plate → Submit order → Admin receives order → Kitchen prepares order → Staff marks order served → Order appears in history.

Demonstrate duplicate submission protection and invalid-order rejection.

Return the phase completion report.

Stop and wait for explicit Phase 3 approval.

---

## 6. Phase 3 — Production Readiness

**Objective:** Verify, secure and deploy Cloud7 Restaurant for real restaurant usage.

### 6.1 Step 1 — Codebase Audit

Review:

- Project organization.
- Dependency usage.
- Duplicate logic.
- Dead code.
- Error handling.
- Environment configuration.
- Database migrations.
- API contracts.
- Frontend responsiveness.
- Documentation accuracy.

Remove unnecessary code only when safe.

Do not introduce unrelated refactoring.

### 6.2 Step 2 — Security Hardening

Verify:

- Staff authentication.
- Staff authorization.
- Final staff permission matrix.
- Database RLS.
- Storage policies.
- API authorization.
- Table token protection.
- Server-side price validation.
- Input validation.
- Order idempotency.
- Request size limits.
- Proportionate abuse protection.
- CORS configuration.
- Secret management.
- Dependency security.
- Sensitive log handling.

Use verified security skills where available.

Resolve critical findings before production deployment.

### 6.3 Step 3 — Performance Optimization

Evaluate:

- Customer menu loading performance.
- Image sizes.
- Frontend bundle sizes.
- Database query efficiency.
- Real-time subscription behavior.
- API response behavior.
- Mobile network usability.
- Kitchen display stability.

Optimize measured bottlenecks.

Avoid speculative optimization.

### 6.4 Step 4 — Comprehensive Testing

Execute:

- Frontend unit tests.
- Backend unit tests.
- Integration tests.
- Database policy tests.
- Storage authorization tests.
- End-to-end browser tests.
- Mobile responsiveness tests.
- Accessibility checks.
- Network failure tests.
- Order recovery tests.
- Duplicate-order tests.
- Concurrent order submission tests.

Record the actual results.

Report skipped, failed and blocked tests separately.

### 6.5 Step 5 — Docker

Implement:

- FastAPI Dockerfile.
- Appropriate dependency installation.
- Secure container configuration.
- Health checks.
- Docker ignore rules.
- Docker Compose configuration where useful.

Verify:

- Docker daemon availability.
- Successful image build.
- Successful container startup.
- Health endpoint response.
- Backend functionality inside the container.

Do not claim Docker readiness without executing relevant container checks.

### 6.6 Step 6 — GitHub Actions

Implement CI workflows for:

- Customer frontend.
- Admin frontend.
- Python backend.
- Relevant automated tests.

Configure controlled deployment workflows.

Requirements:

- Reproducible dependency installation.
- Type checking.
- Linting.
- Build verification.
- Test execution.
- Secure secret handling.
- Independent frontend deployment.
- Deployment traceability.

Do not push changes or enable production deployment without approval.

### 6.7 Step 7 — Hosting Evaluation

Confirm hosting suitability for:

- Customer frontend.
- Admin frontend.
- FastAPI backend.
- Supabase services.

Initial frontend hosting preference: Cloudflare.

Evaluate Python hosting based on:

- FastAPI compatibility.
- Docker compatibility.
- Cold-start behavior.
- Reliability.
- Free-tier limitations.
- Request limits.
- Security.
- Actual operating cost.

Document limitations and upgrade options.

Obtain approval before introducing paid services.

### 6.8 Step 8 — Production Configuration

Prepare:

- Separate production environment configuration.
- Approved production domains.
- Production Supabase configuration.
- Staff accounts.
- Restaurant branding.
- Actual restaurant menu.
- Actual table records.
- Production QR codes.
- Production storage policies.
- Backup and recovery procedures.

Do not copy development credentials into production.

Do not populate production with demonstration orders.

### 6.9 Step 9 — Controlled Deployment

After explicit approval:

- Deploy the customer frontend.
- Deploy the admin frontend.
- Deploy the Python backend.
- Apply reviewed production database migrations.
- Configure environment variables securely.
- Verify production URLs.
- Verify API connectivity.
- Verify staff authentication.
- Verify image delivery.
- Verify real-time synchronization.

The customer and admin websites must remain independently deployable.

### 6.10 Step 10 — Physical Restaurant Testing

Test using actual restaurant equipment:

- Customer Android phones.
- Customer iPhones.
- Staff computers or tablets.
- Intended kitchen television or monitor.
- Restaurant Wi-Fi.
- Mobile data connections.
- Printed table QR codes.

Execute realistic operational scenarios:

- Multiple customers browsing simultaneously.
- Multiple tables submitting orders.
- Multiple dishes in one order.
- Repeated orders from the same table.
- Menu price updates during service.
- Sold-out dishes during service.
- Kitchen display reconnection.
- Temporary internet interruption.
- Order submission retries.
- Staff session expiration.
- Invalid QR code access.

Verify the system with restaurant staff before operational handover.

### 6.11 Step 11 — Operational Handover

Provide simple instructions covering:

- Staff login.
- Adding dishes.
- Updating prices.
- Uploading photographs.
- Marking dishes sold out.
- Managing tables.
- Printing QR codes.
- Accepting orders.
- Operating the kitchen display.
- Viewing order history.
- Handling network failures.
- Reporting problems.
- Backup and recovery procedures.

Restaurant staff must be able to perform routine operations without developer assistance.

### 6.12 Phase 3 Acceptance Criteria

- Customer website deployed successfully.
- Admin website deployed successfully.
- FastAPI backend deployed successfully.
- Production database and storage configured securely.
- Critical automated tests pass.
- Staff authentication and authorization verified.
- Duplicate order protection verified.
- Real-time recovery verified.
- Actual printed QR codes tested.
- Kitchen display tested on intended hardware.
- Production configuration documented.
- Hosting costs and limitations documented.
- Recovery procedures documented.
- No unresolved critical security or data-integrity defects.
- Restaurant owner or authorized representative approves operational use.

### 6.13 Documentation Deliverables

Create or finalize:

- README.md
- docs/DATABASE.md
- docs/API.md
- docs/TESTING.md
- docs/DEPLOYMENT.md
- Docker configuration.
- CI/CD workflows.
- Operational handover instructions.

### 6.14 Final Approval Gate

Return the complete production readiness report.

Do not declare production readiness based only on successful local builds.

If physical restaurant testing, security verification or critical workflow testing remains incomplete, report the system as not fully production-verified.

Wait for final release approval.

---

## 7. Phase Dependencies

| Phase | Dependency | Required Outcome |
|---|---|---|
| Phase 0 | Approved documentation and workspace | Verified environment |
| Phase 1 | Phase 0 approval | Working digital menu and administration |
| Phase 2 | Phase 1 approval | Working customer-to-kitchen ordering |
| Phase 3 | Phase 2 approval | Verified production deployment |

Do not skip approval gates.

Do not implement unrelated future-phase features.

## 8. Mandatory Testing Checkpoints

Testing must occur throughout development, not only during Phase 3.

### Checkpoint A — Foundation

- Both frontend applications start.
- Environment configuration works.
- Supabase connectivity works.
- Staff authentication works.

### Checkpoint B — Menu Operations

- Menu CRUD works.
- Category CRUD works.
- Image management works.
- Public menu reflects changes.
- Unauthorized modifications are rejected.

### Checkpoint C — Ordering

- Table validation works.
- My Plate works.
- Order submission works.
- Server-side pricing works.
- Duplicate protection works.

### Checkpoint D — Kitchen Operations

- Orders arrive correctly.
- Status transitions work.
- Real-time updates synchronize.
- Disconnections recover safely.

### Checkpoint E — Production

- Production services are reachable.
- Critical security checks pass.
- End-to-end workflows pass.
- Physical restaurant testing is complete.

## 9. Bug Severity and Release Rules

| Severity | Definition | Release Rule |
|---|---|---|
| Critical | Security breach, lost orders, duplicate orders or data corruption | Blocks release |
| High | Major operational feature failure | Blocks affected phase approval |
| Medium | Recoverable issue affecting usability or functionality | Document and resolve or obtain approval |
| Low | Minor visual or non-critical issue | May be deferred with documentation |

Never hide unresolved issues.

Never mark a feature complete solely because its interface exists.

## 10. Skill Usage Strategy

| Skill | Intended usage |
|---|---|
| Supabase | Database, Auth, RLS, Storage and Realtime |
| Frontend Design | Customer and admin UI implementation |
| Playwright | Browser testing and responsive verification |
| Security Best Practices | Security-sensitive implementation and audits |
| GitHub Fix CI | Diagnosing and resolving CI failures |

Use only installed, verified skills.

Read relevant skill instructions before applying them.

If a skill is unavailable, report the limitation and use appropriate verified documentation or tools.

## 11. Mandatory Phase Completion Report

At the end of each phase, provide:

### Phase Information

- Phase name.
- Authorized scope.
- Completion status.

### Implementation

- Features implemented.
- Files created.
- Files modified.
- Dependencies introduced.
- Architecture decisions.

### Verification

- Commands executed.
- Tests passed.
- Tests failed.
- Tests skipped.
- Tests blocked.
- Browser verification results.
- Security verification results.

### Remaining Work

- Known bugs.
- Unresolved blockers.
- Technical limitations.
- Decisions requiring approval.
- Recommended next action.

### Final Status

Use one of:

- COMPLETE — READY FOR APPROVAL
- PARTIALLY COMPLETE — REVIEW REQUIRED
- BLOCKED — ACTION REQUIRED

Do not begin the next phase automatically.

## 12. Development Progress Tracker

### Phase 0 — Environment Verification

- [x] Workspace verified.
- [x] Development tools verified.
- [x] Docker daemon verified or limitation documented.
- [x] Skills verified.
- [x] Supabase MCP connectivity verified.
- [x] Documentation reviewed.
- [ ] Phase 1 approved.

### Phase 1 — Foundation and Digital Menu

- [ ] Project foundation.
- [ ] Supabase foundation.
- [ ] Customer website.
- [ ] Admin website.
- [ ] Staff authentication.
- [ ] Category management.
- [ ] Menu management.
- [ ] Image management.
- [ ] Sample data.
- [ ] Menu synchronization.
- [ ] Phase 1 testing.
- [ ] Phase 1 approved.

### Phase 2 — Live Restaurant Operations

- [ ] FastAPI backend.
- [ ] Table management.
- [ ] QR code management.
- [ ] My Plate.
- [ ] Secure order processing.
- [ ] Idempotency.
- [ ] Live admin orders.
- [ ] Order status workflow.
- [ ] Kitchen display.
- [ ] Order history.
- [ ] Phase 2 testing.
- [ ] Phase 2 approved.

### Phase 3 — Production Readiness

- [ ] Codebase audit.
- [ ] Security hardening.
- [ ] Performance optimization.
- [ ] Comprehensive testing.
- [ ] Docker verification.
- [ ] CI/CD verification.
- [ ] Hosting approval.
- [ ] Production configuration.
- [ ] Deployment approval.
- [ ] Production deployment.
- [ ] Physical restaurant testing.
- [ ] Operational handover.
- [ ] Final release approval.

Update this tracker only when corresponding work has actually been completed and verified.

## 13. Future Roadmap — Outside Initial Scope

Potential future enhancements:

- Billing and POS.
- GST invoices.
- Payment integration.
- Inventory management.
- Advanced analytics.
- Customer loyalty.
- Multi-restaurant support.
- AWS infrastructure migration.

These are future possibilities, not authorized implementation tasks.

## 14. Current Authorization

Phase 0 environment verification is complete. Phase 1 remains pending explicit approval.

Only Phase 1 planning and implementation explicitly approved by the user may proceed.
Do not initialize applications, install application dependencies, modify databases, deploy services or begin Phase 1 implementation without that approval.

Do not initialize applications, install application dependencies, modify remote databases, push repository changes or deploy services until the relevant explicit approval is received.

---

**End of Development Roadmap**
## Phase 1 checkpoint and Phase 2.1 backlog

Phase 1 is functionally implemented at commit `ea80199`; outstanding acceptance
tests remain tracked: authenticated CRUD/Storage, cross-restaurant isolation,
cross-browser themes, responsive/logout testing, sample removal verification,
Supabase warnings and page-fold refinement.

Phase 2.1 is approved for local database/API foundation design. The ordering
migration is prepared but must not be applied remotely until explicit approval.
