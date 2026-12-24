"""The events of a coding run or a chat: what its agent did, numbered, and read a page at a time."""

import from stdjac { encode }

glob EVENTS_PAGE: int = 100,
     EVENTS_PAGE_MAX: int = 500,
     EVENT_SEQ_MAX: int = 1000000000,
     NOTICES_PAST: int = 10,
     EVENT_TEXT: dict[str, int] = {
         "kind": 32,
         "ref": 200,
         "tool": 64,
         "status": 32,
         "title": 300,
         "path": 500,
     };

def sent_text(said: dict[str, any], key: str, most: int, held: str = "") -> str;
def good_events(sent: any) -> bool;
def store_events(run: AgentRun | ChatSession, sent: list[dict[str, any]], most: int);

walker:prot ListRunEvents(find_run) {
    has after: int = 0,
        page_size: int = EVENTS_PAGE;

    can read with AgentRun entry;
}
