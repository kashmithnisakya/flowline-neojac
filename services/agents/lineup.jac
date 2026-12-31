"""Which coding agent and model maker a role's agent runs on: the lookups crew, keys and
sandbox share."""

import os;

def agents_for_roles(holder: Root) -> list[Agent];
def main_runner(holder: Root) -> str;
def run_on(agents: list[Agent], runner: str, model: str);
def acp_agent(key: str) -> dict[str, any];
def provider_info(key: str) -> dict[str, any];
def model_base(provider: str) -> str;
