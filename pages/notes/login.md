# login

flowline - sign in and sign up: the form on the left, a dark band with the flow
line on the right. Signup asks for credentials only; the setup wizard names the
workspace. jacSignup does NOT create a session: sign up, check success, then log
in. The submit button stays enabled and validation shows under its field.

The sign-in buttons, the form and the privacy note under its button sit in one
card (R8 of the polish audit), so the form does not float alone in half the
window and the note is read where the person decides.

Implementations for the sign-in and sign-up page.

## LoginPage

A stored token is checked before the page redirects on it, and the
form waits for the answer, so a dead token never bounces through
the board and a live one never flashes the form.

The landing page links here as /login?mode=signup.

A 401 wipes the token and hard-reloads; `LIVE_KEY` is what tells
us the visitor was signed in a moment ago rather than arriving cold.
`signOut` leaves `SIGNED_OUT_KEY` instead, so a person who signed out
reads "You signed out", not that their session expired (#291 item 1).

## LoginPage.switchMode

Keep the address in step so a reload or a shared link opens this mode.

## LoginPage.submit

The profile starts empty on purpose: the setup wizard asks for
the workspace name. jacSignup still needs the argument.

A fresh session: the header's cached workspace name may belong
to whoever signed in here last.

Marker for the session-expired notice: a 401 clears the JWT
and reloads, and this is how /login knows it was a timeout.

A new account goes straight to the wizard, not via the board.

`jacLogin` answers why a sign-in failed, and `signInError` says it from
`SIGN_IN_WORDS`: a wrong password, too many attempts (the account service's 429,
item 2) with the minutes its `Retry-After` gives, rounded up, a server that cannot be
reached, or a server that takes no email sign-in.
