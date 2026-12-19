# Brandbook exceptions

Deliberate deviations from the Imperator brandbook, one fenced `yaml` block per entry. The brandbook check (`tools/check.py` in `imperator-apps-brandbook`) reads this file: a declared deviation is reported as EXCEPTION instead of a failure, and it is still shown on every run.

```yaml
id: HC-001
rule: panel.width-340
reason: The panel is 400pt wide, not 340pt. The four corner menus sit in two columns, and the longest plain title, "Disable Screen Saver", needs 176pt per column at regular size; 340pt leaves 150pt. Measured by --render-preview, which checks that every plain title fits (178pt per column at 400pt).
review_by: 2027-06-01
status: active
```
