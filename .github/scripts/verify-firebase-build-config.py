#!/usr/bin/env python3
"""Fail-closed validation for BARBERLY's Android Firebase build configuration."""
from __future__ import annotations

import os
import re
import sys

EXPECTED_PROJECT_ID = "barberly-1f089"


def fail(message: str) -> "None":
    print("::error::" + message)
    raise SystemExit(1)


api_key = os.environ.get("FIREBASE_API_KEY", "").strip()
sender_id = os.environ.get("FIREBASE_MESSAGING_SENDER_ID", "").strip()
project_id = os.environ.get("FIREBASE_PROJECT_ID", "").strip() or EXPECTED_PROJECT_ID
app_id = os.environ.get("FIREBASE_APP_ID", "").strip()

missing = [
    name
    for name, value in (
        ("FIREBASE_API_KEY", api_key),
        ("FIREBASE_MESSAGING_SENDER_ID", sender_id),
        ("FIREBASE_APP_ID", app_id),
    )
    if not value
]
if missing:
    fail("Required Firebase Android build variables are missing: " + ", ".join(missing))

if project_id != EXPECTED_PROJECT_ID:
    fail("FIREBASE_PROJECT_ID must target the configured BARBERLY project.")

if not re.fullmatch(r"[0-9]+", sender_id):
    fail("FIREBASE_MESSAGING_SENDER_ID must contain only digits.")

prefix = f"1:{sender_id}:android:"
if not app_id.startswith(prefix):
    fail("FIREBASE_APP_ID does not belong to the configured Messaging Sender ID.")
app_suffix = app_id[len(prefix):]
if not app_suffix or not re.fullmatch(r"[A-Za-z0-9_-]+", app_suffix):
    fail("FIREBASE_APP_ID has an invalid Android app identifier suffix.")

# Never print client configuration values into Actions logs.
print("Firebase Android build configuration validated; values withheld.")
