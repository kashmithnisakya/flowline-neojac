"""The password field: its reveal button, and under it the error or, on sign-up, the length rule."""

def:pub PasswordField(
    value: str, error: str, signup: bool, minLength: int, onValue: Callable[[str], any]
) -> JsxElement;
