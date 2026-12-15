import json
import subprocess

import yaml

with open("app.yaml") as f:
    app = yaml.safe_load(f)
print(f"App {app['name']}: port {app['port']}, {app['replicas']} replicas")

disk = subprocess.run(["df", "-h", "/"], capture_output=True, text=True)
used = disk.stdout.splitlines()[1].split()[4]
print(f"Disk / is {used} full")

with open("status.json", "w") as f:
    json.dump({"app": app["name"], "disk": used}, f, indent=2)
    f.write("\n")
print("Saved status.json")
