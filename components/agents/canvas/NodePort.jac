"""A round port on a canvas node's side: an output port, then an input port, makes a connection."""

def:pub NodePort(side: str, label: str, linking: bool, onClick: Callable[[], any]) -> JsxElement;
