#!/usr/bin/env python3
"""A local stand-in for the model behind Ask, so a gate can drive the server's
`by llm()` calls with no key. Point the server at it with JAC_LLM_ADDRESS
(http://host:port/v1): it serves the one route the server calls, POST
/v1/chat/completions, and answers from a script the gate sets. POST
/_stub/script {"answers": [...]} queues the results the next calls get, in
order, and forgets the calls recorded so far; GET /_stub/calls lists the
requests made since. An answer is sent back as {"result": <answer>}, the
shape the server asks a result in. A call with nothing queued gets a 500,
which the server sees as a model that is down.
Usage: model_stub.py [port] [host]"""
import json
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

STATE = {"answers": [], "calls": []}
LOCK = threading.Lock()


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def _send(self, status, body):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _body(self):
        raw = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        try:
            said = json.loads(raw) if raw else {}
        except ValueError:
            said = {}
        return said if isinstance(said, dict) else {}

    def do_GET(self):
        if self.path == "/_stub/calls":
            with LOCK:
                return self._send(200, {"calls": list(STATE["calls"]), "left": len(STATE["answers"])})
        return self._send(404, {"error": {"message": f"stub: no route for GET {self.path}"}})

    def do_POST(self):
        said = self._body()
        if self.path == "/_stub/script":
            with LOCK:
                STATE["answers"] = list(said.get("answers") or [])
                STATE["calls"] = []
            return self._send(200, {"ok": True})
        if not self.path.endswith("/chat/completions"):
            return self._send(404, {"error": {"message": f"stub: no route for POST {self.path}"}})
        with LOCK:
            STATE["calls"].append(said)
            if not STATE["answers"]:
                return self._send(500, {"error": {"message": "stub: no answer is queued"}})
            answer = STATE["answers"].pop(0)
        return self._send(200, {
            "id": "stub", "object": "chat.completion", "model": said.get("model", "stub"),
            "choices": [{"index": 0, "finish_reason": "stop",
                         "message": {"role": "assistant", "content": json.dumps({"result": answer})}}],
            "usage": {"prompt_tokens": 1, "completion_tokens": 1, "total_tokens": 2},
        })


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8098
    host = sys.argv[2] if len(sys.argv) > 2 else "127.0.0.1"
    server = ThreadingHTTPServer((host, port), Handler)
    print(f"model stub listening on http://{host}:{port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
