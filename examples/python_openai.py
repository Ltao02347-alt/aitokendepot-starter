#!/usr/bin/env python3
"""Minimal chat completion against AI Token Depot with the OpenAI Python SDK.

Reads the key from OPENAI_API_KEY. Install the SDK first: pip install openai
"""

import os
import sys

from openai import OpenAI

api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    sys.exit("Set OPENAI_API_KEY first (see .env.example).")

client = OpenAI(
    api_key=api_key,
    base_url=os.environ.get("OPENAI_BASE_URL", "https://api.aitokendepot.com/v1"),
)

response = client.chat.completions.create(
    model=os.environ.get("OPENAI_MODEL", "deepseek/deepseek-chat"),
    messages=[
        {"role": "user", "content": "In one sentence, what is a prepaid API key?"},
    ],
    max_tokens=100,
)

print(response.choices[0].message.content)

usage = response.usage
if usage is not None:
    print()
    print(f"prompt tokens:     {usage.prompt_tokens}")
    print(f"completion tokens: {usage.completion_tokens}")
    print(f"total tokens:      {usage.total_tokens}")
