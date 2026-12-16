impl take_job(job_file: str, work: str) -> int {
    with open(job_file, encoding="utf-8") as f {
        job: dict[str, any] = json.load(f);
    }
    print(f"bridge: attempt {job['attempt']} in {work}, nothing to do yet", flush=True);
    return 0;
}

impl command(asked: list[str]) -> int {
    if len(asked) == 3 and asked[0] == "run" {
        return take_job(asked[1], asked[2]);
    }
    if len(asked) >= 2 and asked[0] == "egress" {
        return keep_door(asked[1], asked[2:]);
    }
    print("usage: bridge run <job file> <work folder>", file=sys.stderr);
    print("       bridge egress <Flowline's host:port> <host:port>...", file=sys.stderr);
    return 2;
}
