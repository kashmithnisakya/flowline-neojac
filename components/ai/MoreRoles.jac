"""The line in the AI page's table that the roles owning no step sit behind, with its Show and Hide."""

import from "@jac/runtime" { Link }

def:pub MoreRoles(
    count: int, others: int, shown: bool, span: int, onShow: Callable[[bool], any]
) -> JsxElement;
