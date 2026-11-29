# BudgetCo — working rules

Budget Ko. Pera Ko. Diskarte Ko. The blueprint is the Claude Doc "Budget Co. — Architecture & MVP Blueprint".
Owner: Sherwin (not a developer; tests on an iPhone through the web link, has no Mac).

## Money
- Money is whole centavos (`int`), never `double`. Use `Money` from `packages/ledger_core`.
- Every money movement is one balanced `Entry` whose postings add up to ₱0.00.
- Screens never do money maths; they call `ledger_core`. Every rule there gets a unit test.
- Amounts stay within ±₱999,999,999,999.99 so they are exact on the web.

## Look: "Pitaka"
- Design canvas: Claude Design artifact "Budget Co. — App Design" (https://claude.ai/artifact/7xk9QKacNREMQSbD5nNhx6). Build screens from it.
- Colours have one job each (`lib/core/theme.dart`, `BC`): navy = the wallet and trust, green = money in / available / on track / Add, gold = ipon and money set aside, red only for real warnings, always with words.
- Wallet objects (`lib/core/pitaka.dart`): stitched pocket (holds only Safe to Spend), account cards, sobre (budget envelope), alkansya (ipon bar), gold coin (sweldo).
- Navigation is a pill tab bar at the TOP. Nothing is pinned to the bottom of the screen (Sherwin's rule).
- Name: BudgetCo (one word) in Outfit Bold, "Budget" navy + "Co" green (`Wordmark`). Logo: "Open Pitaka" (`LogoMark`): open wallet, green peso bill and gold coin rising, gold snap.
- Font: Inter (merged latin + latin-ext so ₱ renders), tabular figures on every amount. No sparkle icons: the coach is a compass.

## Words
- Every word the user sees is in `lib/l10n`: `app_en.arb` (template), `app_fil.arb` (Filipino), `app_en_PH.arb` (Taglish, its own file).
- Claude writes Filipino and Taglish; Sherwin reviews every line before testers see it. `test/l10n_test.dart` checks all three files have the same lines.
- "Try muna", "Money Coach", "Abono Buddy", "BudgetCo" and the tagline are never translated.

## Honesty and privacy
- Never show a made-up number, and never show a feature as working before it works (use "Coming later").
- Never ask for or store bank passwords, card numbers, CVVs or PINs.
- The app ships only the Supabase publishable (anon) key. Secret keys live only in Supabase Edge Function secrets or GitHub secrets, never in the repo.

## Build
- No local Flutter in Claude's workspace: GitHub Actions (`.github/workflows/ci.yml`) is the compiler and test runner. Push, then read the run.
- Flutter 3.29.3 (pinned in CI). Riverpod for state, go_router for the five tabs, gen-l10n for words.
- Pushes to `main` publish the web app to GitHub Pages: https://sherwintheyapoyco-design.github.io/budget-co/
- Database: Supabase project `budget-co` (ref `jysjpypqnzpoeusideud`, Postgres 17). Every change is a new file in `supabase/migrations`; CI's `database` job runs the RLS tests in `supabase/tests` on a local copy. Only after they pass, apply it to the real project with the Supabase connector and name the file after the version it reports.
- Sign-in is email + one-time code (works inside the iPhone Home Screen app; a link would open Safari). App code talks to `AccountService`; tests use `test/fake_account.dart`.
