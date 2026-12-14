"""The change Ask has proposed and nobody has answered yet, which the board draws dashed."""

glob CELL: dict[str, any] = {"proposal": None};

def tell;

def:pub currentProposal -> any;

def:pub showProposal(proposal: any);

def:pub clearProposal;
