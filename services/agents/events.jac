"""The events of a coding run: what its agent did, numbered, and read a page at a time."""

import from stdjac { encode }

glob EVENTS_PAGE: int = 100,
     EVENTS_PAGE_MAX: int = 500;

walker:prot ListRunEvents(find_run) {
    has after: int = 0,
        page_size: int = EVENTS_PAGE;

    can read with AgentRun entry;
}
