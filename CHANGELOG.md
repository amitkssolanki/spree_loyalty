# Changelog

All notable changes to this project are documented here.

## 0.1.3

Accrual is idempotent (OI-162 #15). **One migration** (an index; no data change).

- `SpreeLoyalty::Accrual` awarded an order's points again every time `order.completed` was handled (a subscriber
  job retried after a partial write, a re-published event). It now takes the account's row lock and does nothing
  for an order that already has its `earned` row; the lock also serializes two concurrent accruals on one account.
- New unique index `index_spree_loyalty_transactions_on_source_and_kind` on `(source_type, source_id, kind)`, the
  database backstop, with a matching model validation. Rows without a source (manual adjustments) are
  unconstrained. If two runs ever pass the check together, the loser's whole transaction rolls back.
- The migration checks for existing duplicates first and, if it finds any, stops with the rows to look at,
  changing nothing. Both production databases were checked read-only before release: 0 loyalty transactions,
  0 duplicates. Hosts: `bin/rails railties:install:migrations FROM=spree_loyalty` then `db:migrate`.

## 0.1.2

Security fix — a real double-spend race in `SpreeLoyalty::Redemption`, found and reproduced live
during a security review (not hypothetical): the service validated `points <= account.points_balance`,
then later wrote `account.points_balance - points` computed in Ruby, with no row lock in between.
Two concurrent redemptions for the same account (a double-clicked "Redeem" button, two tabs, or a
scripted request) both read the same pre-redemption balance, both passed validation, and both
created a real `Spree::StoreCredit` — netting more spendable store credit (real money value) than
the customer ever had points for. Reproduced against real Postgres: 100 points + two concurrent
100-point redemptions produced **two** store credits ($2.00) from a $1.00-worth balance.

Fixed by taking a pessimistic row lock (`account.lock!`) at the start of the transaction and
moving `validate!` inside it, so the read-validate-write sequence is serialized: the second
redemption waits, re-reads the already-decremented balance, and its validation correctly rejects
the over-redemption. Re-verified against real Postgres concurrency — the same race now yields
exactly one store credit ($1.00) and one rejection.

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
