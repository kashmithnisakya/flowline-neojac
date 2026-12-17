"""The page for one agent's canvas, at /agent: its nodes to move, connect and edit, and a check of the flow."""

import from "@jac/runtime" { Link }
import from "sonner" { toast }
import from stdjac { decode }

def:pub page -> JsxPage;
