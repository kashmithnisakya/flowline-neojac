impl ListRunEvents.read with AgentRun entry {
    (_, size, _, _) = page_bounds(1, self.page_size, EVENTS_PAGE, EVENTS_PAGE_MAX);
    found = events_of(here, self.after);
    rows = [run_event_view(e) for e in found[:size]];
    report encode(
        RunEventPage(
            rows=rows, last_seq=rows[-1].seq if rows else self.after, has_more=len(found) > size
        ),
    );
    disengage;
}
