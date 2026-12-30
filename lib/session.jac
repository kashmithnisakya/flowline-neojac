"""Who is signed in and what their organization is called, read once per page load, and
this browser's caches of both."""

glob ORG_KEY: str = "flowline-org",
     ACCOUNT_KEY: str = "flowline-account";

glob:pub LIVE_KEY: str = "flowline_session",
         SIGNED_OUT_KEY: str = "flowline-signed-out";

glob:pub STEPS_KEY: str = "flowline-steps",
         OVERVIEW_SHAPE_KEY: str = "flowline-overview-shape",
         ROADMAP_SHAPE_KEY: str = "flowline-roadmap-shape",
         GITHUB_KEY: str = "flowline-github",
         AI_SHAPE_KEY: str = "flowline-ai-shape",
         BOARD_FILTERS_KEY: str = "flowline-board-filters";

glob SESSION_KEYS: list[str] = [
         ORG_KEY,
         ACCOUNT_KEY,
         STEPS_KEY,
         OVERVIEW_SHAPE_KEY,
         ROADMAP_SHAPE_KEY,
         GITHUB_KEY,
         AI_SHAPE_KEY,
         BOARD_FILTERS_KEY,
         PROJECT_KEY,
         CHAT_KEY,
     ],
     ME: dict[str, any] = {"promise": None, "data": None};
def readKey(key: str) -> str;

def:pub cachedOrgName -> str;

def:pub cachedAccount -> str;

def:pub rememberOrgName(name: str);

def:pub rememberAccount(who: str);
def:pub forgetMe;
def:pub forgetSession;
async def:pub signOut;

async def readMe -> dict[str, any];
async def:pub fetchMe -> dict[str, any];
async def:pub checkSession -> bool;
async def:pub fetchProfile -> dict[str, any];
async def:pub patchProfile(changes: dict[str, any]) -> bool;
async def:pub fetchOrgName -> str;
