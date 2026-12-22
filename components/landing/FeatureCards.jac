"""The landing page's three promises, each a card: the fixed line, an agent per role, and GitHub moving the work."""

obj Promise {
    has title: str,
        body: str;
}

glob PROMISES: list[Promise] = [
    Promise(
        title="One flow line, ready on day one",
        body="Seven steps from Incoming to Done, owned by four roles. Flowline sets the line, so "
            "there is nothing to draw or configure.",
    ),
    Promise(
        title="An agent for every role",
        body="Each role's agent works the tasks on its steps through the Agent Client Protocol, in "
            "a sandbox, on Claude or Codex and your own key. On Building it changes the code and, "
            "once you say yes, opens a pull request.",
    ),
    Promise(
        title="GitHub moves the work",
        body="Issues land in Incoming. Labels, requested changes and merges move a task along the "
            "line by themselves.",
    ),
];

def:pub FeatureCards -> JsxElement;
