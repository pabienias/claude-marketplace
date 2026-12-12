---
name: react
description: Rules and patterns for React code - structure, components, data and business logic, hooks and the split between server and client components. Project rules come first. Conflicts with established code patterns are raised, not overridden.
when_to_use: Use when writing, changing, fixing, refactoring, planning or reviewing React components, hooks, JSX or TSX files and the modules around them (data mapping, business rules, side-effect functions), when deciding where React code should go, or when splitting server and client components. Not for style-only edits, text or copy changes, renames, build or config changes, or non-React code.
allowed-tools: Read, Glob, Grep
---

# React

Rules for writing, planning and reviewing React code. Every rule has an ID. "Pure function" means: same input gives same output, no I/O, no globals, no React.

## Precedence

- Project rules win over this skill, only for the topics they cover. Use this skill for the rest.
- Project rules are: agent context files and convention docs (AGENTS.md, CLAUDE.md, contributing guides), lint and type config, skills in the project's `.claude/skills/`, and skills from plugins that are enabled in the project's settings or whose description names this project, its team or its libraries.
- Find project skills in the skill list you already have. Load only those that cover this project's React or UI conventions. A plugin installed for all projects does not outrank this skill.
- If project docs and the code consistently disagree, say so and ask which to follow.

## Conflicts with existing code

- Order: project rules, then a pattern used consistently in comparable files, then this skill.
- Bug rules always apply: C6, H7, H9, H10, H14, R12. Never copy a bug to stay consistent.
- One or two files doing something is not a pattern. Do not copy code that breaks these rules just because it exists.
- In files you edit, match the local style. Do not refactor untouched code to fit this skill.
- Ask the user only when following this skill instead of the pattern would change the file or folder layout, move a component between server and client, or add a new layer (builders, action functions, hooks). Ask once, before writing code: all conflicts in one question, each with your recommendation.
- If you cannot ask (subagent, automated run): follow the existing pattern.
- End your final message with a `Deviations` list, one line per item: `[rule ID] file — what the code does instead`. List each place where you followed a code pattern instead of a rule, and each bug-rule break you saw in untouched code. Omit the list when it is empty.
- In a review, code that follows an established project pattern is not a finding.

## Workflow

1. Find the project rules. Read 2-3 existing components similar to the change.
2. Check the React version and framework before using APIs that only some versions have.
3. Pick the rendering mode (R1). Read the references that apply.
4. Plan where each piece goes (table at the end). Resolve conflicts.
5. Implement. Scale to the change: if it fits in existing files, keep it there. Add a file, folder, hook or builder only when a rule clearly needs it (S7). Bug rules apply to every change.
6. Check your diff against P5, S7, C1, C6, D3, H1, H6, H9, H14, and R3 in server-first mode.

When you delegate React work to a subagent, tell it to use the `frontend:react` skill.

## References

Read the whole file when its condition is true.

| File | Read when |
|---|---|
| `${CLAUDE_PLUGIN_ROOT}/skills/react/references/server-first.md` | The project has server components or renders HTML on the server (R2-R12). |
| `${CLAUDE_PLUGIN_ROOT}/skills/react/references/runtime.md` | Adding or changing context, memoization, lazy loading, error boundaries or error handling (X, F, E). |
| `${CLAUDE_PLUGIN_ROOT}/skills/react/references/tests.md` | Writing or changing tests (T). |

## Review output

One line per finding: `[ID] file:line — problem → fix`. No praise, no summary, no quoted rule text.

## Principles (P)

- P1 KISS. Choose the simplest shape that solves today's need. Three clear named functions beat one generic engine.
- P2 Single responsibility. One unit, one reason to change: a component renders, a hook holds React state, a pure function transforms data, an action function performs a side effect.
- P3 Open/closed. Add a variant by adding an entry (map entry, prop value, child, slot), not by editing branches in many files. Only for variants that exist or are planned.
- P4 DRY for knowledge, not shape. Share code when two places must stay identical by a rule (ID format, URL format, allowlist). Do not merge code that only looks alike today. Extract on the third copy, or earlier when drift would cause a bug.
- P5 YAGNI. No identity functions, pass-through wrappers, speculative props, unused exports or unused data fields.
- P6 Inject what is impure. Pure functions receive impure dependencies as parameters, e.g. the current time, a logger, a fetcher.
- P7 Explicit over hidden. No silent fallbacks inside lookups. Name defaults (`DEFAULT_X`). Make "nothing to render" an explicit `null`.
- P8 Reuse before adding. Search for an existing mechanism before writing a second one for the same concept.

## Structure (S)

- S1 Group by feature first. One folder per feature holds everything it owns: component, styles, types, tests, stories, `components/`, `utils/`, hooks.
- S2 A sub-component used by one parent lives in that parent's `components/`. Promote it to a shared place only when reuse is intentional (P4). Never import from inside another feature's folder: promote or duplicate.
- S3 Pure logic owned by a feature lives in its `utils/` (no JSX). Logic shared across features lives in one shared place.
- S4 One main export per file, as a named export. File name equals export name (`PriceBadge.tsx`, `formatPrice.ts`). Helpers used only by that export stay in the same file, unexported.
- S5 Each folder has one public entry (index). Import through it, never from deep paths. Export as little as possible.
- S6 When a feature folder gets crowded, group sub-folders by runtime role: view (`components/`), data preparation (`builder/` or `utils/`), side effects (`actions/`), data access (`api/`). Do not force generic pattern names (MVC).
- S7 Do not create a module for trivial code. An identity or one-line function, a constant or a type used in one file stays local. A new folder plus entry plus test must pay for itself.
- S8 Size is a signal: a component past ~100-150 lines or a file past ~300 lines usually mixes responsibilities. Split by responsibility, not by line count.
- S9 Props and view types live next to their component. Data types come from API contracts or codegen; never hand-write a duplicate.
- S10 Break import cycles by importing types from the types file, not from the folder entry.
- S11 Dependencies point one way: components → utils and actions → shared code. Utils and shared code never import from components or features. A helper used by two layers lives outside both.

## Components (C)

- C1 A component does three things: renders markup, wires events, holds the UI state it owns (open, hover, input value). Everything else goes to a pure function, an action function or a hook.
- C2 Root (container) flow: receive input, call one preparation function, `return null` when it returns nothing, render sub-components with ready props.
- C3 Sub-components are view-only: typed props in, markup out. They do not fetch, do not read raw API data and do not re-decide what the parent decided.
- C4 Pass one ready signal per element (`isActionsVisible`), computed before `return`. Pass one resolved value, not candidates for the child to choose from. Do not pass a value plus a flag that says the same thing.
- C5 Keep `return` readable. A simple conditional element: a `const` above `return`. A mapped list, nested structure or element with its own logic: a sub-component. No large `renderX()` helpers.
- C6 Never define a component inside another component's body, including inside `useMemo`. It remounts on every render and loses state.
- C7 Props are few, typed and specific. Pass the data a component needs, not a whole response. Do not pass what can be derived from other props. A prop is optional only when the component fully works without it.
- C8 Variants: one union prop (`variant: 'split' | 'stacked'`) instead of several booleans. Very different layouts are separate components chosen by the parent.
- C9 Prefer composition: `children` and slot props over configuration flags. Slots keep a component closed for modification. Exception: a container that clones or type-checks its direct children needs them unwrapped.
- C10 Make invariants structural. If B only makes sense with A, put B inside the component that exists only when A exists, instead of a second condition.
- C11 Guard missing data in tiers: required data missing, render nothing; a section's data missing, skip that section; optional text missing, skip that element. Never render empty wrappers, headings or strings.

## Data and business logic (D)

- D1 Data goes through pure steps outside the component: extract (pick the slice) → validate (is it renderable?) → map (raw shape to view shape) → process (placeholders, links, formatting) → render.
- D2 A component with several parts gets one view-model builder: `buildXView(input): XView | null`. It returns the props of every sub-component; the component only spreads them. Builders never throw on bad data: they return `null` and the component decides whether to log.
- D3 Business rules (eligibility, visibility, selection, sorting, thresholds, fallbacks) live in the builder or a named util, never in JSX or a child. Each rule is one named predicate, used everywhere the rule applies. Changing a rule must not touch a component.
- D4 Side effects (navigation, mutations, tracking, storage) are plain action functions. Components call them from event handlers and never build URLs or payloads inline.
- D5 Keep logic inline only when it is one expression, used once and about the component's own UI state. Extract it when it branches, deserves its own test or is reused.
- D6 Fetch and pass only the fields that are used. Delete unused fields from queries and types.
- D7 Validate where external data enters. Internal helpers trust their typed inputs and do not re-check them.
- D8 Logic speaks domain terms and types. Convert to an external format (API payload, analytics label) only at the output edge.

## Rendering mode (R)

- R1 Pick the rendering mode first. Follow the project setup and what most existing components do. One app can mix modes per area (public pages vs. logged-in dashboard).
  - Client-first: no server components (single-page app), or an interactive app where first-load speed and SEO matter little (dashboard, admin panel, internal tool). Client components are the default; skip R2-R11. If the framework needs a client directive, put it at the entry of each client area (page, route), not on every file. Fetch through the project's data layer (query cache, router loaders), not raw effects. All other rules still apply.
  - Server-first: server components are available and first-load speed or SEO matters (public, content-heavy pages). Apply R2-R12.

## Hooks (H)

- H1 Create a custom hook only when the logic uses React (state, effects, refs, context, other hooks) and is reused or clearly simplifies the component. No React API inside: write a plain function without the `use` prefix.
- H2 A hook is a thin adapter: it owns React state and calls pure functions for decisions. Put decision logic in a plain function that receives setters, so it is testable without React.
- H3 Hooks return data and handlers, never JSX.
- H4 One concern per hook. Name it after the behaviour (`useFavoriteToggle`). Take a params object, return a typed object.
- H5 Keep a hook next to its only consumer. Move it to shared `hooks/` only when it is reused across features.
- H6 Keep state minimal. Derive values during render instead of storing them. Use `useReducer` when several fields change on the same events.
- H7 Use the functional updater when the next state depends on the previous one.
- H8 Do not mirror props in state. When a prop only seeds state, name it `initialX` and decide what a later prop change does (reset with `key`, or sync).
- H9 Effects only synchronise with external systems (subscriptions, timers, imperative APIs). Not for derived data, user events or chained state updates. Always clean up; async work checks a `cancelled` flag scoped to that effect run.
- H10 Effect dependencies are honest and stable: list every one, prefer module-level functions over `useCallback`, never hide a dependency in a ref.
- H11 Read browser state (viewport, media queries, storage) with `useSyncExternalStore` and a server snapshot.
- H12 Async handlers guard against overlap: track `isPending`, disable or ignore repeats, update optimistically, roll back to the state before the action and log on failure.
- H13 Use refs for DOM and imperative APIs. Never find elements by text or ARIA labels.
- H14 Call hooks at the top level only, before any early `return`. A hook needed on one branch only: make that branch its own component that calls the hook unconditionally. No `enabled` flag parameters.

## Where code goes

| Code | Place |
|---|---|
| Markup, event wiring, own UI state | Component |
| Raw data to props, visibility, fallbacks, business rules | Pure builder or mapper in `utils/` |
| Navigation, mutation, tracking, storage | Action function, called from an event handler |
| React state or effects that are reused or bulky | Custom hook over pure functions |
| Value needed by many distant client components | Context plus `useX` hook |
| Interactivity, server-first mode | Smallest client leaf |
| Constant or helper used in one file | That file |
| Logic that must match across features | One shared pure function |
