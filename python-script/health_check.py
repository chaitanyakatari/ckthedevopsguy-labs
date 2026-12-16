import shutil
import sys

import requests
import yaml

with open("checks.yaml") as f:
    cfg = yaml.safe_load(f)

problems = []
for url in cfg["urls"]:
    try:
        requests.get(url, timeout=2).raise_for_status()
        print("OK  ", url)
    except requests.RequestException as err:
        print("FAIL", url)
        problems.append(f"{url}: {type(err).__name__}")

disk = shutil.disk_usage("/")
used = round(disk.used / disk.total * 100)
print(f"disk / is {used}% full")
if used > cfg["disk_max_percent"]:
    problems.append(f"disk / is {used}% full")

if problems:
    text = "health check failed: " + ", ".join(problems)
    requests.post(cfg["alert_url"], json={"text": text}, timeout=2)
    print("alert sent")
    sys.exit(1)
print("all good")
