"""The workspace read every page fires beside its own data, cached for a minute in this
browser."""

glob TTL_MS: float = 60000.0,
     CACHE: dict[str, any] = {"view": None, "at": 0.0, "promise": None, "counts": 0};
def emptyWorkspace(why: str = "server") -> dict[str, any];
def shapeOf(view: any) -> dict[str, any];
def:pub rememberWorkspace(view: any);
def:pub cachedProjects -> list[any];
def:pub cachedView -> any;
def:pub rememberGuide(guide: any);
def:pub workspaceKnown -> bool;
def:pub cachedAiOpen -> int;
def:pub chatNeedsKey -> bool;
def:pub forgetWorkspace;

def fresh -> bool;

async def fetchWorkspace -> dict[str, any];
async def:pub loadWorkspace -> dict[str, any];
async def fetchCounts;
def:pub recountProjects;
