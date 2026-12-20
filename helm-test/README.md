# Deployed doesn't mean working: helm test, --wait and --timeout

For the video [Deployed doesn't mean working: helm test, --wait and --timeout (Helm 4, for beginners)](https://youtu.be/QdIhX1bY0o8) (Helm, zero to hero, lesson 5).

Helm said deployed, and not one pod was ready. This lesson shows what "deployed" really means in Helm 4, makes Helm wait until the app is ready with `--wait`, fails on time with `--timeout`, and runs the chart's own tests with `helm test`. Plus the case `--wait` can't catch: pods that are ready, and an app that still fails its test.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the [podinfo](https://github.com/stefanprodan/podinfo) chart 7.0.0 and its built-in faults (`faults.unready`, `faults.testFail`). Every output below is from the video. Times and pod names will differ on yours.

## What you need

- A Kubernetes cluster, `kubectl` and Helm 4: see lesson 1, [`../helm-what/`](../helm-what/).
- The podinfo repository, up to date: see lesson 2, [`../helm-repo/`](../helm-repo/).
- `--set`: see lesson 3, [`../helm-values/`](../helm-values/).

## Helm says deployed. Nothing is ready

`faults.unready=true` makes podinfo's pod never become ready:

```bash
helm install sick podinfo/podinfo --version 7.0.0 --set faults.unready=true
kubectl get pods
```

```
NAME: sick
LAST DEPLOYED: Sun Dec 20 05:37:47 2026
NAMESPACE: default
STATUS: deployed
REVISION: 1
DESCRIPTION: Install complete
...
NAME                            READY   STATUS    RESTARTS   AGE
sick-podinfo-7c9ff6b779-nmnvz   0/1     Running   0          7s
```

`STATUS: deployed`, and the pod is `0/1`: not ready.

## What deployed really means

| | What Helm does |
|---|---|
| no `--wait` | Helm sends the YAML and stops: deployed |
| `--wait` | waits until everything is ready, up to `--timeout` |

Without `--wait`, Helm 4 says deployed as soon as Kubernetes accepts the YAML. Its default, `hookOnly`, waits only for the chart's hooks, never for your pods.

## helm test: the chart's own checks

```bash
helm test sick
```

```
NAME: sick
...
STATUS: deployed
REVISION: 1
DESCRIPTION: Install complete
TEST SUITE:     sick-podinfo-grpc-test-qzcxv
Last Started:   Sun Dec 20 05:39:12 2026
Last Completed: Sun Dec 20 05:39:13 2026
Phase:          Failed
Error: resource Pod/default/sick-podinfo-grpc-test-qzcxv not ready. status: Failed, message: pod sick-podinfo-grpc-test-qzcxv failed
```

`helm test` runs test pods the chart's author wrote. Helm stops at the first failing test. And a test never changes the release:

```bash
helm list
helm uninstall sick
kubectl get pods
```

```
NAME  NAMESPACE  REVISION  UPDATED                               STATUS    CHART          APP VERSION
sick  default    1         2026-12-20 05:37:47.11914 +0000 UTC   deployed  podinfo-7.0.0  7.0.0
release "sick" uninstalled
NAME                           READY   STATUS   RESTARTS   AGE
sick-podinfo-grpc-test-qzcxv   0/1     Error    0          38s
```

The app's pod is gone, but the failed test pod is still here. This chart deletes its test pods only when they pass, so a failed one stays for `kubectl logs`, and `helm uninstall` doesn't remove test pods. Clear failed pods in the namespace:

```bash
kubectl delete pods --field-selector status.phase=Failed
```

```
pod "sick-podinfo-grpc-test-qzcxv" deleted from default namespace
```

## --wait: wait for ready, or fail

```bash
helm install sick podinfo/podinfo --version 7.0.0 --set faults.unready=true --wait --timeout 30s
helm list
helm uninstall sick
```

```
Error: INSTALLATION FAILED: resource Deployment/default/sick-podinfo not ready. status: InProgress, message: Available: 0/1
context deadline exceeded
NAME  NAMESPACE  REVISION  UPDATED                                STATUS  CHART          APP VERSION
sick  default    1         2026-12-20 06:26:34.164432 +0000 UTC   failed  podinfo-7.0.0  7.0.0
release "sick" uninstalled
```

`--wait` makes Helm watch everything the chart made, and say deployed only once it's ready. `--timeout` sets how long (default 5m). Not ready in time: the release is marked `failed`, and stays installed until you uninstall it.

## A healthy release, tested

```bash
helm install well podinfo/podinfo --version 7.0.0 --wait
helm test well
```

```
NAME: well
LAST DEPLOYED: Sun Dec 20 06:29:03 2026
NAMESPACE: default
STATUS: deployed
REVISION: 1
...
TEST SUITE:     well-podinfo-grpc-test-2bnv9
Last Started:   Sun Dec 20 06:29:28 2026
Last Completed: Sun Dec 20 06:29:29 2026
Phase:          Succeeded
TEST SUITE:     well-podinfo-jwt-test-t5scv
Last Started:   Sun Dec 20 06:29:29 2026
Last Completed: Sun Dec 20 06:29:31 2026
Phase:          Succeeded
TEST SUITE:     well-podinfo-service-test-w1j1v
Last Started:   Sun Dec 20 06:29:31 2026
Last Completed: Sun Dec 20 06:29:33 2026
Phase:          Succeeded
```

With `--wait`, deployed means the pods are ready. Three tests, three `Succeeded`.

## Ready is not the same as working

`faults.testFail=true` keeps the pods healthy but makes the app fail its test:

```bash
helm upgrade well podinfo/podinfo --version 7.0.0 --set faults.testFail=true --wait
helm test well
```

```
Release "well" has been upgraded. Happy Helming!
NAME: well
LAST DEPLOYED: Sun Dec 20 06:30:46 2026
NAMESPACE: default
STATUS: deployed
REVISION: 2
DESCRIPTION: Upgrade complete
...
TEST SUITE:     well-podinfo-fault-test-eezm7
Last Started:   Sun Dec 20 06:30:57 2026
Last Completed: Sun Dec 20 06:30:59 2026
Phase:          Failed
Error: resource Pod/default/well-podinfo-fault-test-eezm7 not ready. status: Failed, message: pod well-podinfo-fault-test-eezm7 failed
```

`--wait` passed: the pods are ready. `helm test` failed: the app isn't working. Use `--wait` and `helm test` together. Clean up, both commands on one line:

```bash
helm uninstall well; kubectl delete pods --field-selector status.phase=Failed
```

```
release "well" uninstalled
pod "well-podinfo-fault-test-eezm7" deleted from default namespace
```

## Mac, Windows and Linux

- The helm and kubectl commands are the same on all three.
- Timeouts need a unit: `30s`, `2m` or `1m30s`. `--timeout 30` on its own is an error.
- Two commands on one line with a semicolon work in every shell, Windows PowerShell 5.1 and 7 too.

## Cheat sheet

| Command | What it does |
|---|---|
| `helm install ... --wait` | deployed means ready pods only |
| `--timeout 30s` | max wait, default 5m |
| `STATUS: failed` | not ready in time |
| `helm test well` | run the chart's own tests |
| `Phase: Failed` | the app fails its test |
| `kubectl delete pods --field-selector status.phase=Failed` | clear failed pods |

## Your turn

1. `helm install slow podinfo/podinfo --version 7.0.0 --set faults.unready=true`. What does `STATUS` say? What does `kubectl get pods` say?
2. `helm test slow`, then `kubectl logs` the failed test pod.
3. `helm uninstall slow`, then install it again with `--wait --timeout 20s`. What does `helm list` show?
4. `helm uninstall slow; kubectl delete pods --field-selector status.phase=Failed`.
5. Install `ok` with `--wait`, run `helm test ok`, and count the `Succeeded` lines. Then `helm uninstall ok`.

Previous lesson: [helm upgrade without losing your settings](https://youtu.be/IiJvwjJ9DRk), lab in [`../helm-keep/`](../helm-keep/). Next in this course: [One Helm chart, dev and prod](https://youtu.be/XaIiyvMF-v8) (two values files, `-n dev` and `-n prod`, and an upgrade that undoes itself with `--rollback-on-failure`), lab in [`../helm-envs/`](../helm-envs/).
