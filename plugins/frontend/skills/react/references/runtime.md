# Context, performance and errors

## Context (X)

- X1 Use context for values many distant components need: theme, locale, session, feature flags, host callbacks. Use props for one or two levels.
- X2 A provider is a client component. Place it as low as possible and pass the subtree as `children`, so server content stays on the server and children do not re-render with the provider.
- X3 Expose each context through a `useX` hook that throws outside its provider. Do not export the raw context.
- X4 Memoize the provider value. Split contexts by update frequency, or state vs. actions, so consumers re-render only for what they read.
- X5 Context is not a store for server data. Use a state library only when shared client state is truly complex.

## Performance (F)

- F1 The largest win is less client code. Server-first: server components, small client leaves, light client imports (R2-R9). Client-first: split code by route and lazy-load heavy parts (F4).
- F2 Do not add `memo`, `useMemo` or `useCallback` by default. Use them for expensive computations or when a stable reference is required (effect dependency, memoized child, context value). Skip them if the project uses an auto-memoizing compiler.
- F3 Keep state close to where it is used, so updates re-render the smallest subtree.
- F4 Lazy-load code not needed for the first paint (dialogs, editors, rarely used routes). Put heavy third-party embeds (players, maps, chats) behind a light facade that loads them on interaction.
- F5 Prevent layout shift: reserve space for media; use server defaults that match the most common viewport.

## Errors (E)

- E1 A failing non-critical component must not break the page. Wrap each independent region in an error boundary that renders nothing and reports the error.
- E2 React error boundaries catch only client render errors. A server-side try/catch wrapper catches only synchronous render: not async components, handlers or effects.
- E3 Report errors in one place (the boundary helper), not at every call site.
- E4 Boundaries are for unexpected errors. Validate input and return `null` early instead. Expected absence (the component does not apply here) returns `null` silently; missing data that should exist returns `null` and logs.
