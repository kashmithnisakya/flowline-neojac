"""Dictation for Ask through the browser's speech recognition, where the browser has it."""

glob _voice: dict[str, any] = {"rec": None};
def _ctor -> any;
def:pub hasVoice -> bool;
def:pub startVoice(onText: Callable[[str], any], onEnd: Callable[[], any]) -> bool;
def:pub stopVoice;
