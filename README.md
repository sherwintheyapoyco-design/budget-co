# Budget Co.

**Budget Ko. Pera Ko. Diskarte Ko.**

A personal budgeting app for Filipinos: Safe to Spend until payday, flexible budgets, ipon goals and a Money Coach that talks Barkada, Friendly or Serious, in English, Filipino or Taglish. Later: Abono Buddy for splitting bills with your barkada.

Budget Co. is not a bank, wallet, lender or payment app. It never moves money and never asks for bank passwords, card numbers or PINs.

## Try it

Open **https://sherwintheyapoyco-design.github.io/budget-co/** on your iPhone in Safari, tap Share, then **Add to Home Screen**.

## What is built

| Phase | Status |
|---|---|
| 1. Foundation: app shell, five tabs, design, English/Filipino/Taglish, money package, automatic tests and web publishing | First part live; sign-in and the encrypted database next |
| 2. Money basics: accounts, transactions, the ledger | Next |
| 3. Budgets and Safe to Spend | |
| 4. Coach and goals | |

## Code

- `lib/` the Flutter app (Riverpod, go_router, gen-l10n)
- `lib/l10n/` every word in the app: `app_en.arb`, `app_fil.arb`, `app_en_PH.arb` (Taglish)
- `packages/ledger_core/` the money rules in plain Dart: centavos and balanced entries, with tests
- `.github/workflows/ci.yml` tests, builds and publishes on every push

Fonts: Plus Jakarta Sans (SIL Open Font License, `assets/fonts/OFL.txt`).
