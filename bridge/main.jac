"""The sandbox's program: the bridge beside one coding agent, or the proxy its sandbox goes out through."""

import sys;

def command(asked: list[str]) -> int;

with entry {
    sys.exit(command(sys.argv[1:]));
}
