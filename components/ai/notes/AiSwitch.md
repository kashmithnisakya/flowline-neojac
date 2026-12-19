# AiSwitch

The switch for the workspace's AI: turning it on asks first (ConsentDialog says
what will be sent), turning it off is immediate and keeps every setting. The
page owns the settings and reloads them through `onChanged`. The words beside
it are `AiState`'s, which `describedBy` names.

It is never disabled: a disabled control drops the keyboard's focus. While a change
is being saved it shows what was asked for and ignores another press.
