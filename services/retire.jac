"""Takes the people and review rows nothing reads out of every workspace, so a later release can drop their types."""

import logging;
import from stdjac { allroots, commit, remove }

glob log: logging.Logger = logging.getLogger("flowline.retire");

def retire_in(holder: Root) -> list[int];

@schedule(interval=86400.0)
def retire_people;
