# Install Jenkins in Docker: the setup wizard, every screen explained

🎬 Watch the video: https://youtu.be/i3IWgJeq7oc

Part of **Jenkins, zero to hero**, a beginner course where every step is shown live on a real Jenkins.
We install Jenkins with one `docker run` line, find the initial admin password in both places it is written, go through
every screen of the setup wizard, look at where Jenkins keeps its data and what the volume saves you from, and fix the
first error almost everyone hits: `port is already allocated`.

Recorded on a Mac with Docker Desktop (Docker 29.9.3), `jenkins/jenkins:lts-jdk21` = Jenkins 2.580.3 LTS (7 Dec 2026).
The `docker` commands are the same on Linux and Windows. On Linux, add `sudo` if your user isn't in the `docker` group.
Container IDs and the generated password change on every run.

## 1. Start Jenkins
```bash
docker run -d --name jenkins -p 8080:8080 -v jenkins_home:/var/jenkins_home jenkins/jenkins:lts-jdk21
```
- `-p 8080:8080`: the web page on http://localhost:8080
- `-v jenkins_home:/var/jenkins_home`: all of Jenkins' data in a named volume
- Port 50000 (in the official docs) is only needed for inbound agents.

Give it about 30 seconds, then:
```bash
docker ps --filter name=jenkins
```

## 2. The admin password: two places
```bash
docker logs jenkins 2>&1 | grep -A4 'following password'
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

## 3. The setup wizard
1. **Unlock Jenkins**: paste the password, Continue.
2. **Customize Jenkins**: *Install suggested plugins* (19 plugins on the screen, 92 with their dependencies in our run) or *Select plugins to install*.
3. **Create First Admin User**. *Skip and continue as admin* keeps the `admin` user with the generated password; creating your own user deletes the `initialAdminPassword` file.
4. **Instance Configuration**: the Jenkins URL (used for email links, PR statuses and `BUILD_URL`). `http://localhost:8080/` is right on a laptop.
5. **Jenkins is ready** → the dashboard. *Build Executor Status 0/2*: two builds at once on the built-in node. Fine for learning; the [Jenkins docs](https://www.jenkins.io/doc/book/security/controller-isolation/) advise against building there.

## 4. Where Jenkins keeps everything
```bash
docker exec jenkins ls -C /var/jenkins_home
docker exec jenkins sh -c 'ls /var/jenkins_home/plugins/*.jpi | wc -l'
docker exec jenkins ls /var/jenkins_home/secrets
docker volume inspect jenkins_home --format '{{.Mountpoint}}'
```

## 5. What the volume saves you from
```bash
docker rm -f jenkins
docker run -d --name jenkins -p 8080:8080 -v jenkins_home:/var/jenkins_home jenkins/jenkins:lts-jdk21
docker exec jenkins ls /var/jenkins_home/users
```
Your user is still there and the browser shows *Sign in to Jenkins*, not the wizard. Without a named volume a new
container starts empty, and the old data is left behind in a volume with no name.

## 6. Error: port is already allocated
```bash
docker run -d --name jenkins2 -p 8080:8080 jenkins/jenkins:lts-jdk21
# docker: Error response from daemon: ... Bind for 0.0.0.0:8080 failed: port is already allocated
docker ps -a --filter name=jenkins2 --format '{{.Names}} {{.Status}}'   # jenkins2 Created
docker rm -v jenkins2
docker run -d --name jenkins2 -p 8082:8080 jenkins/jenkins:lts-jdk21    # any free port on the left
docker rm -fv jenkins2
```

## Clean up
```bash
docker rm -f jenkins
docker volume rm jenkins_home   # deletes all Jenkins data
```

More videos, shown live: [CK The DevOps Guy on YouTube](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)
