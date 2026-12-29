"""Server-only GitHub App plumbing: app tokens, installation tokens, requests, leases
and the write-backs on a move."""

import os;
import time;
import base64;
import secrets;
import socket;
import requests;
import jwt;
import json;
import logging;
import from urllib.parse { quote }

glob log: logging.Logger = logging.getLogger("flowline.github"),
     GITHUB_API: str = os.environ.get("GITHUB_API_BASE") or "https://api.github.com",
     GITHUB_WEB: str = os.environ.get("GITHUB_WEB_BASE") or "https://github.com",
     REVIEW_CHARS: int = 8000,
     WRITERS: list[str] = ["OWNER", "MEMBER", "COLLABORATOR"],
     TOKEN_CACHE: dict[str, dict[str, any]] = {},
     BOT_IDS: dict[str, int] = {},
     SYNC_LEASE: str = "sync:",
     MANUAL_OWNER: str = "manual",
     NO_CONTENTS: str = "GitHub has not been given the Contents permission.",
     NO_APP: str = "GitHub is not set up on this server.",
     NO_ANSWER: str = "GitHub did not give a token for the repository.",
     APP_GONE: str = "The GitHub App is no longer installed where this workspace "
         "connected it.",
     ISSUE_LEASE_SECONDS: int = 30,
     SYNC_BUSY: str = "A GitHub sync was running.";

def app_id -> str;

def app_slug -> str;

def oauth_client -> list[str];
def private_key -> str;
def missing_config -> list[str];

def install_url(state: str) -> str;

def new_state -> str;
def app_jwt -> str;
def installation_token(installation_id: int) -> str;
def installation_contents(installation_id: int) -> str;
def repo_token(installation_id: int, full_name: str, write: bool) -> dict[str, any];
def contents_of(permissions: any) -> str;

def forget_installation(installation_id: int);

def bot_login -> str;
def bot_author(installation_id: int) -> dict[str, str];
def review_notes(installation_id: int, full_name: str, number: int) -> dict[str, any];
def note_line(row: dict[str, any], inline: bool) -> str;
def open_pull(
    installation_id: int,
    full_name: str,
    head: str,
    base: str,
    title: str,
    body: str,
    label: str,
) -> dict[str, any];

def lease_owner -> str;

def acquire_sync_lease(root_jid: str, owner: str, ttl_seconds: int) -> bool;

def release_sync_lease(root_jid: str, owner: str);

def clock -> float;
def safe_error(status: int, body: any) -> dict[str, any];
def gh_request(
    token: str,
    method: str,
    path: str,
    params: dict[str, any] | None = None,
    payload: dict[str, any] | None = None,
) -> dict[str, any];
def exchange_code(code: str) -> str;
def user_owns_installation(user_token: str, installation_id: int) -> dict[str, any];
def sync_issue_state(holder: Root, t: Task, closed: bool, stamp: str) -> str;
def set_issue_state(
    token: str, full_name: str, number: int, want: str
) -> dict[str, any];
def close_issue(token: str, full_name: str, number: int) -> dict[str, any];
def post_comment(token: str, full_name: str, number: int, body: str) -> dict[str, any];
def open_task_issue(
    holder: Root, t: Task, full_name: str, stamp: str
) -> dict[str, any];
def open_new_task_issue(holder: Root, project: Project, t: Task, stamp: str) -> str;
def repo_policy(holder: Root, full_name: str, policy: str) -> bool;
def write_access(holder: Root) -> list[any];
def write_failed(c: any, result: dict[str, any], what: str);
def held_label(held: list[str], name: str) -> str;
def label_writes(
    holder: Root, t: Task, from_id: str, to_id: str, already: str
) -> list[list[str]];
def put_label(
    token: str, full_name: str, number: int, name: str, add: bool
) -> dict[str, any];
def sync_step_labels(
    holder: Root, t: Task, from_id: str, to_id: str, already: str
) -> str;
def shift_label(held: list[str], name: str, on: bool) -> list[str];

glob LABEL_COLORS: dict[str, str] = {
    "sky": "2E6C97",
    "indigo": "5550AC",
    "amber": "A1711A",
    "rose": "A34B83",
    "emerald": "387A51",
    "slate": "6A726E",
};
def ensure_repo_labels(holder: Root, full_name: str) -> int;
