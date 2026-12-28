# Plan status: trust first

Tracks the four-phase plan of 2026-12-28. Code on this branch was written
without Flutter available. **`[~]` means written but not yet run.** Tick an item
only after `flutter analyze` and `flutter test` pass (last clean run: 2026-12-28,
6,110 tests on Flutter 3.50.3).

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

- [~] Due date and reminder (schema v14, sync field). Migration 028 passed its
      own checks on a local PostgreSQL 16; not deployed
- [ ] Owner: deploy migration 028 before releasing the app that uses it
- [x] Statement of account through the share sheet, as text
- [ ] Statement as an image or PDF
- [x] WhatsApp and call buttons
- [x] New Home (people first) and four tabs
- [~] Upcoming repayments on Home
- [ ] Due date in the CSV export
- [x] Sort people; amounts as "1,700 ج.م"; row menus instead of delete buttons
- [x] Settings in five groups, "same as device" language, About and privacy,
      switch to allow screenshots
- [ ] Owner: contact email and policy link for the About page
- [x] Liquid Glass off by default on Android
- [ ] Shorter onboarding

## Phase 3: store (v1.5)

- [x] Privacy policy draft and Play checklist (`docs/store/`)
- [x] Interview guide (`docs/research/`)
- [ ] Crash reports without financial data
- [x] Delete the cloud copy when sync is off
- [ ] Owner: device tests, interviews, Play submission

## Phase 4: keep and earn (v2.0)

- [ ] Encrypted backup file and restore
- [ ] Recurring entries; forgive a debt; pick from contacts
- [ ] Entry-date exchange rate
- [ ] Gam'eya and bill splitting, if the interviews support them
- [ ] Subscription trial, after pricing is decided
