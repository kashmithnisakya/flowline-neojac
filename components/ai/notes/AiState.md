# AiState

The bar over both views of the Agents page (#222): that the agents run and the key they
run on, or the one reason nothing runs, with the warning hairline. Its words are
`agentsWords` in `lib/agents`; `state` is `agentsState`, "" until the first load says.

There is no switch (part 2 of #222): agents are always on once a person starts them, and
removing the key is what stops them. The bar's one button opens Settings › AI, which
holds the key and the daily limit. Before the first start `StartCard` is here instead.

It never says that a task waits: one that lands while nothing can run gets no run, and
none is made up later.
