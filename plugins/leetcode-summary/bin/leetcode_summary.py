#!/usr/bin/env python3
"""Fetch a LeetCode profile's summary for the Ryoku LeetCode Summary bar plugin.

Usage: leetcode_summary.py <username> <state-dir>
Prints one compact JSON object on stdout. Never writes outside <state-dir>.
"""
import concurrent.futures
import datetime as dt
import json
import os
import sys
import urllib.parse
import urllib.request

BASE = "https://alfa-leetcode-api.onrender.com"
PATHS = ("/profile", "/solved", "/calendar", "/language")


def fetch(username, path):
    req = urllib.request.Request(
        BASE + "/" + urllib.parse.quote(username, safe="") + path,
        headers={"User-Agent": "ryoku-leetcode-summary/0.1", "Accept": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=6) as response:
        return json.load(response)


def bucket(rows, difficulty):
    for row in rows or []:
        if row.get("difficulty") == difficulty:
            return row
    return {}


def compact_number(value):
    try:
        number = int(value)
    except (TypeError, ValueError):
        return "-"
    if number >= 1000000:
        return str(round(number / 1000000, 2)) + "M"
    if number >= 1000:
        return str(round(number / 1000, 1)) + "K"
    return str(number)


def build_dots(raw_calendar):
    try:
        parsed = json.loads(raw_calendar) if isinstance(raw_calendar, str) else raw_calendar
    except (TypeError, ValueError):
        parsed = {}
    counts = {}
    for key, value in (parsed or {}).items():
        try:
            # Calendar keys are Unix timestamps in seconds, not day counts.
            day = dt.datetime.fromtimestamp(int(key), dt.timezone.utc).date()
            counts[day.isoformat()] = min(int(value), 5)
        except (TypeError, ValueError, OSError, OverflowError):
            continue
    today = dt.datetime.now(dt.timezone.utc).date()
    return [counts.get((today - dt.timedelta(days=i)).isoformat(), 0) for i in range(83, -1, -1)]


def main():
    username = sys.argv[1] if len(sys.argv) > 1 else ""
    state_dir = sys.argv[2] if len(sys.argv) > 2 else ""
    cache_path = os.path.join(state_dir, "summary.json") if state_dir else ""

    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        futures = [(path, pool.submit(fetch, username, path)) for path in PATHS]
        results = {}
        for path, future in futures:
            try:
                results[path] = future.result()
            except Exception:
                results[path] = None

    def load_cached():
        if not cache_path:
            return None
        try:
            with open(cache_path, "r", encoding="utf-8") as handle:
                cached = json.load(handle)
            if isinstance(cached, dict) and cached.get("username") == username:
                return cached
        except (OSError, ValueError):
            pass
        return None

    # Never call a partial response live, and never overwrite a good cache with it.
    live = all(value is not None for value in results.values())
    cached = load_cached()
    if not live and cached is not None:
        snapshot = dict(cached)
        snapshot["live"] = False
        snapshot["error"] = "partial or offline API response - showing saved stats"
        print(json.dumps(snapshot, separators=(",", ":")))
        return

    profile = results.get("/profile") or {}
    solved = results.get("/solved") or {}
    calendar = results.get("/calendar") or {}
    languages = results.get("/language") or {}

    total_attempts = bucket(solved.get("totalSubmissionNum"), "All").get("submissions", 0) or 0
    total_accepted = bucket(solved.get("acSubmissionNum"), "All").get("submissions", 0) or 0
    acceptance = round(total_accepted / total_attempts * 100) if total_attempts else 0

    langs = [
        {"name": row.get("languageName", ""), "count": row.get("problemsSolved", 0)}
        for row in (languages.get("languageProblemCount") or [])
    ]
    langs.sort(key=lambda row: row["count"], reverse=True)

    data = {
        "username": username,
        "solved": solved.get("solvedProblem", profile.get("totalSolved", 0)) or 0,
        "easy": solved.get("easySolved", profile.get("easySolved", 0)) or 0,
        "medium": solved.get("mediumSolved", profile.get("mediumSolved", 0)) or 0,
        "hard": solved.get("hardSolved", profile.get("hardSolved", 0)) or 0,
        "total": profile.get("totalQuestions", 0) or 0,
        "rank": profile.get("ranking", 0) or 0,
        "rankText": compact_number(profile.get("ranking", 0)),
        "streak": calendar.get("streak", 0) or 0,
        "activeDays": calendar.get("totalActiveDays", 0) or 0,
        "acceptance": acceptance,
        "accepted": total_accepted,
        "submissions": total_attempts,
        "languages": langs[:3],
        "dots": build_dots(calendar.get("submissionCalendar", "{}")),
        "fetchedAt": int(dt.datetime.now(dt.timezone.utc).timestamp()),
        "live": live,
        "error": "" if live else "some endpoints were unavailable",
    }

    if live and cache_path:
        try:
            os.makedirs(state_dir, exist_ok=True)
            with open(cache_path, "w", encoding="utf-8") as handle:
                json.dump(data, handle)
        except OSError:
            pass
    print(json.dumps(data, separators=(",", ":")))


if __name__ == "__main__":
    main()
