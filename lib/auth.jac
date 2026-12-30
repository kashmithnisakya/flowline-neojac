"""The browser's side of the account service: sign-up, sign-in, sign-out, and the ways
of signing in it offers."""

import from "@jac/runtime" {
    RemoteError,
    RemoteUnavailable,
    __getLocalStorage,
    sign_in_asks,
    sign_in_with,
    sign_out,
    signed_in_account,
}

glob USERNAME_MAX: int = 24,
     SUFFIX: str = "abcdefghjkmnpqrstuvwxyz23456789";

def usernameFor(email: str) -> str;
async def way(name: str) -> any;
def:pub jacIsLoggedIn -> bool;
async def:pub jacLogout;
async def:pub jacLogin(email: str, password: str) -> str;
async def:pub jacSignup(email: str, password: str) -> dict[str, any];
async def:pub signedInName -> str;
async def:pub ssoWays -> list[dict[str, str]];
async def:pub ssoStart(key: str);
