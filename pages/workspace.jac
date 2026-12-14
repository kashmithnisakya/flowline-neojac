"""The Workspace page, at /workspace: every setting, one section at a time."""

import from "@jac/runtime" { useLocation }
import from "react" { useEffect }
import from "sonner" { toast }

glob BLANK_MEMBER: dict[str, str] = {
    "first_name": "",
    "last_name": "",
    "email": "",
    "github": "",
    "color": "",
    "roleDraft": "",
    "tagDraft": "",
};

def:pub page -> JsxPage;
