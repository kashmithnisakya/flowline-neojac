"""The bridge: Flowline's client inside a sandbox, beside one coding agent, for one run.

    main.py <job file> <work folder>

It only reads its job so far. The clone, the agent and the reports are #137's.
"""

import json
import sys


def main(job_file: str, work: str) -> int:
    with open(job_file, encoding="utf-8") as f:
        job = json.load(f)
    print(f"bridge: attempt {job['attempt']} in {work}, nothing to do yet", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
