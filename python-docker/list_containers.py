import docker

client = docker.from_env()

for c in client.containers.list(all=True):
    print(c.name, c.status)
