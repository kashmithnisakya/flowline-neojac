# auth

## jacLogin

The runtime's error for a refused sign-in carries only its reason, and the account
service gives how long a limit lasts in the 429's `Retry-After` header. So for the
length of the call `jacLogin` wraps `window.fetch`, which the runtime looks up on each
call, notes that header, and puts `fetch` back after. A limit answers
`limited:<seconds>`, or `limited:` without the header (#291 item 2).
