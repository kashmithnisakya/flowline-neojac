# AgentSettings

Settings › AI's rows, moved whole to the Agents page (#291 item 14). The page owns the
reads: a change calls `onChanged`. `openKey` is the maker whose key field opens
(`openAgentKey`), and is part of the row's key so asking again opens it again.
