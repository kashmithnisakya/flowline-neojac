"""The page for one agent's canvas, at /agent: its settings as six nodes to move, read and edit, then save."""

import from "@jac/runtime" { Link }
import from "sonner" { toast }
import from stdjac { decode }

def:pub page -> JsxPage;
