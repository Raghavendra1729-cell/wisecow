#!/usr/bin/env python3
"""Checks if an application is up or down using its HTTP status code.

Usage: python3 app_health.py <url> [--interval SECONDS] [--insecure]
"""
import argparse
import http.client
import ssl
import sys
import time
import urllib.error
import urllib.request


def check(url, context):
    """Returns (is_up, reason). 2xx and 3xx codes count as up."""
    try:
        with urllib.request.urlopen(url, timeout=5, context=context) as res:
            return True, f"status {res.status}"
    except urllib.error.HTTPError as e:
        return False, f"status {e.code}"
    except (OSError, http.client.HTTPException) as e:
        return False, f"no response ({e})"


def main():
    parser = argparse.ArgumentParser(description="Application health checker")
    parser.add_argument("url")
    parser.add_argument("--interval", type=int, default=0,
                        help="keep checking every N seconds and show uptime %%")
    parser.add_argument("--insecure", action="store_true",
                        help="allow self-signed certificates")
    args = parser.parse_args()

    context = ssl.create_default_context()
    if args.insecure:
        context.check_hostname = False
        context.verify_mode = ssl.CERT_NONE

    total = up_count = 0
    while True:
        is_up, reason = check(args.url, context)
        total += 1
        up_count += is_up
        line = f"{time.strftime('%F %T')} {'UP' if is_up else 'DOWN'} {args.url} - {reason}"
        if args.interval:
            line += f" - uptime {100 * up_count / total:.1f}%"
        print(line, flush=True)

        if not args.interval:
            sys.exit(0 if is_up else 1)
        time.sleep(args.interval)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
