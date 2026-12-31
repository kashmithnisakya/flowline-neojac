"""Where a coding run works: a local process for tests, a Docker container, or a Sandjac
host."""

import base64;
import http.client;
import io;
import os;
import json;
import time;
import shlex;
import shutil;
import signal;
import hashlib;
import secrets;
import logging;
import tarfile;
import tempfile;
import threading;
import subprocess;
import from urllib.parse { urlsplit }

glob SANDBOX_HOSTS: tuple[str, ...] = ("fake", "docker", "sandjac"),
     SANDJAC_SECONDS: float = 20.0,
     SANDJAC_START_SECONDS: float = 60.0,
     SANDJAC_LONGEST_SECONDS: int = 86400,
     PROXY_KEY_BYTES: int = 24,
     BRIDGE_USER: int = 10001,
     DOCKER_OLDEST: int = 28,
     DOCKER_SECONDS: int = 60,
     LOCAL_NAMES: tuple[str, ...] = ("localhost", "127.0.0.1", "::1", "0.0.0.0", "::"),
     HARDENED: tuple[str, ...] = (
         "--pull=never",
         "--cap-drop=ALL",
         "--security-opt=no-new-privileges",
         "--log-driver=local",
         "--log-opt=max-size=1m",
     ),
     children: threading.ConcurrentDict[str, int] = threading.ConcurrentDict[str, int](),
     tidying: threading.Lock = threading.Lock();

def log -> logging.Logger;
def own_address -> str;
def sandbox_host -> str;
def sandbox_name(run: str, attempt: int) -> str;
def start_sandbox(job: dict[str, any]) -> str;
def stop_sandbox(name: str);
def sandbox_alive(name: str) -> bool;
def note_end(name: str, code: str);

def folder_of(name: str) -> str;
def bridge_command -> list[str];
def fake_start(name: str, job: dict[str, any]) -> bool;
def fake_see_out(name: str, pid: int);
def fake_stop(name: str);

def address_of(url: str) -> str;
def seen_from_docker(url: str) -> str;
def way_out(job: dict[str, any]) -> list[str];
def job_archive(job: dict[str, any]) -> bytes;
def docker(
    args: list[str], sent: bytes = b"", seconds: int | None = DOCKER_SECONDS
) -> dict[str, any];
def told_job(job: dict[str, any]) -> dict[str, any];
def sandjac(method: str, name: str, body: str = "") -> dict[str, any];
def sandjac_spec(told: dict[str, any], reach: list[str]) -> dict[str, any];
def sandjac_start(name: str, job: dict[str, any]) -> bool;
def docker_ready -> bool;
def docker_steps(name: str, reach: list[str]) -> list[list[str]];
def docker_start(name: str, job: dict[str, any]) -> bool;
def docker_see_out(name: str);
def docker_stop(name: str);
