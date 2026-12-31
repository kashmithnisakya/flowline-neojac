"""A pull request Flowline's own review approved: the review posted, its checks read,
and the merge."""

glob NO_CHECKS: str = " (Flowline reads which only with the App's Checks and Commit "
         "statuses permissions)",
     WHY_MAX: int = 300;

comptime MERGE_ORDER: list[str] = ["merge", "squash", "rebase"],
         ALLOWED_BY: dict[str, str] = {
             "merge": "allow_merge_commit",
             "squash": "allow_squash_merge",
             "rebase": "allow_rebase_merge",
         },
         FAILED_CHECKS: list[str] = [
             "failure",
             "timed_out",
             "cancelled",
             "action_required",
             "startup_failure",
             "stale",
         ];

def post_review(
    token: str, full_name: str, number: int, body: str, sha: str
) -> dict[str, any];
def retry_later(got: dict[str, any]) -> bool;
def github_why(got: dict[str, any]) -> str;
def named(names: list[str], one: str, many: str) -> str;
def pull_checks(token: str, full_name: str, sha: str) -> dict[str, any];
def merge_methods(token: str, full_name: str) -> list[str];
def merge_pull(token: str, full_name: str, number: int, sha: str) -> dict[str, any];
def merge_step(token: str, full_name: str, number: int, sha: str) -> dict[str, any];
