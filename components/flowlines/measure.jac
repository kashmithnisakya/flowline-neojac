"""Text widths for the flow line drawings, measured on a canvas in the fonts the stations and labels use."""

glob:pub CHIP_FONT: str = "12px 'Geist Variable', Arial, sans-serif",
         NAME_FONT: str = "600 13px 'Geist Variable', Arial, sans-serif",
         META_FONT: str = "12px 'Geist Variable', Arial, sans-serif";
glob MEASURE: dict[str, any] = {"ctx": None, "cache": {}};
def:pub textWidth(text: str, font: str, perChar: float) -> float;
def:pub clearMeasure;
