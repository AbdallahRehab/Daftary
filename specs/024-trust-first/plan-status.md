# Plan status: trust first

Tracks the four-phase plan of 2026-12-28. Code on this branch was written
without Flutter available. **`[~]` means written but not yet run.** Tick an item
only after `flutter analyze` and `flutter test` pass (last clean run: 2026-12-28,
6,175 tests on Flutter
3.50.3, with one test that did not know the v15 table, since fixed).

`[x]` passed · `[~]` written, not run · `[ ]` not started

## Owner decisions (2026-12-28, recommendations accepted)

- Cloud backup is asked for, not on by default
- Occasion money is shown apart from loans (022 Q1 = B)
- Income, expense and budget use the entry-date rate; debts use today's (Q2 = B)
- Income/expense type may change on edit, with a confirmation (Q4 = A)
- Copy uses plain Egyptian Arabic

## Phase 1: trust (v1.3)

- [x] Honest privacy wording in the app, README and PRODUCT.md
- [x] Backup question at first launch, then email linking
- [x] Occasion money apart from loans
- [x] Remove the static Insights card
- [x] Amount colors, newest first, balance after each entry
- [x] Arabic wording pass (022 T023, T078)
- [x] Type change confirmation (Q4)
- [x] Budgets and Savings no longer light the People tab

## Phase 2: people first (v1.4)

- [x] Due date and reminder (schema v14, sync field). Migration 028 passed its
      own checks on a local PostgreSQL 16; not deployed
- [ ] Owner: deploy migrations 028 and 029 before releasing the app that uses
      them
- [x] Statement of account through the share sheet, as text
- [x] Statement as a picture (no PDF: it would need another package)
- [x] WhatsApp and call buttons
- [x] New Home (people first) and four tabs
- [x] Upcoming repayments on Home
- [x] Due date in the CSV export (its own `PAYBACK_DATES` section)
- [x] Sort people; amounts as "1,700 ج.م"; row menus instead of delete buttons
- [x] Settings in five groups, "same as device" language, About and privacy,
      switch to allow screenshots
- [ ] Owner: contact email and policy link for the About page
- [x] Liquid Glass off by default on Android
- [x] Shorter onboarding: three screens instead of five

## Phase 3: store (v1.5)

- [x] Privacy policy draft and Play checklist (`docs/store/`)
- [x] Interview guide (`docs/research/`)
- [x] Crash reports without financial data: kept on the phone, shown in full,
      sent only by the user from About
- [x] Delete the cloud copy when sync is off
- [ ] Owner: device tests, interviews, Play submission

## Phase 4: keep and earn (v2.0)

- [x] Encrypted backup file and restore (photos are not in it)
- [x] Recurring entries (kept on the device), forgive a debt
- [~] Pick from contacts, with no contacts permission. The Swift code
      builds; the Kotlin code needs a build, and both need a real device
- [x] Entry-date exchange rate (schema v15, migration 029; its own checks passed
      on a local PostgreSQL 16, not deployed)
- [~] Gam'eya (schema v16, kept on the device) and bill splitting. Built ahead
      of the interviews at the owner's request (2026-12-28)
- [ ] Subscription trial, after pricing is decided
