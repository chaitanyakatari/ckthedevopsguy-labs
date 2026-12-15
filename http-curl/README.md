# curl and HTTP: the practice API (notes-api)

For the course **curl and HTTP, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLY68K8Xklyg8)), all seven videos:

1. [curl command explained: talk to an API from your terminal, and read what it says back](https://youtu.be/Uv6G2jUtBVs): [steps](#video-1-curl-command-explained)
2. [HTTP status codes explained with curl: 200, 201, 301, 400, 401, 403, 404, 405, 500](https://youtu.be/jlfGl3ccZN8): [steps](#video-2-http-status-codes)
3. [curl POST JSON for beginners: -X POST, -H Content-Type and -d (and the 415 and 400 you'll hit)](https://youtu.be/DCwOy7ms6iU): [steps](#video-3-post-json)
4. [curl Bearer token for beginners: -H "Authorization: Bearer", 401 vs 403, and curl -u](https://youtu.be/6sdj_cQ8tlU): [steps](#video-4-tokens-and-basic-auth)
5. [What does curl -fsSL mean? curl -L, -v, -o, -O and -s for beginners](https://youtu.be/aHrkhU_tqdQ): [steps](#video-5-curl-flags)
6. [curl errors explained: (7) Failed to connect, (6) Could not resolve host, (28), (60) SSL](https://youtu.be/MMqui4plsuU): [steps](#video-6-curl-errors)
7. [curl tutorial for beginners, full course: APIs, status codes, POST JSON, tokens, errors](https://youtu.be/bFNBDj7lpjA) (all six lessons in one video): [notes](#the-full-course-all-six-lessons-in-one-video)

Files: [`server.py`](server.py), a tiny notes API written for this course in plain Python (standard library only). It is the latest version, for all six lessons: it has `/admin` (video 4) and the HTTPS mode (video 6). You run it in Docker, so you don't need Python installed. Its notes live in memory: every restart brings back the same three notes.

`letmein-123`, `reader-456` and `admin:practice` are practice values built into `server.py`, not secrets. Real tokens and passwords are secrets: never paste them into a video, a screenshot or a chat.

Recorded with curl 8.7.1 on macOS, against `server.py` in `python:3.13-alpine`. Windows lines come from Microsoft's and Docker's docs: Windows was not recorded.

## Start the practice API

You need Docker Desktop running (free for personal use) and a terminal: Terminal on a Mac, PowerShell or Command Prompt on Windows, any terminal on Linux.

### 1. Get server.py

Make a new folder, put `server.py` in it, and go into that folder.

**Mac, Linux, WSL:**

```bash
mkdir http-practice
cd http-practice
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/http-curl/server.py
ls
```

**Windows PowerShell** (type `curl.exe`, not `curl`: see [video 1](#video-1-curl-command-explained)):

```powershell
mkdir http-practice
cd http-practice
curl.exe -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/http-curl/server.py
dir
```

**Windows Command Prompt:**

```
mkdir http-practice
cd http-practice
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/http-curl/server.py
dir
```

You should see `server.py` (not `server.py.txt`).

Already have `server.py` from an earlier video? Download it again (the same line), then `docker restart notes`. Video 4 needs `/admin` and video 6 needs the HTTPS mode.

### 2. Start it

In the folder with `server.py`.

**Mac, Linux, WSL:**

```bash
docker run -d --name notes -p 8080:8080 -v "$PWD:/app" python:3.13-alpine python /app/server.py
```

**Windows PowerShell** (one line):

```powershell
docker run -d --name notes -p 8080:8080 -v "${PWD}:/app" python:3.13-alpine python /app/server.py
```

**Windows Command Prompt** (one line):

```
docker run -d --name notes -p 8080:8080 -v "%cd%:/app" python:3.13-alpine python /app/server.py
```

Docker prints a long ID: it started. The first time, it downloads Python first, so it takes a little longer.

Check it: `curl localhost:8080` (PowerShell: `curl.exe localhost:8080`) prints

```
{"message": "Hello! This is the notes API.", "try": "/notes"}
```

### Stopped, removed, or starting a new video

```bash
docker start notes      # stopped (after a restart of your laptop, or docker stop notes)
docker restart notes    # fresh start: notes 1 to 3 again, and it loads a new server.py
```

If `docker start notes` says `No such container`, you removed it: use the `docker run` line again.

### If docker run goes wrong

- **`Conflict. The container name "/notes" is already in use`**: it's already there. You don't need it twice. `docker start notes` starts it if it's stopped.
- **`port is already allocated`**: another program uses 8080. Use `-p 8081:8080`, then type `localhost:8081` wherever this page says `localhost:8080`.
- **An error about the Docker daemon**: Docker Desktop isn't running. Open it and wait until it's running.
- **`docker run` worked, but curl gives `curl: (7)`**: `server.py` wasn't in the folder, so the container stopped at once. `docker rm notes`, `cd` to the folder with the file, and run it again.

### What the API can do

| Request | Answer |
|---|---|
| `GET /` | hello |
| `GET /notes` | all notes |
| `GET /notes/2` | one note (404 if there's none, 400 if it's not a number) |
| `POST /notes` | add a note: JSON `{"text": "..."}` with `Content-Type: application/json` |
| `DELETE /notes/2` | needs `Authorization: Bearer letmein-123` (`reader-456` may only read: 403) |
| `GET /old-notes` | 301, moved to `/notes` |
| `GET /crash` | 500, a server error |
| `GET /admin` | needs basic auth: `curl -u admin:practice` |
| `PUT /notes/1` | 405, method not allowed |

### Clean up

```bash
docker stop notes
docker rm notes
docker rm -f notes-tls   # only if you made the HTTPS copy in video 6
```

Your `server.py` stays in the folder.

## Video 1: curl command explained

For the video [curl command explained: talk to an API from your terminal, and read what it says back](https://youtu.be/Uv6G2jUtBVs) (curl and HTTP, zero to hero, video 1).

What an API, a request, a response, HTTP and curl are, then your first requests, how to read JSON, and `curl -i`: the status line and the headers.

### Is curl installed?

```bash
curl --version
```

The first line on the recording Mac: `curl 8.7.1 (x86_64-apple-darwin26.0) libcurl/8.7.1 (SecureTransport) LibreSSL/3.3.6 zlib/1.2.12 nghttp2/1.69.0`. Yours may show another version: everything here works the same, only the wording of some errors differs.

- **Mac**: built in.
- **Windows 10** (since 2018) and **11**: built in as `curl.exe`. In PowerShell: `curl.exe --version`.
- **Linux**: many have it. If not, on Ubuntu or Debian: `sudo apt install curl` (can't find it? `sudo apt update` first).

Then [start the practice API](#start-the-practice-api).

### The commands, in the order of the video

```bash
curl localhost:8080
```
```
{"message": "Hello! This is the notes API.", "try": "/notes"}
```

`localhost` is this computer, `8080` is the port (the door number we opened with `-p`). The parts of a URL: `http://` the protocol, `localhost` the host, `:8080` the port, `/notes` the path. Leave out `http://` and curl adds it for you.

```bash
curl localhost:8080/notes
```
```
[{"id": 1, "text": "buy milk", "done": false}, {"id": 2, "text": "learn curl", "done": false}, {"id": 3, "text": "call mum", "done": true}]
```

How to read JSON: `[ ]` is a list, `{ }` is one thing (a note), `"id": 1` is a name, a colon, then its value, text is always in double quotes, and `true` or `false` means yes or no.

```bash
curl localhost:8080/notes/2
```
```
{"id": 2, "text": "learn curl", "done": false}
```

```bash
curl localhost:8080/notes/9
```
```
{"error": "note 9 not found"}
```

curl printed something both times. To know for sure that one failed, add `-i` (include the response headers):

```bash
curl -i localhost:8080/notes/9
```
```
HTTP/1.1 404 Not Found
Server: notes-api/1.0
Date: Sat, 12 Dec 2026 11:45:08 GMT
Content-Type: application/json
Content-Length: 30

{"error": "note 9 not found"}
```

The first line is the status line: `HTTP/1.1` the version, `404` the status code, `Not Found` the same in words. Then the headers, one per line (`Date` is always in GMT). Then an empty line, then the body.

```bash
curl -i localhost:8080/notes/2
```

`HTTP/1.1 200 OK`: it worked. `Content-Length: 47`.

Small `-i` shows everything. Capital `-I` asks for the headers only (video 2).

### Mistakes from the video, and the fix

**Running `docker run` twice:**

```
docker: Error response from daemon: Conflict. The container name "/notes" is already in use by container "<a long ID>". You have to remove (or rename) that container to be able to reuse that name.
```

It's already running. Later, after a restart, `docker start notes` brings it back without the long line.

**One letter wrong in the path:**

```bash
curl localhost:8080/note
```
```
{"error": "no such path: /note"}
```

The path must match exactly: `notes`, with an s.

**The API isn't running** (restarted laptop, Docker closed):

```bash
docker stop notes
curl localhost:8080/notes
```
```
curl: (7) Failed to connect to localhost port 8080 after 0 ms: Couldn't connect to server
```

**The wrong port** gives the same error:

```bash
curl localhost:8000/notes
```
```
curl: (7) Failed to connect to localhost port 8000 after 1 ms: Couldn't connect to server
```

Fix: is it running, and is it the right port?

```bash
docker start notes
curl localhost:8080/notes
```

The notes are back. The words after `(7)` depend on the curl version: newer curl says `Could not connect to server`, older ones (Ubuntu 22.04) say `Connection refused`. The `7` always means the same: nothing answered.

### Windows PowerShell: type curl.exe

In Windows PowerShell (the one that comes with Windows), `curl` is not curl: it runs `Invoke-WebRequest`, which has other options, so `-i` doesn't do what you saw. It may even ask a security question first. Type `curl.exe`:

```powershell
curl.exe localhost:8080/notes
curl.exe -i localhost:8080/notes/9
```

In PowerShell 7, `curl` is the real curl. In Command Prompt and in WSL, plain `curl` works as shown.

## Video 2: HTTP status codes

For the video [HTTP status codes explained with curl: 200, 201, 301, 400, 401, 403, 404, 405, 500](https://youtu.be/jlfGl3ccZN8) (curl and HTTP, zero to hero, video 2).

Each common status code made to happen with `curl -i`, and what it means. Read the first digit: `2xx` it worked, `3xx` go somewhere else, `4xx` your request has a problem, `5xx` the server has a problem (`1xx`: wait, more is coming, rare).

Stopped since video 1? `docker start notes`. New here? [Start the practice API](#start-the-practice-api). The `Server` and `Date` headers are left out below.

### The commands, in the order of the video

```bash
curl -i localhost:8080/crash
```
```
HTTP/1.1 500 Internal Server Error
...
{"error": "something broke on the server"}
```

**200 OK and 201 Created**

```bash
curl -i localhost:8080/notes/1
```
```
HTTP/1.1 200 OK
...
{"id": 1, "text": "buy milk", "done": false}
```

```bash
curl -i -X POST localhost:8080/notes -H "Content-Type: application/json" -d '{"text": "water the plants"}'
```
```
HTTP/1.1 201 Created
Content-Type: application/json
Content-Length: 53
Location: /notes/4

{"id": 4, "text": "water the plants", "done": false}
```

`Location` says where the new note lives. Run it again and you get note 5. Video 3 explains every part of this line. On Windows the quotes are different:

```
Command Prompt:
curl -i -X POST localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"water the plants\"}"

Windows PowerShell:
curl.exe --% -i -X POST localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"water the plants\"}"
```

**301 Moved Permanently**

```bash
curl -i localhost:8080/old-notes
```
```
HTTP/1.1 301 Moved Permanently
Content-Type: application/json
Content-Length: 20
Location: /notes

{"moved": "/notes"}
```

A browser would go to `Location` by itself. curl doesn't. `-L` makes it follow (video 5):

```bash
curl -L localhost:8080/old-notes
```

prints the notes, with note 4 from a moment ago.

**400 Bad Request**

```bash
curl -i localhost:8080/notes/abc
```
```
HTTP/1.1 400 Bad Request
...
{"error": "note id must be a number"}
```

Always read the body: a good API tells you what to fix.

**401 Unauthorized vs 403 Forbidden**

```bash
curl -i -X DELETE localhost:8080/notes/1
```
```
HTTP/1.1 401 Unauthorized
Content-Type: application/json
Content-Length: 27
WWW-Authenticate: Bearer

{"error": "missing token"}
```

```bash
curl -i -X DELETE localhost:8080/notes/1 -H "Authorization: Bearer reader-456"
```
```
HTTP/1.1 403 Forbidden
...
{"error": "this token can only read"}
```

401: who are you? Add the token, or check it's right. 403: I know you, and you may not do this. Sending the same token again won't help.

**404 Not Found and 405 Method Not Allowed**

```bash
curl -i localhost:8080/notes/9
```
```
HTTP/1.1 404 Not Found
...
{"error": "note 9 not found"}
```

```bash
curl -i -X PUT localhost:8080/notes/1
```
```
HTTP/1.1 405 Method Not Allowed
Content-Type: application/json
Content-Length: 37
Allow: GET, DELETE

{"error": "PUT is not allowed here"}
```

The path is right, the method is wrong. `Allow` lists the methods that do work.

**500 Internal Server Error**

```bash
curl -i localhost:8080/crash
```

The request was fine: the server broke while answering. Sometimes it's a short hiccup and trying again later works; often it's a bug. If it's your server, read its logs. If it's someone else's, wait, or tell them.

### The trap: curl doesn't fail on a 404

```bash
curl localhost:8080/notes/9
echo "exit code: $?"
```
```
{"error": "note 9 not found"}
exit code: 0
```

Zero means "it worked": curl got an answer, and it doesn't care that the answer was 404. In a script that's dangerous. Add `-f`:

```bash
curl -f localhost:8080/notes/9
echo "exit code: $?"
```
```
curl: (22) The requested URL returned error: 404
exit code: 22
```

`-f` only reacts to 4xx and 5xx, and it hides the body, so leave it out while you're exploring.

### curl -I: only the headers

```bash
curl -I localhost:8080/notes/1
```
```
HTTP/1.1 200 OK
Server: notes-api/1.0
Date: ...
Content-Type: application/json
Content-Length: 45
```

`Content-Length: 45`, but no body: `-I` sends a HEAD request.

### Windows

The status codes are the same. In PowerShell type `curl.exe`, and the exit code is in `$LASTEXITCODE` (in PowerShell `$?` is only True or False). In Command Prompt: `echo %errorlevel%`. Mac, Linux and WSL: `echo $?` as shown.

## Video 3: POST JSON

For the video [curl POST JSON for beginners: -X POST, -H Content-Type and -d (and the 415 and 400 you'll hit)](https://youtu.be/DCwOy7ms6iU) (curl and HTTP, zero to hero, video 3).

Build a POST one part at a time, `-X POST` (the method), `-H "Content-Type: application/json"` (what kind of data it is) and `-d` (the data, the body), and make every beginner mistake on the way.

To match the screen, start fresh: `docker restart notes` (or `docker start notes`, or [start the practice API](#start-the-practice-api)). `curl localhost:8080/notes` shows the three notes.

The backslash at the end of a line means: the command carries on on the next line (Mac, Linux, WSL). Nothing may come after it, not even a space. On Windows, type each command on one line, with the Windows quotes below.

### The commands, in the order of the video

**415: forgot Content-Type**

```bash
curl -i -X POST localhost:8080/notes \
  -d '{"text": "water the plants"}'
```
```
HTTP/1.1 415 Unsupported Media Type
...
{"error": "Content-Type must be application/json"}
```

Without `-H`, curl labels the data as form data (`application/x-www-form-urlencoded`). The JSON is fine, the label is wrong.

**201 Created**

```bash
curl -i -X POST localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{"text": "water the plants"}'
```
```
HTTP/1.1 201 Created
...
Location: /notes/4

{"id": 4, "text": "water the plants", "done": false}
```

The server picks the id, not you. Note 5 or more on yours? Fine: every POST makes a new note.

```bash
curl localhost:8080/notes/4
```
```
{"id": 4, "text": "water the plants", "done": false}
```

**400: broken JSON** (the quote after `plants` is missing)

```bash
curl -i -X POST localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{"text": "water the plants}'
```
```
HTTP/1.1 400 Bad Request
...
{"error": "body is not valid JSON"}
```

Look for a missing quote, a missing brace, or a comma in the wrong place. Lost one of the single quotes and the prompt changed to `quote>`? Press Ctrl+C and type it again.

**400: valid JSON, the wrong name** (`title` instead of `text`)

```bash
curl -i -X POST localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{"title": "water the plants"}'
```
```
HTTP/1.1 400 Bad Request
...
{"error": "text is required"}
```

**Double quotes outside: the mess**

```bash
curl -i localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d "{"text": "call the bank"}"
```
```
HTTP/1.1 400 Bad Request
...
{"error": "body is not valid JSON"}
curl: (6) Could not resolve host: the
curl: (3) unmatched close brace/bracket in URL position 5:
bank}
    ^
```

The shell used the double quotes for itself, so the server got broken JSON, and curl took the leftover words `the` and `bank}` as more web addresses. The rule on Mac, Linux and WSL: **single quotes outside, double quotes inside**.

**Do you need -X POST?**

```bash
curl -i localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{"text": "call the bank"}'
```

`201 Created`, note 5. `-d` already makes curl send a POST, so `-X POST` is optional. It makes the command easier to read.

**Send a file: -d @note.json**

```bash
echo '{"text": "book the dentist"}' > note.json
cat note.json
curl -i localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d @note.json
```

`cat` shows `{"text": "book the dentist"}`, then `201 Created`, note 6. The `@` means: read the data from this file.

A wrong file name (`notes.json`, with an s):

```
curl: Failed to open notes.json
curl: option -d: error encountered when reading a file
```

Nothing was sent. Check the name, and that you're in the same folder.

**The shortcut: --json** (curl 7.82 or newer, check with `curl --version`)

```bash
curl -i --json '{"text": "pay the rent"}' localhost:8080/notes
curl localhost:8080/notes
```

`201 Created`, note 7, then all seven notes. `--json` sets `Content-Type: application/json` (and `Accept: application/json`) for you. If curl says the option is unknown, your curl is too old (Ubuntu 22.04): use `-H` and `-d`.

### Windows: the quotes

Command Prompt: single quotes don't work. Use double quotes outside, and a backslash before every double quote inside. Windows PowerShell: `curl.exe --%` passes the rest of the line as typed, then the same line as Command Prompt, on one line.

```
201 Created
cmd:        curl -i -X POST localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"water the plants\"}"
PowerShell: curl.exe --% -i -X POST localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"water the plants\"}"

415, no header
cmd:        curl -i -X POST localhost:8080/notes -d "{\"text\": \"water the plants\"}"
PowerShell: curl.exe --% -i -X POST localhost:8080/notes -d "{\"text\": \"water the plants\"}"

Without -X POST
cmd:        curl -i localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"call the bank\"}"
PowerShell: curl.exe --% -i localhost:8080/notes -H "Content-Type: application/json" -d "{\"text\": \"call the bank\"}"

From a file (make note.json in Notepad, save as UTF-8)
cmd:        curl -i localhost:8080/notes -H "Content-Type: application/json" -d @note.json
PowerShell: curl.exe -i localhost:8080/notes -H "Content-Type: application/json" -d "@note.json"

--json
cmd:        curl -i --json "{\"text\": \"pay the rent\"}" localhost:8080/notes
PowerShell: curl.exe --% -i --json "{\"text\": \"pay the rent\"}" localhost:8080/notes
```

In PowerShell, quote `"@note.json"`, or PowerShell grabs the `@` for itself. In PowerShell 7.3 or newer, `curl.exe` with the Mac line (single quotes) works as it is, on one line. In WSL, everything is the same as Mac and Linux.

## Video 4: tokens and basic auth

For the video [curl Bearer token for beginners: -H "Authorization: Bearer", 401 vs 403, and curl -u](https://youtu.be/6sdj_cQ8tlU) (curl and HTTP, zero to hero, video 4).

Prove who you are: a Bearer token in the `Authorization` header, the 401s and the 403 you'll hit, the token in a variable, and basic auth with `curl -u`.

**This video needs the newest `server.py`** (it adds `/admin`). [Download it again](#1-get-serverpy), then `docker restart notes`. That also puts back notes 1 to 3: delete as much as you like.

### The commands, in the order of the video

**401 first**

```bash
curl -i -X DELETE localhost:8080/notes/3
```
```
HTTP/1.1 401 Unauthorized
...
WWW-Authenticate: Bearer

{"error": "missing token"}
```

`WWW-Authenticate` tells you which type the API wants: Bearer.

A typo in the token (the last digit missing):

```bash
curl -i -X DELETE localhost:8080/notes/3 \
  -H "Authorization: Bearer letmein-12"
```
```
HTTP/1.1 401 Unauthorized
...
{"error": "invalid token"}
```

Forgetting the word Bearer:

```bash
curl -i -X DELETE localhost:8080/notes/3 \
  -H "Authorization: letmein-123"
```
```
HTTP/1.1 401 Unauthorized
...
{"error": "invalid token"}
```

The token is right, but without its type in front the API can't use it. Write `Bearer` with a capital B.

**The right token: 200**

```bash
curl -i -X DELETE localhost:8080/notes/3 \
  -H "Authorization: Bearer letmein-123"
```
```
HTTP/1.1 200 OK
...
{"deleted": 3}
```

Run it again:

```
HTTP/1.1 404 Not Found
...
{"error": "note 3 not found"}
```

The token is fine, note 3 is gone: now the error is about the note, not about you.

A real token that may only read:

```bash
curl -i -X DELETE localhost:8080/notes/2 \
  -H "Authorization: Bearer reader-456"
```
```
HTTP/1.1 403 Forbidden
...
{"error": "this token can only read"}
```

**Keep the token in a variable** (no spaces around `=`)

```bash
TOKEN=letmein-123
curl -i -X DELETE localhost:8080/notes/2 \
  -H "Authorization: Bearer $TOKEN"
```

`200 OK`, `{"deleted": 2}`. The shell swapped `$TOKEN` for the value before curl ran. The `TOKEN=` line is saved in your shell history: fine for a practice token. For a real one, type `read -s TOKEN`, paste it, and press Enter: nothing shows, and nothing lands in your history.

The trap, single quotes:

```bash
curl -i -X DELETE localhost:8080/notes/1 \
  -H 'Authorization: Bearer $TOKEN'
```
```
HTTP/1.1 401 Unauthorized
...
{"error": "invalid token"}
```

Inside single quotes the shell doesn't touch the `$`, so curl sent the words `$TOKEN`. For headers with a variable: double quotes.

**Basic auth: curl -u**

```bash
curl -i localhost:8080/admin
```
```
HTTP/1.1 401 Unauthorized
...
WWW-Authenticate: Basic realm="notes"

{"error": "log in first"}
```

```bash
curl -i -u admin:wrong localhost:8080/admin
```
```
HTTP/1.1 401 Unauthorized
...
{"error": "wrong user or password"}
```

```bash
curl -i -u admin:practice localhost:8080/admin
```
```
HTTP/1.1 200 OK
...
{"message": "Hello, admin. You are logged in.", "notes": 1}
```

(`"notes"` is how many notes are left: 1 after the deletes above, 3 on a fresh start.)

To keep a password out of the command, give `-u` only the user name. curl asks for the password and hides it as you type:

```bash
curl -i -u admin localhost:8080/admin
```
```
Enter host password for user 'admin':
```

**Basic auth is not encrypted**

`-u` sends a header `Authorization: Basic` plus `user:password` in base64. By hand:

```bash
echo -n admin:practice | base64
echo YWRtaW46cHJhY3RpY2U= | base64 -d; echo
```
```
YWRtaW46cHJhY3RpY2U=
admin:practice
```

`-n`: no newline at the end, or it gets encoded too. On an older Mac, use `base64 --decode`. Base64 is not encryption: anyone who sees it can read it. Send passwords and tokens over HTTPS only (localhost on your own laptop is fine for practice).

### Windows: tokens and variables

```
Command Prompt:
set TOKEN=letmein-123
curl -i -X DELETE localhost:8080/notes/2 -H "Authorization: Bearer %TOKEN%"

Windows PowerShell:
$TOKEN = "letmein-123"
curl.exe -i -X DELETE localhost:8080/notes/2 -H "Authorization: Bearer $TOKEN"
```

Don't use the `--%` trick from video 3 here: it stops PowerShell from swapping in `$TOKEN`. `-u admin:practice` works the same everywhere (`curl.exe` in PowerShell). Base64 in PowerShell:

```powershell
[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("admin:practice"))
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("YWRtaW46cHJhY3RpY2U="))
```

In WSL, everything is the same as Mac and Linux, base64 too.

## Video 5: curl flags

For the video [What does curl -fsSL mean? curl -L, -v, -o, -O and -s for beginners](https://youtu.be/aHrkhU_tqdQ) (curl and HTTP, zero to hero, video 5).

`-L` follows a redirect, `-v` shows everything sent and received, `-o` and `-O` save to a file, `-s` and `-sS` hide the progress meter, and `curl -fsSL` one letter at a time.

Start fresh: `docker restart notes` (or [start the practice API](#start-the-practice-api)). On Windows PowerShell type `curl.exe` instead of `curl`; in Command Prompt, `curl` works as it is. The flags are the same everywhere.

### The commands, in the order of the video

**-L: follow redirects**

```bash
curl localhost:8080/old-notes
```
```
{"moved": "/notes"}
```

```bash
curl -i localhost:8080/old-notes
```

`HTTP/1.1 301 Moved Permanently` and `Location: /notes`. curl shows the answer it got, and stops.

```bash
curl -iL localhost:8080/old-notes
```
```
HTTP/1.1 301 Moved Permanently
...
Location: /notes

HTTP/1.1 200 OK
...
Content-Length: 140

[{"id": 1, "text": "buy milk", "done": false}, {"id": 2, "text": "learn curl", "done": false}, {"id": 3, "text": "call mum", "done": true}]
```

`-iL` is `-i` and `-L` joined. Capital matters: small `-l` is "list only" for FTP and follows nothing.

**-v: see everything**

```bash
curl -v localhost:8080/notes/1
```
```
* Host localhost:8080 was resolved.
* IPv6: ::1
* IPv4: 127.0.0.1
*   Trying [::1]:8080...
* Connected to localhost (::1) port 8080
> GET /notes/1 HTTP/1.1
> Host: localhost:8080
> User-Agent: curl/8.7.1
> Accept: */*
>
* Request completely sent off
< HTTP/1.1 200 OK
< Server: notes-api/1.0
< Date: ...
< Content-Type: application/json
< Content-Length: 45
<
{"id": 1, "text": "buy milk", "done": false}
* Connection #0 to host localhost left intact
```

`*` is curl telling you what it's doing, `>` is what you sent, `<` is what came back, and the body has no sign. The `*`, `>` and `<` lines are only for your screen: if you pipe or save the answer, only the body goes along.

**-o and -O: save to a file**

```bash
curl -o note.json localhost:8080/notes/1
cat note.json
```

No note on screen, a progress meter instead (`% Total ...`, 45 bytes). curl shows it when the answer goes into a file or another command. `cat` shows `{"id": 1, "text": "buy milk", "done": false}`. The file lands in the folder you're in, and `-o` replaces a file with the same name without asking.

```bash
curl -O localhost:8080/notes
file notes
```
```
notes: JSON data
```

Capital `-O` keeps the name from the address: the last part, `notes`.

```bash
curl -O localhost:8080/
```
```
curl: Remote file name has no length
curl: (23) Failed writing received data to disk/application
```

There is no name in the address. That's curl 8.7. Newer curl (8.10 and up) saves it as `curl_response` instead. Either way: use small `-o` and pick the name.

**-s and -sS: stay quiet**

```bash
curl -s -o note.json localhost:8080/notes/1
```

Nothing at all on screen: the note is in the file. Silent hides curl's own messages, not the answer.

```bash
curl -s localhost:9999
echo "exit code: $?"
```
```
exit code: 7
```

Nothing runs on port 9999: no answer, and no error. `-s` hides errors too. Add capital `-S`:

```bash
curl -sS localhost:9999
```
```
curl: (7) Failed to connect to localhost port 9999 after 0 ms: Couldn't connect to server
```

Quiet when it works, loud when it fails.

**curl -fsSL**

`-f` fail on 4xx and 5xx (video 2), `-s` silent, `-S` but show errors, `-L` follow redirects. The order doesn't matter.

```bash
curl -fsSL localhost:8080/old-notes
curl -fsSL localhost:8080/notes/9
```

The first prints the notes (followed, quietly). The second:

```
curl: (22) The requested URL returned error: 404
```

Install guides often pipe it into `sh` (`curl -fsSL URL | sh`), which runs code you haven't seen. Safer: `curl -fsSL URL -o install.sh`, read it with `cat install.sh`, then `sh install.sh`. Only from people you trust.

### Windows

To read a saved file, use `type note.json` (Command Prompt and PowerShell). There is no `file` command on Windows (WSL has it). Exit code: `echo %errorlevel%` in Command Prompt, `$LASTEXITCODE` in PowerShell. In WSL, everything is the same as Mac and Linux.

## Video 6: curl errors

For the video [curl errors explained: (7) Failed to connect, (6) Could not resolve host, (28), (60) SSL](https://youtu.be/MMqui4plsuU) (curl and HTTP, zero to hero, video 6).

Every curl error has a number. The ones you'll meet most, caused for real, with the right fix for each.

**This video needs the newest `server.py`** (its HTTPS mode). [Download it again](#1-get-serverpy), then `docker restart notes`.

How to read a curl error: `curl:` means curl itself stopped before you got a normal answer. The number in brackets is also the exit code (`echo $?`). Then the words: what went wrong. No `curl:` at all? The server answered: read the status code (video 2). With `-f`, a 4xx or 5xx shows as `curl: (22)` (video 5).

### The HTTPS copy on port 8443 (for errors 60, 35 and 52)

In the same folder as `server.py`, make a certificate for `localhost`, then start a second container. On Windows, run these two in WSL.

```bash
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" -keyout key.pem -out cert.pem
docker run -d --name notes-tls -p 8443:8443 -v "$PWD:/app" -e PORT=8443 -e TLS_CERT=/app/cert.pem -e TLS_KEY=/app/key.pem python:3.13-alpine python /app/server.py
```

`cert.pem` is the certificate, `key.pem` its private key: both stay in your folder.

### The commands, in the order of the video

**(7) Failed to connect**

```bash
docker stop notes
curl localhost:8080/notes
```
```
curl: (7) Failed to connect to localhost port 8080 after 0 ms: Couldn't connect to server
```

0 ms: curl reached the computer, but nothing was listening on that port, so the "no" came back at once. Start it:

```bash
docker start notes
curl localhost:8080/notes
```

The three notes. The other reason, the wrong port:

```bash
curl localhost:8090/notes
```
```
curl: (7) Failed to connect to localhost port 8090 after 0 ms: Couldn't connect to server
```

`docker port notes` shows the right one (`0.0.0.0:8080`; the second line is the same for IPv6):

```bash
docker port notes
curl localhost:8080/notes/1
```

Fix for (7): start the server, or check the port.

**(6) Could not resolve host**

```bash
curl localhots:8080/notes
```
```
curl: (6) Could not resolve host: localhots
```

No computer is called `localhots`, so curl never tried to connect. Fix the spelling: `curl localhost:8080/notes/1`. Right spelling on a real site and still (6)? Check your internet connection. And if (6) names a word that isn't your host at all, your quotes broke (video 3).

**(28) Timed out**

`192.0.2.1` is an address kept for documentation: nothing answers there.

```bash
curl --connect-timeout 3 http://192.0.2.1/notes
```
```
curl: (28) Failed to connect to 192.0.2.1 port 80 after 3002 ms: Timeout was reached
```

```bash
curl -m 2 http://192.0.2.1/notes
```
```
curl: (28) Connection timed out after 2002 milliseconds
```

(7) is an instant no, (28) is silence: the address is wrong, the machine is down, or a firewall drops the request. Without `--connect-timeout`, curl waits until your system gives up (75 seconds on the recording Mac). `-m` limits the whole request. Fix for (28): check the address, then the firewall.

**(60) SSL certificate problem** (needs [the HTTPS copy](#the-https-copy-on-port-8443-for-errors-60-35-and-52))

```bash
curl https://localhost:8443/notes
```
```
curl: (60) SSL certificate problem: self signed certificate
More details here: https://curl.se/docs/sslcerts.html
```

(and a few lines of explanation). curl trusts a certificate only if someone it already trusts (a certificate authority, the "ca" in `--cacert`) signed it. You signed this one yourself. The right fix: tell curl which certificate to trust.

```bash
curl --cacert cert.pem https://localhost:8443/notes
```

The notes, over HTTPS, with the check still on.

`-k` makes the error go away by switching the check off: then curl would talk to anyone pretending to be your server. **`-k` is never the fix.** If it's a server you don't run, the people who run it must fix its certificate. On a work laptop, (60) often says `unable to get local issuer certificate`: your company checks the traffic. Ask your IT team for the company certificate and use it with `--cacert`.

The second form of (60), the wrong name:

```bash
curl --cacert cert.pem https://127.0.0.1:8443/notes
```
```
curl: (60) SSL: no alternative certificate subject name matches target ipv4 address '127.0.0.1'
```

The certificate says `localhost`, so use `localhost`. Fix for (60): trust the right certificate, and use the right name.

**http vs https: (35) and (52)**

HTTPS to the plain HTTP port:

```bash
curl https://localhost:8080/notes
```
```
curl: (35) LibreSSL SSL_connect: SSL_ERROR_SYSCALL in connection to localhost:8080
```

On Linux the words often say `wrong version number`: same number, same meaning. Plain HTTP to the HTTPS port:

```bash
curl http://localhost:8443/notes
```
```
curl: (52) Empty reply from server
```

Both usually mean the same mix-up: match the start of the address (`http://` or `https://`) to the port.

### Windows

In PowerShell type `curl.exe`. The numbers (6), (7), (28), (60) mean the same everywhere. The words after an SSL error differ, because Windows curl uses Windows' own security (schannel): search the number. Exit code: `echo %errorlevel%` in Command Prompt, `$LASTEXITCODE` in PowerShell. In WSL, the same as Mac and Linux.

### Clean up

```bash
docker rm -f notes notes-tls
```

## The full course: all six lessons in one video

For the video [curl tutorial for beginners, full course: APIs, status codes, POST JSON, tokens, errors](https://youtu.be/bFNBDj7lpjA) (curl and HTTP, zero to hero, video 7, the full course).

The six lessons above, in one video. Each lesson was made as its own video, so "this video" or "video two" means this lesson or lesson two. Use the latest `server.py` from this folder: it works for all six lessons, so the "download it again" notes in lessons 4 and 6 don't apply.

1. [Start the practice API](#start-the-practice-api) once, then follow [lesson 1](#video-1-curl-command-explained). Keep the API running at the end: skip lesson 1's clean-up.
2. [Lesson 2](#video-2-http-status-codes): keep it running.
3. [Lesson 3](#video-3-post-json): first `docker restart notes`, so your notes match the screen (notes 1 to 3 again).
4. [Lesson 4](#video-4-tokens-and-basic-auth): `docker restart notes` again.
5. [Lesson 5](#video-5-curl-flags): `docker restart notes` again (lesson 4 deleted some notes).
6. [Lesson 6](#video-6-curl-errors): first `docker stop notes`, to see error 7. For the HTTPS part, the two setup lines are in [the HTTPS copy](#the-https-copy-on-port-8443-for-errors-60-35-and-52).

Clean up at the end:

```bash
docker rm -f notes notes-tls
```
