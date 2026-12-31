"""The task sheet's property row: a label and a value that reads as plain text until
hovered."""

glob:pub GHOST_SELECT: str = "h-8 max-lg:min-h-11 w-full min-w-0 justify-between "
             "border-transparent bg-transparent px-2 font-normal shadow-none "
             "hover:bg-accent data-[state=open]:bg-accent [&>svg:last-child]:opacity-0 "
             "hover:[&>svg:last-child]:opacity-100 "
             "data-[state=open]:[&>svg:last-child]:opacity-100",
         GHOST_INPUT: str = "h-8 border-transparent bg-transparent px-2 "
             "hover:bg-bg-hover md:text-ui text-ui "
             "[&::-webkit-calendar-picker-indicator]:opacity-0 "
             "hover:[&::-webkit-calendar-picker-indicator]:opacity-100 "
             "focus:[&::-webkit-calendar-picker-indicator]:opacity-100",
         GHOST_DATE: str = "h-8! max-lg:min-h-11 w-full justify-start "
             "border-transparent! bg-transparent! px-2! text-ui! font-normal! "
             "hover:bg-bg-hover!";

def:pub PropRow(label: str, children: any = None, top: bool = False) -> JsxElement;
