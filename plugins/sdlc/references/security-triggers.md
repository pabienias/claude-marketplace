# Security triggers

A change matches when it touches any of these. Read by `sdlc:plan` to set the `Security review` line of the plan, and by `sdlc:review` to check the diff when that line is `no`.

- authentication, authorization or session handling
- input that arrives from outside the system
- queries and data access
- secrets, configuration and permissions
- rendering of content that users or editors supply
- calls to other systems, file or network access
- a new or upgraded dependency

Name the matching trigger when you record or ask about it. A change that only reads or renames code near one of these does not match.
