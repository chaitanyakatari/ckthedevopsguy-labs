import sys
import time

import requests


def get_json(url, tries=3):
    for attempt in range(1, tries + 1):
        try:
            r = requests.get(url, timeout=2)
            r.raise_for_status()
            return r.json()
        except requests.RequestException as err:
            print(f"attempt {attempt} failed: {err}")
            time.sleep(1)
    sys.exit(f"gave up on {url}")


print(get_json(sys.argv[1]))
