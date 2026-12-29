"""Prometheus counters for AI runs, and the /metrics route that serves them."""

import base64;
import hmac;
import logging;
import os;
import from prometheus_client { Counter, Histogram, generate_latest }
import from stdjac { Request, Response }

glob RUNS: any = Counter(
         "flowline_ai_runs", "AI runs settled, by outcome.", ["key", "outcome"]
     ),
     SECONDS: any = Histogram(
         "flowline_ai_run_seconds",
         "Time one AI run took, from its claim to its end.",
         ["key"],
         buckets=[1, 5, 15, 30, 60, 120, 300],
     ),
     TOKENS: any = Counter(
         "flowline_ai_tokens", "Model tokens used by AI runs.", ["direction"]
     ),
     COST: any = Counter(
         "flowline_ai_cost_usd", "Model cost of AI runs, by workspace.", ["workspace"]
     ),
     log: logging.Logger = logging.getLogger("flowline.agents");
def note_run(
    key: str,
    outcome: str,
    ms: int,
    workspace: str,
    tokens_in: int,
    tokens_out: int,
    cost: float,
);

def allowed(said: str) -> bool;

@restspec(method=HTTPMethod.GET, path="/metrics")
def:pub metrics(asked: Request) -> Response;
