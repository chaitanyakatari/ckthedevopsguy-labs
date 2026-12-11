# Is Jenkins dead in 2026? What Jenkins is, and your first build

🎬 Watch the video: https://youtu.be/WJ1pfdhcOH0

Part of **Jenkins, zero to hero**, a beginner course where every step is shown live on a real Jenkins.
We check whether Jenkins is still alive (numbers only, checked on 8 Dec 2026), explain CI/CD and Jenkins in plain words,
then create a first Pipeline job that builds, tests and runs a small Java app straight from GitHub.

Recorded on Jenkins 2.580.3 LTS (`jenkins/jenkins:lts-jdk21`) in Docker. Don't have Jenkins yet? Start with
[`jenkins-install/`](../jenkins-install/).

The sample app and its Jenkinsfile: **https://github.com/chaitanyakatari/jenkins-first-build**

## 1. The numbers (8 Dec 2026)
| What | Value | Source |
|---|---|---|
| Latest weekly release | 2.593 (1 Dec 2026) | jenkins.io/changelog |
| Latest LTS | 2.580.3 (25 Nov 2026); new LTS baseline every 12 weeks, fix releases every 4 weeks | jenkins.io/download |
| Plugins | 2300+ | plugins.jenkins.io |
| Installs reporting usage | 261,263 (Jan 2026), 248,133 (Feb 2026) | stats.jenkins.io |
| Stack Overflow questions, all-time | jenkins 50,452 · github-actions 11,211 | api.stackexchange.com |

## 2. The Jenkinsfile
```groovy
pipeline {
  agent any
  stages {
    stage('Build') { steps { sh 'javac -d build src/Orders.java' } }
    stage('Test')  { steps { sh 'javac -cp build -d build test/OrdersTest.java'
                             sh 'java -cp build OrdersTest' } }
    stage('Run')   { steps { sh 'java -cp build Orders' } }
  }
}
```
(Compacted; the repo's file has one step per line.) If a test check fails, `OrdersTest` exits with code 1, the `sh`
step fails, and Jenkins marks the build as failed.

See it on your machine:
```bash
git clone https://github.com/chaitanyakatari/jenkins-first-build.git
cd jenkins-first-build
cat Jenkinsfile
cat test/OrdersTest.java
```

## 3. Create the job
1. Dashboard → **New Item** → name `orders-first-build` → **Pipeline** → OK.
2. Pipeline section: **Definition** `Pipeline script from SCM`, **SCM** `Git`,
   **Repository URL** `https://github.com/chaitanyakatari/jenkins-first-build.git`, Credentials `- none -` (public repo).
3. **Branches to build**: Jenkins fills in `*/master`. This repo uses `main`: change it to `*/main`, or the build fails.
4. **Script Path**: `Jenkinsfile` (leave it). Save.

## 4. Build and read the result
- **Build Now** → build #1 (green tick = SUCCESS).
- **Stages**: Checkout SCM, Build, Test, Run. The Run stage prints `orders total: 250`.
- **Console Output**: `Obtained Jenkinsfile from git ...`, `Running on Jenkins in /var/jenkins_home/workspace/orders-first-build`,
  `PASS: three orders add up to 250`, `PASS: no orders is 0`, `all tests passed`, `orders total: 250`, and last `Finished: SUCCESS`.

## 5. Where the build ran
```bash
docker exec jenkins ls /var/jenkins_home/workspace/orders-first-build
docker exec jenkins ls /var/jenkins_home/workspace/orders-first-build/build
docker exec jenkins java -version
```
The workspace has the checked-out repo plus `build/` (not in Git): `Orders.class` from Build, `OrdersTest.class` from
Test. All stages share one workspace because they run on the same agent (`agent any`, set once at the top).
This build ran on the **built-in node**, inside the Jenkins container. Fine for learning; the Jenkins docs advise
against building there for real work, because those builds can reach the controller's files.

## Cheat sheet
| | |
|---|---|
| Is Jenkins dead? | No: weekly releases, an LTS line, 2300+ plugins, ~250,000 reporting installs |
| CI / CD | build + test every change / package what passes, ready to deploy |
| First job | New Item → Pipeline → Pipeline script from SCM → Git |
| The trap | `*/master` is the default; most new GitHub repos use `main` |
| Read it | Build Now → Stages → Console Output (bottom line first) |
