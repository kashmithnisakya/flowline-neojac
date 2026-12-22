"""What the agent says and does, as the numbered events Flowline stores."""

import json;
import os;
import time;

glob MESSAGE_SECONDS: float = 5.0,
     MESSAGE_CHARS: int = 4000,
     SUMMARY_CHARS: int = 8000,
     EVENTS_MOST: int = 2000,
     HIDDEN: str = "[hidden]";

obj Relay {
    has seq: int,
        folder: str,
        secrets: list[str] = [],
        waiting: list[dict[str, any]] = [],
        sent: int = 0,
        made: int = 0,
        usage: dict[str, any] = {},
        summary: str = "",
        words: str = "",
        words_ref: str = "",
        words_since: float = 0.0,
        talking: bool = False;

    def hide(text: str) -> str;
    def add(event: dict[str, str]);
    def notice(title: str);
    def refused(ref: str, why: str);
    def hear(update: dict[str, any]);
    def hear_words(update: dict[str, any]);
    def hear_step(update: dict[str, any]);
    def hear_plan(update: dict[str, any]);
    def pass_words(all_of_it: bool);
    def end_words;
    def batch(most: int) -> list[dict[str, any]];
    def stored(seq: int);
}
