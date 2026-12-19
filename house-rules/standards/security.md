# Security

Security mistakes are the costly kind: they leak data, let the wrong person in, or can't be taken back. Work that touches security is red, following [Risk](../rules.md#risk). This standard sets what safe code does, whatever the stack.

## Input and output

- **Trust nothing from outside.** Anything a user, a browser or another system sends is checked where it enters: its type, its size, and what it may contain. Every attack starts as input.
- **The framework builds queries and pages.** Its parameterised queries and escaping stay on, and SQL, HTML and shell commands are never built by joining strings. String-built queries are how injection happens.
- **Errors tell the user little and the logs a lot.** A user sees a plain message; the detail goes to the logs, without secrets or personal data.

## Access

- **Every action checks permission on the server.** A hidden button isn't a permission, and the server is the only place a check can't be skipped.
- **Access is denied by default** and allowed for each role explicitly. Every new action has a test for who is refused. *Known as: the [principle of least privilege](https://en.wikipedia.org/wiki/Principle_of_least_privilege).*
- **Anything guessable has limited attempts:** logins, password resets and one-time codes.
- **When something unexpected happens, the answer is no.** A check that errors, or a service that doesn't answer, refuses access rather than granting it. *Known as: [failing safe](https://en.wikipedia.org/wiki/Fail-safe).*

## Secrets and personal data

- **Secrets come from the secret store,** never from the code. They never appear in logs, URLs, error messages or commits.
- **A missing secret fails loudly when it is needed,** never silently.
- **Personal data is collected only when needed, kept only as long as needed, and never logged.** Data that isn't held can't leak.
- **For web apps, the browser's protections are on:** HTTPS only, secure cookies that scripts can't read, and a content security policy.

## Checks

- **A security check is never silenced.** When a scanner flags code, the code is restructured until the scanner can see it is safe. An ignore list hides the next real problem behind the last false alarm.
- **The full checks include a security scanner and a dependency audit,** wherever the stack has them.
- **Dependencies are updated deliberately,** one at a time, with their release notes read. Most of the code an app ships, nobody on the team wrote.

*Known as: the [OWASP Top 10](https://owasp.org/www-project-top-ten/), the most common risks to web applications, and [defence in depth](https://en.wikipedia.org/wiki/Defense_in_depth_(computing)): several layers, so one failure isn't a breach.*
