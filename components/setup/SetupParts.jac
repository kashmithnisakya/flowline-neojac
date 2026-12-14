"""What every setup step shares: its title block, a field's error line and the save error."""

def:pub StepTitle(title: str, sub: str = "") -> JsxElement;

def:pub FieldError(id: str, message: str) -> JsxElement;

def:pub SaveError(message: str) -> JsxElement;
