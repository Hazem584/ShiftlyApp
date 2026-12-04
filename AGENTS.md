# Code Architecture Rules

## Hard Rule: Maximum 100 Lines Per Source File

- Every source code file (`.dart`, `.ts`, `.tsx`, `.js`, `.jsx`, etc.) created or substantially modified MUST stay **<= 100 lines**.
- **How to comply**: Split large screens, widgets, dialogs, bottom sheets, cubit mixins, services, helpers, models, and constants into small, single-responsibility files within the same feature or module folder.
- **Exceptions**: Auto-generated files (`*.g.dart`, `*.freezed.dart`), lockfiles, and `prisma/schema.prisma`.
- **Verification**: Before finishing any task, verify line counts of all created and modified files and split any file exceeding 100 lines.
