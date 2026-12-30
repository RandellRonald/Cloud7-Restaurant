# Cloud7 Restaurant — Product Requirements Document

**Version:** 1.0  
**Status:** Initial development baseline  
**Product:** Cloud7 Restaurant  
**Product Type:** Cloud-based restaurant management and QR ordering system

---

## 1. Product Overview

Cloud7 Restaurant is a lightweight, cloud-based restaurant management system that connects customers, restaurant staff and kitchen operations through two independently deployed websites with a shared backend.

The system replaces traditional printed menus with an interactive digital menu while enabling table-specific ordering, centralized menu management and real-time kitchen operations.

The product must prioritize simplicity, reliability, usability, security and low operating costs.

## 2. Product Objectives

- Provide a premium digital restaurant menu.
- Allow customers to access the menu through table-specific QR codes.
- Enable customers to browse without registration or login.
- Support both traditional waiter-assisted ordering and digital self-ordering.
- Allow restaurant staff to manage menu content without technical knowledge.
- Deliver customer orders to the kitchen in real time.
- Reduce ordering errors and operational delays.
- Minimize initial infrastructure and maintenance costs.
- Establish a foundation for future billing and POS integration.

## 3. Product Principles

- Mobile-first development.
- Simple and intuitive user experience.
- Maximum practical reliability.
- Minimum necessary engineering complexity.
- Centralized and consistent restaurant data.
- Secure administrative operations.
- Low-cost cloud infrastructure.
- Modular and maintainable implementation.
- No unnecessary features or dependencies.
- No unfinished or non-functional controls presented as completed features.

## 4. System Overview

The system consists of two independently deployable websites.

### 4.1 Customer Website

A public-facing website accessible through table-specific QR codes or a general menu link.

Primary functions:

- Digital menu browsing.
- Category navigation.
- Dish information.
- My Plate.
- Table identification.
- Order submission.
- Order confirmation.

### 4.2 Admin Website

A protected website accessible only to authorized restaurant staff.

Primary functions:

- Dashboard.
- Menu management.
- Category management.
- Image management.
- Table management.
- QR code management.
- Live order management.
- Kitchen display.
- Order history.
- Restaurant settings.

Both websites must use a shared backend and centralized database.

## 5. Target Users

### 5.1 Customers

Restaurant visitors who want to browse the menu, select dishes or submit orders.

Customers must not be required to install an application or create an account.

### 5.2 Restaurant Administrator

Authorized personnel responsible for managing menu items, prices, categories, tables, restaurant branding and operational settings.

### 5.3 Restaurant Staff

Authorized personnel responsible for receiving, reviewing and updating customer orders.

### 5.4 Kitchen Staff

Authorized personnel responsible for viewing incoming orders and updating preparation status.

## 6. Customer Website Requirements

### 6.1 QR-Based Menu Access

- Each restaurant table must have a unique QR code.
- Scanning the QR code must open the customer website.
- The system must identify the associated table securely.
- Customers must not need to manually enter a table number during normal QR-based ordering.
- Invalid or inactive table links must display a clear error.
- General menu links must support browsing without table identification.
- Order submission must require a valid table association.

### 6.2 Digital Menu Experience

The menu must resemble a premium physical restaurant menu book.

Requirements:

- Elegant restaurant-style typography.
- Realistic menu page layouts.
- Smooth page-turn or swipe interactions.
- Touch-friendly navigation.
- Previous and next page controls.
- Category-based navigation.
- Responsive layouts for different screen sizes.
- Accessible navigation alternatives to page-turn gestures.
- Clear dish names and prices.
- Optional dish photographs.
- Optional dish descriptions.
- Visible availability status.

The menu must remain usable without animations or dish images.

The digital menu must not sacrifice readability, loading speed or accessibility for visual effects.

### 6.3 Menu Categories

Customers must be able to browse available categories.

Example categories:

- Starters
- Main Course
- Rice and Biryani
- Beverages
- Desserts

These categories are examples only. Restaurant staff must be able to create and manage their own categories.

### 6.4 Menu Item Information

Each menu item must support:

- Dish name.
- Category.
- Price in INR.
- Optional description.
- Optional image.
- Availability status.
- Display order.

Unavailable items must not be orderable.

### 6.5 Traditional Ordering

Customers must be able to use the digital menu only for browsing and place their orders through restaurant staff.

Digital self-ordering must not be mandatory.

### 6.6 My Plate

My Plate is the customer's temporary order selection.

Customers must be able to:

- Add dishes.
- Increase quantities.
- Decrease quantities.
- Remove dishes.
- View selected items.
- View individual item prices.
- View quantities and subtotals.
- View the estimated order total.
- Continue browsing without losing selections.
- Clear their selection.

My Plate must remain available during normal navigation and page refreshes.

Selections must be isolated appropriately between different table sessions.

The server must validate all prices, quantities and availability before accepting an order.

### 6.7 Order Submission

The customer must be able to submit the selected dishes using an Order Now action.

Before submission:

- Validate the table association.
- Validate selected dishes.
- Validate quantities.
- Validate current prices.
- Validate availability.
- Display the order summary.

During submission:

- Prevent accidental duplicate submissions.
- Display a clear loading state.
- Handle network failures safely.

After successful submission:

- Display order confirmation.
- Display an order reference.
- Confirm the associated table.
- Clear My Plate only after confirmed success.
- Deliver the order to the restaurant's live order system.

Failed submissions must not silently remove customer selections.

## 7. Admin Website Requirements

### 7.1 Staff Authentication

- Administrative access must require authentication.
- Only authorized staff may access protected functions.
- Administrative operations must be protected at the backend and database levels.
- Customer accounts must not be required.
- Hiding administrative controls in the frontend alone is insufficient security.

### 7.2 Admin Dashboard

The dashboard must provide a clear operational overview.

Initial information:

- Active orders.
- Pending orders.
- Preparing orders.
- Ready orders.
- Available menu items.
- Unavailable menu items.
- Navigation to major administrative functions.

Advanced analytics are outside the initial scope.

### 7.3 Category Management

Authorized staff must be able to:

- Create categories.
- Edit category names.
- Reorder categories.
- Activate or deactivate categories.
- Remove categories safely.

Category removal must not unintentionally delete associated menu items or historical records.

### 7.4 Menu Management

Authorized staff must be able to:

- Add new dishes.
- Edit existing dishes.
- Update prices.
- Update descriptions.
- Change categories.
- Upload or replace images.
- Remove images.
- Reorder dishes.
- Mark dishes as sold out.
- Restore dish availability.
- Remove or archive dishes safely.

Menu changes must become visible on the customer website without requiring a new application deployment.

Historical orders must remain accurate after menu modifications.

### 7.5 Image Management

- Dish photographs must be optional.
- Support JPG, PNG and WebP image uploads.
- Validate file types and file sizes.
- Optimize images before permanent storage.
- Prefer WebP for optimized delivery.
- Store images in Supabase Storage.
- Store image references rather than Base64 image data in the database.
- Use lazy loading where appropriate.
- Allow authorized staff to replace and remove images.
- Provide a visually acceptable fallback for dishes without photographs.

Initial optimization targets:

- Maximum upload size: 10 MB.
- Maximum optimized image dimension: approximately 1200 pixels.
- Preferred optimized image size: approximately 100–200 KB where practical.

Image quality must remain suitable for a premium restaurant menu.

### 7.6 Table Management

Authorized staff must be able to:

- Create restaurant tables.
- Assign table names or numbers.
- Edit table information.
- Activate or deactivate tables.
- View associated QR codes.
- Download QR codes for printing.
- Regenerate table access tokens when necessary.

Table identifiers must be unique.

Inactive tables must not accept new customer orders.

### 7.7 QR Code Management

- Generate a unique QR code for each active table.
- Associate QR codes with the correct customer website and table token.
- Support downloading QR codes.
- Ensure printed QR codes remain usable across normal menu updates.
- Allow compromised table tokens to be replaced.

The system must not assume that QR access proves a customer's physical presence inside the restaurant.

## 8. Order Management

### 8.1 Live Orders

New customer orders must appear on the admin website in near real time.

Each order must display:

- Order reference.
- Table number or name.
- Order creation time.
- Ordered dishes.
- Item quantities.
- Order total.
- Current order status.

### 8.2 Order Status Workflow

The initial workflow is:

New → Accepted → Preparing → Ready → Served

Authorized staff must be able to update order status.

The system must:

- Validate status transitions.
- Prevent unauthorized modifications.
- Maintain consistent status across connected displays.
- Preserve order timestamps.
- Support safe cancellation or rejection where operationally necessary.

### 8.3 Order History

Authorized staff must be able to:

- View previous orders.
- View order details.
- Identify associated tables.
- View order timestamps.
- View final order status.
- View historical prices and totals.
- Filter orders by relevant status or date.

Completed orders must not disappear when menu items are edited or removed.

## 9. Kitchen Display System

The kitchen display must be included within the admin website.

A separate third frontend application is not required.

### 9.1 Kitchen Display Requirements

- Full-screen display mode.
- Support for television and large monitor layouts.
- Large, readable order cards.
- Clear table identification.
- Visible item quantities.
- Clear order status.
- Real-time incoming orders.
- Elapsed time since order creation.
- Visual distinction between preparation stages.
- Simple status update controls.
- Automatic recovery after temporary network interruptions.

### 9.2 Kitchen Notifications

Optional audible notifications may be provided for incoming orders.

Notifications must:

- Avoid repeated unnecessary alerts.
- Support mute controls.
- Respect browser autoplay restrictions.
- Never prevent orders from appearing visually.

## 10. Restaurant Settings

Authorized administrators must be able to configure:

- Restaurant name.
- Restaurant logo.
- Menu branding.
- Restaurant contact information, where applicable.
- Basic visual preferences supported by the approved design.

Restaurant-specific information must not be unnecessarily hardcoded.

The system is initially intended for a single restaurant while remaining reusable for future restaurant deployments.

Multi-tenant SaaS functionality is not part of the initial release.

## 11. Sample Data

Development and demonstration environments must support realistic sample data.

Sample data may include:

- Menu categories.
- Menu items.
- Dish photographs.
- Prices.
- Restaurant tables.

Requirements:

- Sample data must be editable and removable.
- Sample images must follow the normal storage workflow.
- Sample data must not be permanently embedded in application components.
- Production environments must not automatically receive demonstration orders.
- Removing sample data must not damage the application.

## 12. Data Requirements

The initial system must support the following core data entities:

| Entity | Purpose |
|---|---|
| restaurant_settings | Restaurant information and branding |
| categories | Menu category management |
| menu_items | Dishes, prices and availability |
| restaurant_tables | Table information and access tokens |
| orders | Customer order records |
| order_items | Individual ordered dishes and historical prices |

Staff identity and authorization must be managed through Supabase Auth and an appropriate trusted authorization mechanism.

The final schema, constraints, relationships, indexes and security policies must be documented separately in DATABASE.md.

### 12.1 Financial Data

- Store monetary values as integer paise.
- Display prices in Indian rupees.
- Calculate authoritative totals on the server.
- Preserve historical item names and price snapshots.
- Never trust client-provided order totals.

### 12.2 Data Integrity

- Use appropriate database constraints.
- Prevent invalid quantities.
- Prevent orders for unavailable items.
- Prevent orders from inactive tables.
- Prevent duplicate order creation.
- Use atomic database transactions for order creation.
- Preserve historical order information.

## 13. Approved Technology Baseline

| Layer | Technology |
|---|---|
| Customer frontend | React, TypeScript, Vite |
| Admin frontend | React, TypeScript, Vite |
| Styling | Tailwind CSS |
| Routing | React Router |
| Backend | Python FastAPI |
| Validation | Pydantic |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| Image storage | Supabase Storage |
| Real-time communication | Supabase Realtime |
| Containerization | Docker |
| CI/CD | GitHub Actions |
| Frontend testing | Vitest |
| Backend testing | Pytest |
| End-to-end testing | Playwright |
| Initial frontend hosting | Cloudflare |
| Future cloud infrastructure | AWS, where justified |

Detailed implementation decisions must be maintained in ARCHITECTURE.md.

Python backend hosting must be finalized before production deployment.

## 14. Non-Functional Requirements

### 14.1 Performance

- Prioritize fast loading on mobile networks.
- Optimize image delivery.
- Avoid unnecessary JavaScript dependencies.
- Avoid excessive animation workloads.
- Minimize unnecessary database requests.
- Keep the customer menu responsive during normal usage.

### 14.2 Reliability

- Handle failed requests gracefully.
- Prevent duplicate orders through idempotency.
- Preserve customer selections during recoverable failures.
- Recover real-time subscriptions after disconnection.
- Reconcile missed order updates after reconnection.
- Display meaningful errors rather than silent failures.

### 14.3 Security

- Enable Row Level Security on exposed database tables.
- Enforce staff authorization.
- Protect administrative operations.
- Validate all critical inputs server-side.
- Never expose privileged credentials in frontend applications.
- Store secrets using environment variables.
- Restrict storage modifications to authorized users.
- Apply reasonable protection against order spam and abuse.
- Avoid collecting unnecessary customer personal information.

### 14.4 Accessibility

- Maintain readable text and adequate contrast.
- Provide accessible buttons and controls.
- Support keyboard navigation where applicable.
- Avoid relying exclusively on colors for order status.
- Provide reduced-motion alternatives.
- Maintain usable touch targets.

### 14.5 Compatibility

Support modern versions of:

- Google Chrome.
- Microsoft Edge.
- Safari.
- Android mobile browsers.
- iPhone mobile browsers.

Support mobile phones, tablets, desktop computers and kitchen television displays.

### 14.6 Maintainability

- Use clear project organization.
- Maintain reusable components.
- Document important implementation decisions.
- Manage database changes through migrations.
- Maintain separate development and production configurations.
- Avoid unnecessary infrastructure complexity.

### 14.7 Cost Efficiency

- Prefer suitable free-tier services during development.
- Avoid paid services without explicit approval.
- Monitor infrastructure usage and limitations.
- Avoid unnecessary subscriptions.
- Do not assume free-tier infrastructure provides guaranteed production availability.

## 15. Development Phases

### Phase 1 — Foundation and Digital Menu

Deliverables:

- Project foundation.
- Customer website.
- Premium digital menu interface.
- Admin website foundation.
- Staff authentication.
- Supabase database integration.
- Category management.
- Menu management.
- Image storage and optimization.
- Editable sample data.
- Customer menu synchronization.

Acceptance criteria:

- Customers can browse the menu on mobile devices.
- Authorized staff can create, edit and remove menu items safely.
- Staff can update prices and availability.
- Staff can upload and replace dish photographs.
- Menu changes appear on the customer website.
- Unauthorized users cannot modify menu data.

### Phase 2 — Ordering and Kitchen Operations

Deliverables:

- Python FastAPI backend.
- Table management.
- Table-specific QR codes.
- My Plate.
- Secure order submission.
- Server-side price validation.
- Live order management.
- Order status workflow.
- Kitchen display.
- Order history.

Acceptance criteria:

- Customers can scan a valid table QR code.
- Customers can select dishes and submit orders.
- Orders are associated with the correct table.
- Orders appear on the admin and kitchen displays.
- Staff can update order status.
- Duplicate requests do not create duplicate orders.
- Invalid prices, unavailable dishes and invalid tables are rejected.
- Historical orders remain accurate after menu changes.

### Phase 3 — Production Readiness

Deliverables:

- Security hardening.
- Comprehensive automated testing.
- Responsive browser testing.
- Docker configuration.
- CI/CD workflows.
- Production environment configuration.
- Approved cloud deployment.
- Operational documentation.
- Physical restaurant testing.

Acceptance criteria:

- Customer and admin websites are independently accessible.
- Staff authentication and authorization are verified.
- Critical order workflows pass end-to-end tests.
- Network failure and reconnection scenarios are tested.
- Database and storage security policies are verified.
- QR codes are tested using physical mobile devices.
- Kitchen display is tested on the intended restaurant screen.
- No unresolved critical security or data-integrity defects remain.

## 16. Out of Scope

The following features must not be implemented during the initial release:

- Online payment processing.
- Payment gateway integration.
- Billing and POS functionality.
- GST invoice generation.
- Inventory management.
- Ingredient tracking.
- Delivery management.
- Third-party food delivery integration.
- Customer registration.
- Customer loyalty programs.
- Native Android or iOS applications.
- Multi-restaurant SaaS subscriptions.
- AI-powered recommendations.
- Advanced business analytics.
- Kubernetes.
- Microservices.
- Unnecessary distributed infrastructure.

Future features require separate approval.

## 17. Product Success Criteria

The initial release is successful when:

- Customers can access the digital menu without assistance.
- The menu is visually premium and easy to navigate.
- Staff can manage menu content without developer involvement.
- Customers can submit valid table-associated orders.
- Kitchen staff receive orders reliably.
- Order statuses remain consistent across connected staff displays.
- Unauthorized users cannot modify protected data.
- Duplicate order submissions are prevented.
- Historical order records remain accurate.
- The restaurant can operate the system with manageable infrastructure costs.
- The complete workflow has been verified inside the actual restaurant.

## 18. Risks and Constraints

| Risk | Mitigation |
|---|---|
| Unstable restaurant internet | Clear error handling, reconnection and order reconciliation |
| Duplicate order submissions | Server-side idempotency and transactional order creation |
| Copied table QR codes | Revocable tokens and reasonable abuse protection |
| Unauthorized administrative access | Staff authentication, authorization and RLS |
| Incorrect client-side prices | Server-side authoritative price validation |
| Large dish photographs | Image optimization and lazy loading |
| Free-tier service limitations | Usage monitoring and approved upgrade planning |
| Backend cold starts | Evaluate hosting suitability before production |
| Missed real-time events | Reconnection and database reconciliation |
| Excessive engineering complexity | Strict phase boundaries and approved technology stack |

## 19. Change Management

This document defines the approved initial product scope.

Any major changes to features, architecture, infrastructure, security requirements or operating costs must be documented and approved before implementation.

Codex must not silently expand the product scope.

## 20. Development Authorization

The existence of this document does not authorize implementation.

The current environment audit must be completed and reviewed.

Each development phase requires explicit approval before implementation begins.

All development must follow the root AGENTS.md instructions.

---

**End of Product Requirements Document**