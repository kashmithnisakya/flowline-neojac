"""The access tokens an outside AI client reaches a workspace with: shown once, kept only as a digest."""

import hashlib;
import secrets;

glob TOKEN_PREFIX: str = "flw_",
     TOKEN_NAME_MAX: int = 60,
     TOKENS_MAX: int = 20,
     TOKEN_SCOPES: list[str] = ["read", "write"],
     TOUCH_MINUTES: float = 5.0;

def token_digest(token: str) -> str;
def token_view(row: AccessToken) -> AccessTokenView;
def read_token(token: str) -> AccessToken | None;
def touch_token(row: AccessToken);

walker:prot ListAccessTokens {
    has reports: list[list[AccessTokenView]] = [];

    can read with Root entry;
}

walker:prot CreateAccessToken {
    has name: str = "",
        scope: str = "read";

    can make with Root entry;
}

walker:prot RevokeAccessToken {
    has token_id: str = "";

    can drop with Root entry;
}
