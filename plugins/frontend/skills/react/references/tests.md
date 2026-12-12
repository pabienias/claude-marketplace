# Tests (T)

- T1 Test builders, mappers, validators and rules directly as pure functions, table-driven. Most logic tests live here.
- T2 Component tests check render branches and interactions through what the user sees (roles, text), not internals. A root's test covers wiring only; do not re-test builder rules there.
- T3 One realistic case per branch. No tests for states the types exclude, no constants copied into assertions, no tests of trivial pass-throughs.
- T4 Mock I/O and external modules only. Do not mock shared pure functions whose output must match across features.
