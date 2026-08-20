# Changelog

All notable changes to this project are documented here.

## 0.1.1

Test/docs-only release — no `app/`/`lib/` runtime code changed. Generating this gem's dummy app for
the first time on a real Postgres surfaced two real bugs its specs had never actually caught:

- Fixed a real test-isolation bug: `accrual_spec.rb` and `order_completed_subscriber_spec.rb` both
  created a line item directly via factory, then expected `order.item_total` to reflect it — but
  Spree only recalculates that column through its real order-update pipeline, which a direct
  factory create bypasses entirely (the normal checkout flow triggers it; this test fixture never
  did). Calling that pipeline alone was intermittently insufficient too — `order` could already
  have a stale, memoized empty `line_items` association loaded from earlier in its own
  creation/validation, and `update_totals` summed that instead of querying fresh. An explicit
  `order.reload` immediately before recalculating fixes it — verified stable across 5+ repeated
  full-suite runs (was flaky before, depending on run/example order).
- Normalized `config/locales/en.yml` via `i18n-tasks normalize` (pre-existing, unrelated gap).

Full suite: 32 examples, 0 failures (was flaky, up to 6 failures depending on run order).
Coverage: 75.00% (63/84 lines). Brakeman clean.

## 0.1.0

- First release: points-based loyalty program for Spree Commerce, POS-agnostic by design.
- Accrual on `order.completed` for logged-in customers, based on `item_total` (not the order
  total — delivery fees excluded).
- Redemption grants real `Spree::StoreCredit`, spendable through the store's existing Store
  Credit payment method — no new checkout code.
- Full ledger (`SpreeLoyalty::Transaction`), not just a running balance.
- Admin: read-only Loyalty Accounts / Loyalty Transactions pages, plus a manual points-adjustment
  action for service recovery.
- Small Store API surface (`GET`/`POST /api/v3/store/loyalty_account`) for storefront
  integration — verified end to end against a real Next.js storefront (balance display,
  redemption form, order-confirmation earn message).
- Fixed a real bug found during that end-to-end verification: `Spree::StoreCredit#amount` is a
  decimal column, serialized as a JSON string over the API, not a number — the storefront
  reference implementation's naive `.toFixed()` call crashed on it despite the redemption having
  already succeeded server-side. Fixed by coercing with `Number(...)` before formatting.
