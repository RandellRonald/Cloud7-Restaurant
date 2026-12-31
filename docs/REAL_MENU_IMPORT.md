# Cloud7 Real Menu Import — Dry Run

Status: prepared locally; no remote import or database mutation performed.

The catalog is now treated as a reusable food-template library. Templates are
not published, priced or available for ordering until a manager creates an
actual restaurant dish from one and supplies a selling price.

## Source

The supplied structured catalog is the import source. Prices are rupees and
must be converted by multiplying by 100 before writing integer paise. The
catalog contains stable product codes, variant labels, combo inclusions and
explicit fixed prices.

## Dry-run classification

- Main customer categories: 9 (`Mandi`, `Arabic`, `Indian`, `Chinese`,
  `Starters & Fries`, `Shawarma`, `Combos & Solo Meals`, `Beverages`, `Extras`).
- Nested groups identified: 15+ (Indian biriyani/bread/curries; Chinese rice,
  noodles, soups and protein groups; beverage groups).
- Product records: must be calculated from the normalized manifest before the
  final import; shared records are required for repeated `Dragon Chicken`,
  bread/extras and other cross-category placements.
- Variant families: portions, protein choices, flavour choices, wrap/plate
  choices, single serves and fixed-price combo definitions.
- Duplicate handling: `Dragon Chicken` reuses `CNV004`; bread records reused by
  Extras; repeated screenshot entries must map to one stable product code.
- Invalid prices detected in the supplied text: none syntactically; all must
  still pass positive-integer-paise validation.
- Existing demonstration records: not safe to identify by name alone. No
  deletion or archival is proposed in this dry run.

## Ambiguities requiring confirmation

1. `MND010` combines Beef Mandi and Beef Rib Mandi. Confirm whether these are
   two varieties at the same three prices or one display name.
2. Confirm whether wrap choices apply to Shawarma plates as well as rolls.
3. Confirm whether `Ginger / Garlic Gobi` is one product with a flavour choice
   or two distinct products.
4. Confirm which products receive the 12:00–18:00 premium-meals schedule.

## Required database impact

The current schema has one scalar `menu_dishes.price_paise`. Existing order,
billing and waiter operations snapshot that scalar. To preserve authoritative
variant prices without duplicating menus, a scoped migration is required for a
restaurant-owned `menu_dish_variants` relation with stable IDs, product codes,
display names, integer-paise prices, availability and ordering references.
Order request schemas, atomic order functions, waiter APIs, bill snapshots,
kitchen labels and customer/waiter state must then accept and persist a
`variant_id`.

This migration is not applied. Final import is also not applied.

The approved food-template relation is now tracked in
`supabase/migrations/20261231103000_food_template_library.sql`.

The approved variant relation is tracked in
`supabase/migrations/20261231100000_menu_dish_variants.sql`.
Both migrations were applied to `cloud7-restaurant-dev` after adding and
reviewing RLS policies and explicit Data API grants. No template rows were
inserted automatically; catalog preload remains a separate data-import step.

## Development preload

The supplied catalog was imported idempotently into `public.food_templates`
using `template_code` as the unique key. The verified result is **162 unique
templates**, **162 active templates**, and **36 templates with suggested
portion labels**. No selling prices, menu-dish rows, publication flags or
restaurant records were created or changed by this import.
It intentionally contains no grants or RLS policies until the manager access
model is reviewed against the existing tenant authorization functions.

## Existing pricing finding

The current demonstration data contains values such as `680`, which render as
₹6.80 under the correct paise conversion. The supplied catalog says ₹680 and
therefore requires an explicit fixture-provenance decision. No blanket
multiplication and no proposed pricing-correction migration were executed.
