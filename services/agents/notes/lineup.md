# lineup

What crew, keys and sandbox all read: the role agents, the coding agent most of them
run on, and the rows of ACP_AGENTS and AI_PROVIDERS. It reads only models, constants
and the environment, so the three modules above it take from it and not from each other.

## main_runner

The coding agent most role agents have, for the bar and the first visit's card; a tie goes
to the first in ACP_AGENTS. Nothing stores it: it is what the roles say.

## acp_agent

The row of ACP_AGENTS with this key, or {}.

## model_base

Where a run reaches its provider's model. `FLOWLINE_ANTHROPIC_BASE` (or `_OPENAI_`) moves
it, which the gates do to put a stub in its place.
