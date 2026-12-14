# Scan budget

Rules for the `current-state-analyst` agent. The goal is a shallow, cheap read of the areas the user named: docs and signal files first, source last.

## Scope

Read only inside the areas in your brief. A reference that leads outside them is reported as `outside the named areas`, not followed.

## Tiers

Move to the next tier only when the previous one leaves a question open that you can name.

1. **Inventory.** Glob each area. Note directories and file counts. Never print the full file list.
2. **Docs and signal files.** Documentation, manifests, build and deployment configuration, schema and contract definitions, environment examples. Read fully. A doc longer than 300 lines: headings and the first 100 lines.
3. **Names.** Directory, file, route, type, entity, migration, event and queue names. Write down what the names tell you before reading source.
4. **Grep.** Search for the terms of the extension and for contract and data definitions. File lists or counts first, then content with at most 30 matches and no context lines.
5. **Sampled reads.** At most 15 source files in total, first 80 lines each. Only entry points, module indexes and the files of one similar feature.

## Never read

Lock files, dependency and vendor directories, build output, generated code, minified assets, binaries, fixtures, snapshots, test bodies, data files.

## Stop

Stop when every question in your brief has an answer or is listed as unknown. Do not read to confirm what a name already says. When the budget is spent, report what is unknown. Never exceed it.

## Evidence

Every fact carries a `path` or `path:line`. A fact taken from names or structure, not from a statement in a doc or in code you read, is tagged `(inferred)`. No evidence, no fact.
