# Plan status: trust first

Tracks the four-phase plan of 2026-12-28. Code on this branch was written
without Flutter available, so **no item marked [~] has been analyzed or
tested**. Tick it only after `flutter analyze` and `flutter test` pass.

`[~]` written, not run · `[ ]` not started

## Owner decisions (2026-12-28, recommendations accepted)

- Cloud backup is asked for, not on by default
- Occasion money is shown apart from loans (022 Q1 = B)
- Income, expense and budget use the entry-date rate; debts use today's (Q2 = B)
- Income/expense type may change on edit, with a confirmation (Q4 = A)
- Copy uses plain Egyptian Arabic

## Phase 1: trust (v1.3)

- [~] Honest privacy wording in the app, README and PRODUCT.md
- [~] Backup question at first launch, then email linking
- [ ] Occasion money apart from loans
- [~] Remove the static Insights card
- [~] Amount colors, newest first, balance after each entry
- [ ] Arabic wording pass (022 T023, T078)
- [ ] Type change confirmation (Q4)
- [ ] Opening Budgets or Savings lights the People tab

## Phase 2: people first (v1.4)

- [ ] Due date and reminder (schema v14, sync field, migration 028)
- [~] Statement of account through the share sheet, as text
- [ ] Statement as an image or PDF
- [ ] WhatsApp and call buttons (needs `url_launcher`)
- [ ] New Home, four tabs, upcoming repayments
- [ ] Sort people; amounts as "1,700 ج.م"; row menus instead of delete buttons
- [ ] Settings in five groups, "same as device" language
- [ ] Shorter onboarding; Liquid Glass default on Android

## Phase 3: store (v1.5)

- [~] Privacy policy draft and Play checklist (`docs/store/`)
- [~] Interview guide (`docs/research/`)
- [ ] Crash reports without financial data
- [ ] Delete the cloud copy when sync is off
- [ ] Owner: device tests, interviews, Play submission

## Phase 4: keep and earn (v2.0)

- [ ] Encrypted backup file and restore
- [ ] Recurring entries; forgive a debt; pick from contacts
- [ ] Entry-date exchange rate
- [ ] Gam'eya and bill splitting, if the interviews support them
- [ ] Subscription trial, after pricing is decided
