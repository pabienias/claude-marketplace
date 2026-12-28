# Severity

Set the severity by what happens if the change is merged as it is.

| Severity | Meaning | Examples |
|---|---|---|
| CRITICAL | Must not merge. | A break in a public contract, interface or shared component. A security hole. Data loss or corruption. The product or a main flow stops working. A severe performance drop. |
| HIGH | Fix before merge. | A bug in the new behaviour. A requirement not met or contradicted. A rule the repository marks as blocking. |
| MEDIUM | Fix or answer. | A broken repository rule. A maintainability problem that will spread. An out-of-scope change. Behaviour nobody asked for. |
| LOW | Optional. | Naming, small readability points. |

- Code quality is never CRITICAL. It is HIGH only when a repository rule says so.
- An out-of-scope change is MEDIUM. It is HIGH when it changes behaviour the ticket does not name.
- When two levels fit, take the lower one unless you can state the consequence of the higher one.
- LOW: list at most five, one line each, with no comment. Count the rest.
