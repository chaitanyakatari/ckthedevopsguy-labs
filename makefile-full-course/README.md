# Makefile, zero to hero: the full course

For the video [Makefile full course for beginners: zero to hero (make, targets, .PHONY, variables, make help)](https://youtu.be/AdKGgFfqktQ) (1:26:31), part of **Makefile, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLQYU4BGFTx_s)).

The seven Makefile lessons in one video, in order, with new cards between them. Nothing was re-recorded: every command and output is the one from the lesson, run for real (GNU make 4.4.1 in a Linux container, Apple's make 3.81 on a Mac), mistakes included, with Windows (WSL) covered in every lesson. Each lesson was made as its own video, so "this video" means that lesson and "the last video" the one before it. Keep your notes folder from lesson to lesson; each lesson's files are in its folder below.

## The seven lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. Your first Makefile | [1:58](https://youtu.be/AdKGgFfqktQ?t=118) | installing make on Linux, Mac and Windows, the project run by hand, targets and recipes, a TAB, "make: not found", "no makefile found", a typo in the target name | [`make-first/`](../make-first/) |
| 2. missing separator | [18:07](https://youtu.be/AdKGgFfqktQ?t=1087) | reading the error, why make needs a TAB, fixing it in vim, "recipe commences before first target" | [`make-separator/`](../make-separator/) |
| 3. No rule to make target | [31:11](https://youtu.be/AdKGgFfqktQ?t=1871) | prerequisites, a misspelt file name, a typo in the target, the wrong folder, Makefile.txt, a renamed file, the same error in a C project | [`make-norule/`](../make-norule/) |
| 4. Nothing to be done for 'all' | [44:58](https://youtu.be/AdKGgFfqktQ?t=2698) | how make compares file times, `touch`, `make -B`, a Python venv that installs once | [`make-uptodate/`](../make-uptodate/) |
| 5. .PHONY | [57:17](https://youtu.be/AdKGgFfqktQ?t=3437) | a folder called test, a file called clean, the `.PHONY` fix, never on real files | [`make-phony/`](../make-phony/) |
| 6. Makefile variables | [1:06:26](https://youtu.be/AdKGgFfqktQ?t=3986) | `make run PORT=8080`, the environment, who wins, `$(info)`, `=` vs `:=`, `$$HOME`, `$@` and `$^`, why cd doesn't stick | [`make-vars/`](../make-vars/) |
| 7. make help | [1:16:47](https://youtu.be/AdKGgFfqktQ?t=4607) | a self-documenting help target, `make -n`, a failing test that stops the build, `$(MAKE)`, `make up` with Docker Compose | [`make-project/`](../make-project/) |

The course ends at [1:25:37](https://youtu.be/AdKGgFfqktQ?t=5137) with a recap card. Every lesson keeps its own chapters on YouTube, so you can jump straight to an error.

## Between lessons

The bumper cards say what to change before each lesson:

- Lesson 2 starts from a broken Makefile: swap the TAB before `@echo` for 4 spaces. No vim? `sudo apt install vim`.
- Lesson 4 on Ubuntu, Debian or WSL needs `sudo apt install python3-venv`. If you renamed `utils.py` to `helpers.py` in lesson 3, rename it back, or start from [`make-uptodate/`](../make-uptodate/).
- Lesson 5's Makefile is in [`make-phony/`](../make-phony/).
- Lesson 7 replaces your Makefile with the project one in [`make-project/`](../make-project/); its Docker part needs Docker Desktop or Docker on Linux.

## Next

Python for DevOps, starting with a venv: [`python-venv/`](../python-venv/).
