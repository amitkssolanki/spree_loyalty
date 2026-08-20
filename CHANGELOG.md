# Changelog

All notable changes to this project are documented here.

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
