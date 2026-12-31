"""What the GitHub App will be able to do, row by row, and the permissions it asks
GitHub for."""

glob PERMISSIONS: list[list[str]] = [
         ["read", "Read issues and pull requests in the repositories you pick"],
         ["read", "Receive events when they change, so cards stay current"],
         [
             "write",
             "Write to an issue only when you create, close or reopen one from a task",
         ],
         [
             "write",
             "Add or take off a step's label, where a repository has label sync on",
         ],
         [
             "write",
             "Clone a repository for a coding agent's run, with a token for that "
             "repository alone",
         ],
         [
             "write",
             "Push a coding agent's branch and open its pull request, once a person "
             "says yes",
         ],
     ],
     SCOPES: list[str] = [
         "Issues: read and write · Pull requests: read and write · Metadata: read",
         "Issues: read and write · Pull requests: read and write · Contents: read and "
         "write · Metadata: read",
     ];

def:pub ConnectScopes(coding: bool) -> JsxElement;
