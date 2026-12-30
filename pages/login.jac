"""The sign-in and sign-up page: the form on the left, a dark band with the flow line on
the right."""

glob MIN_PASSWORD: int = 8,
     SIGN_IN_WORDS: dict[str, str] = {
         "wrong": "That email and password do not match.",
         "limited": "Too many sign-in attempts for this account. Wait a few minutes, "
             "then try again.",
         "limited_for": "Too many sign-in attempts for this account. Try again in ",
         "unreachable": "Flowline cannot be reached right now. Check your connection, "
             "then try again.",
         "closed": "This server does not take email sign-in.",
     };

def signInError(why: str) -> str;
def:pub page -> JsxPage;
