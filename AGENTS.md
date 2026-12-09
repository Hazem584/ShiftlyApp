# Shiftly Flutter Agent Instructions

## Maximum One Class Per Source File

- Every new or modified hand-written Dart file may declare **at most one class**. Files with no class are allowed.
- Count public, private, abstract, and sealed classes, including private widget state classes. Put each additional class in its own file and keep related files in the same feature or layer.
- Check the class count in each new or modified Dart file before finishing. Auto-generated files are exempt.

## Maximum 100 Lines Per Source File

- Every new or modified hand-written Dart source file under `lib/` must contain at most 100 lines in total, including comments, imports, and blank lines.
- Split files that exceed the limit by responsibility within the same feature or layer.
- Verify the line count of each new or modified source file after formatting. Generated files and tests are exempt from this line limit.
