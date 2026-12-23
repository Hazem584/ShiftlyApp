# Shiftly Flutter Agent Instructions

## Maximum One Class Per Source File

- Every new or modified hand-written Dart file may declare **at most one class**. Files with no class are allowed.
- Count public, private, abstract, and sealed classes, including private widget state classes. Put each additional class in its own file and keep related files in the same feature or layer.
- Check the class count in each new or modified Dart file before finishing. Auto-generated files are exempt.

## Maximum 100 Lines Per Source File

- Every new or modified hand-written Dart source file under `lib/` must contain at most 100 lines in total, including comments, imports, and blank lines.
- Split files that exceed the limit by responsibility within the same feature or layer.
- Verify the line count of each new or modified source file after formatting. Generated files and tests are exempt from this line limit.

## Full Flutter Validation Suite

After completing all edits, run all three steps from the app root in order.

1. **Format** — Use Flutter's bundled `dart format` on all hand-written Dart files added or modified by the task. Recheck the class and line limits after formatting. Run `dart format --output=none --set-exit-if-changed lib test scripts tool` to check all project sources without rewriting unrelated files. Include any additional Dart source directories or root-level Dart files. Avoid scanning build outputs and caches such as `.artifacts/`.
2. **Analyze** — Run `flutter analyze` on the entire project without path filters.
3. **Test** — Run `flutter test` on the entire app without file, directory, name, or tag filters. Do not run targeted Flutter tests.

Run all three checks even if an earlier check fails. If you make more changes, rerun the full suite after the final edit. Report each result, including any failures or checks that could not run.

## Flutter engineering rules

1. **Architecture** — Keep domain logic independent of Flutter and storage. Implement repository contracts in data, inject them into Cubits, and keep widgets focused on presentation.
2. **Feature tests** — Add unit tests for business logic and Cubit transitions, plus widget tests for user-visible features. Cover success and failure paths.
3. **Regression tests** — For every bug fix, add a test that reproduces the original failure and verifies the corrected behavior.
4. **Responsive layout** — Check changed screens on phone, tablet and web widths, including scrolling, keyboard insets and long text.
5. **Localization** — Route UI strings through the existing localization system. Provide English and Arabic, use directional layout, and verify RTL.
6. **Themes** — Use the app theme and palette. Check contrast and interaction states in light and dark modes.
7. **Performance** — Load data on demand, share duplicate in-flight reads, limit rebuilds, and dispose of subscriptions, timers and controllers.
8. **Error handling** — Give data-driven screens loading, empty, success and error states with retry. Preserve unsaved input and prevent duplicate submissions.
9. **Backend validation** — When a task changes the backend, run the complete `npm run build` and `npm test` in the backend repository as well as the Flutter suite. Verify changed response contracts against Flutter parsers.
10. **Database safety** — Test local schema upgrades on existing data. Review and test related backend migrations in isolation before production deployment.
11. **Security** — Keep secrets, tokens, private records and personal details out of logs. Scope state and caches to user and workspace, and enforce authorization on the server.
12. **Cleanup** — Remove unused imports, obsolete code and temporary diagnostics introduced or made redundant by the task. Preserve unrelated work.
13. **Documentation** — Update the README and relevant API documentation when setup, contracts or important workflows change.
14. **Final report** — Summarize changes, validation results, skipped checks, unresolved issues and any rollout steps.
