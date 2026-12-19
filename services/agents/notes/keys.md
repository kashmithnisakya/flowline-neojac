# keys

The workspace's own model accounts. Agents run on a key the workspace saves
here, never on Flowline's. A key is sealed with FLOWLINE_SECRETS_KEY before it
is stored, is never reported (only its last four characters are), and goes to
a coding run's sandbox as the one variable its agent reads. Anthropic is the one
provider (#195). Also the daily token budget those runs share.

## unseal

The key back, or "" when it cannot be opened (no secrets key, or one that
changed since the key was saved).

## provider_credentials

The workspace's own key for a run's model: {"ok", "api_key"}, or {"ok": False,
"error"}. The key goes into the run's sandbox and nowhere else.

## tokens_left

Is there budget left today? True when no budget was ever set.

## ListAiKeys.reports

The workspace's model accounts, models and token budget. Never a key.

## SaveProviderKey.provider

Save or replace a provider's key. The key is sealed before it is stored.

## RemoveProviderKey.provider

Forget a provider's key. Agents on that provider are switched off, and a
default model on it is cleared.

## TestProvider.provider

Ask the provider for its model list with the saved key. Reports only
whether it answered, never the key or the provider's own error text.

## SaveAiLimits.default_model

The default model for new agents and the daily token budget.
