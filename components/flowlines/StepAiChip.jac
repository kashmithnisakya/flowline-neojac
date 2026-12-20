"""The agents that run on a step as the dashed chip under its card, linking to the AI page."""

import from "@jac/runtime" { Link }

def:pub StepAiChip(names: list[str], compact: bool = False, centred: bool = False) -> JsxElement;
