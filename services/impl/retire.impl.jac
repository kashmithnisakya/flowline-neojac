impl retire_in(holder: Root) -> list[int] {
    people = 0;
    for box in [holder --> [?:Members]] {
        for m in [box --> [?:Member]] {
            remove(m);
            people += 1;
        }
        remove(box);
    }
    for m in [holder --> [?:Member]] {
        remove(m);
        people += 1;
    }
    duties = 0;
    for d in [holder --> [?:Roles] --> [?:Role] --> [?:Responsibility]] {
        remove(d);
        duties += 1;
    }
    return [people, duties];
}

impl retire_people {
    people = 0;
    duties = 0;
    workspaces = 0;
    for holder in allroots() {
        try {
            got = retire_in(holder);
            if got[0] + got[1] > 0 {
                commit();
                workspaces += 1;
                people += got[0];
                duties += got[1];
            }
        } except Exception as e {
            log.warning("retire: a workspace kept its old rows: " + str(e));
        }
    }
    if workspaces > 0 {
        log.info(
            "retire: removed "
                + str(people)
                + " people and "
                + str(duties)
                + " review responsibilities from "
                + str(workspaces)
                + " workspaces",
        );
    }
}
