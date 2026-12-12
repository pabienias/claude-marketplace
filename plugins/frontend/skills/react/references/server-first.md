# Server and client components (R)

R2-R11 apply in server-first mode only (R1). R12 applies whenever HTML is rendered on the server.

- R2 Default to server components. Add the client directive only when the component itself uses state, effects, refs, event handlers, browser APIs or a client-only library.
- R3 Client components are leaves. Extract the interactive part into the smallest component (the button, the toggle, the tracked link) and put the directive there. Parents and siblings stay server components.
- R4 Mark a whole component as client only when it is small and almost all of it is interactive.
- R5 Do the data work on the server: extract, map, translate, format. Client leaves get ready-to-render values.
- R6 A client leaf that needs a function or class instance (formatter, logger) creates it itself or imports it from a module. A host callback needed deep in client leaves comes from a client context provider, not from server props.
- R7 Put server-rendered content inside a client component through `children` or slot props. Never import a server component into a client module.
- R8 Keep the client import graph light. Client modules do not import server-only code, query or schema libraries, parsers or large constants. Pre-compute on the server.
- R9 A folder entry imported by server code must not re-export client modules. Import the client component from its own file instead. Keep server-safe pure helpers out of hook and client modules.
- R10 Apply HOCs (error boundary, tracking) to a client component inside its own client module. In a server module it is an opaque reference.
- R11 Do not fetch in `useEffect` what the server or parent can fetch. Client fetching is for user-triggered or user-specific data.
- R12 The first client render must equal the server HTML. Do not read `window`, the current time or random values during render; pass `now` from the server. Viewport-dependent layout comes from CSS or a server-side device hint, not client-only detection.
