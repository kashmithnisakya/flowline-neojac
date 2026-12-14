"""A quiet in-flight mark for a refetch: a spinner that appears only after 300ms, in a box always reserved."""

import from "react" { useEffect }

def:pub Busy(active: bool, className: str = "") -> JsxElement;
