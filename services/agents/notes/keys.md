# keys

The workspace's own model accounts. Agents run on a key the workspace saves
here, never on Flowline's. A key is sealed with FLOWLINE_SECRETS_KEY before it
is stored, is never reported (only its last four characters are), and goes to
a coding run's sandbox: Codex signs in with it, and Claude's stays with the bridge. One key a maker: Anthropic's
for Claude, OpenAI's for Codex (#222). Also the daily token budget those runs share.

A key is also what the agents run on or stop for (#222): `StartAgents` starts them, and
they stop once no role has a key left to run on. There is no other switch.

## SIGN_IN_FAILED

What the bridge says when a provider refuses the key (`bridge/acp`). The two programs
share no module, so the text is here again; the ACP gate runs a refused key through the
built bridge, which fails if they part.

## model_base

Where a run reaches its provider's model. `FLOWLINE_ANTHROPIC_BASE` (or `_OPENAI_`) moves
it, which the gates do to put a stub in its place.

## key_problem

Why this key cannot be kept, or {}.

## keep_key

Seal a key and keep it in place of the last one. What was known about the last one, that
it answered or was refused, goes with it.

## unseal

The key back, or "" when it cannot be opened (no secrets key, or one that
changed since the key was saved).

## provider_credentials

The workspace's own key for a run's model: {"ok", "api_key"}, or {"ok": False,
"error"}. The key goes into the run's sandbox and nowhere else.

## saved_secrets

Every key the workspace saved, opened: what a text a run wrote must not carry onto
GitHub (a verdict's comment). Codex holds its key while it works, so it could write it.

## has_key

Whether a model's maker has a key here that agents may use (`AiProvider.holds_key`).

## key_trouble

What is wrong with the key a model needs: "no OpenAI key is saved" or "OpenAI refused the
key", else "". Said by the log line of a move, a run that is skipped, and the chat.

## note_refused

A run or a chat ended because the provider refused the key. Kept only when the key is
the one it began with: one replaced meanwhile has not been refused. Until it is
replaced, or `TestProvider` gets an answer, nothing starts: each try would cost one of
the day's runs.

## tokens_left

Is there budget left today? True when no budget was ever set.

## ListAiKeys.reports

The workspace's model accounts, models and token budget. Never a key.

## SaveProviderKey.provider

Save or replace a provider's key. The key is sealed before it is stored.

## StartAgents.runner

Start the workspace's agents on this coding agent, or on the main one with none named:
with a first key for its maker, which it keeps, or on the key already saved. Pressing it
is a person's agreement (`AgentRuns.enabled`), so a key saved while AI was off starts
nothing until then. Refused whole on a server with no sandbox host, key included.

## StartAgents.start

An agent other than the main one takes every role, on its default model: that is what the
card says. The main one leaves each role as it is.

## RemoveProviderKey.provider

Forget a provider's key, and a default model on it. The roles that ran on it stop:
nothing more is queued for them, a queued run is skipped, and a running one is cancelled
at the coding lane's next look. With no role left that has a key, the agents have stopped
(`AgentRuns.enabled`), so a key given later waits for a person again.

## TestProvider.provider

Ask the provider for its model list with the saved key. Reports only
whether it answered, never the key or the provider's own error text. An answer clears a
refusal kept before, and a 401 keeps one. A 403 is reported and not kept: the key may
still run a model.

## SaveAiLimits.default_model

The default model for new agents and the daily token budget.
