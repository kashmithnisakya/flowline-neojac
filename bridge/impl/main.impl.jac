impl command(asked: list[str]) -> int {
    if len(asked) in [3, 4] and asked[0] == "run" {
        return carry_out(asked[1], asked[2], asked[3] if len(asked) == 4 else "");
    }
    if len(asked) >= 2 and asked[0] == "egress" {
        return keep_door(asked[1], asked[2:]);
    }
    print(
        "usage: bridge run <job file> <work folder> [<agent's user>]", file=sys.stderr
    );
    print(
        "       bridge egress <Flowline's host:port> <host:port>...", file=sys.stderr
    );
    return 2;
}
