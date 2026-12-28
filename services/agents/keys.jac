"""The workspace's own model accounts: sealed keys agents run on, and the daily token budget their runs share."""

import os;
import base64;
import hashlib;
import logging;
import requests;
import from cryptography.fernet { Fernet }

glob log: logging.Logger = logging.getLogger("flowline.keys"),
     KEY_MIN: int = 8,
     KEY_MAX: int = 400,
     TOKENS_MIN: int = 1000,
     TOKENS_MAX: int = 50000000,
     TEST_SECONDS: int = 8,
     SIGN_IN_FAILED: str = "The coding agent could not sign in. Check the model key.";

def refusal(error: str, message: str) -> dict[str, any];

def provider_info(key: str) -> dict[str, any];
def model_base(provider: str) -> str;

def secrets_ready -> bool;

def sealer -> any;

def seal(text: str) -> str;
def unseal(token: str) -> str;

def key_problem(provider: str, secret: str) -> dict[str, any];
def keep_key(box: AiProviders, provider: str, secret: str);

def rows_by_key(holder: Root) -> dict[str, AiProvider];

def read_keys(holder: Root) -> AiKeys;
def provider_credentials(holder: Root, model: str) -> dict[str, any];
def saved_secrets(holder: Root) -> list[str];

def has_key(holder: Root, model: str) -> bool;
def key_trouble(holder: Root, model: str) -> str;
def note_refused(holder: Root, model: str, error: str, began: str);

def tokens_today(holder: Root) -> int;
def tokens_left(holder: Root) -> bool;

def note_tokens(holder: Root, count: int);

walker:prot ListAiKeys {
    has reports: list[AiKeys] = [];

    can start with Root entry;
}

walker:prot SaveProviderKey {
    has provider: str = "",
        api_key: str = "";

    can start with Root entry;

    can save with AiProviders entry;
}

walker:prot StartAgents {
    has runner: str = "",
        api_key: str = "";

    can start with Root entry;

    can begin with AiProviders entry;
}

walker:prot RemoveProviderKey {
    has provider: str = "";

    can start with Root entry;

    can remove with AiProviders entry;
}

walker:prot TestProvider {
    has provider: str = "";

    can start with Root entry;
}

walker:prot SaveAiLimits {
    has default_model: str = "",
        daily_tokens: int = 500000;

    can start with Root entry;

    can save with AiProviders entry;
}
