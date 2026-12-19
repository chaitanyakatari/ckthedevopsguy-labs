# Networking for DevOps: the full course

For the video [Networking for DevOps full course for beginners: IP, ports, localhost, DNS, subnets, NAT](https://youtu.be/cHJiCs6fsIk) (1:27:05), part of **Networking for DevOps** ([playlist](https://www.youtube.com/playlist?list=PLfyzWHQlptGY)).

The six Networking for DevOps lessons in one video, in order, with new cards between them. Every lesson runs for real in throwaway Docker containers on one laptop (a Mac with Docker Desktop, Docker 29), with the classic errors made and fixed live, and Mac, Windows and Linux covered in every lesson. Each lesson was made as its own video, so "this video" means that lesson and "video one" means lesson 1. Each lesson's commands and outputs are in its folder below.

## The six lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. IP addresses | [1:44](https://youtu.be/cHJiCs6fsIk?t=104) | what an IP address is, three containers and their addresses, reading `/16`, neighbours talking by address, private ranges, the gateway, private vs public, IPv4 and IPv6 | [`networking-ip/`](../networking-ip/) |
| 2. Ports | [12:10](https://youtu.be/cHJiCs6fsIk?t=730) | what a port is, three web servers all on port 80 inside, why the laptop needs different ports, port already in use, connection refused, well-known ports, TCP and UDP | [`networking-port/`](../networking-port/) |
| 3. localhost vs 0.0.0.0 | [23:50](https://youtu.be/cHJiCs6fsIk?t=1430) | an app on 127.0.0.1 that works inside the container and fails from the laptop, each container's own localhost, the fix with 0.0.0.0, and localhost's two addresses | [`networking-localhost/`](../networking-localhost/) |
| 4. DNS | [37:02](https://youtu.be/cHJiCs6fsIk?t=2222) | nslookup, Docker's DNS at 127.0.0.11, names outside Docker, a typo and "bad address", the hosts file and why it wins, your laptop's hosts file, TTL | [`networking-dns/`](../networking-dns/) |
| 5. Subnets | [51:47](https://youtu.be/cHJiCs6fsIk?t=3107) | an address as 32 bits, a /24 and a /16 network, how many addresses each has, two networks that can't talk, "Pool overlaps", subnet mask vs CIDR, 0.0.0.0/0 | [`networking-subnet/`](../networking-subnet/) |
| 6. NAT and port forwarding | [1:06:35](https://youtu.be/cHJiCs6fsIk?t=3995) | a home network, a router and an internet built in Docker, why the reply never comes back, turning on NAT, port forwarding and `-p`, a firewall: dropped vs refused | [`networking-nat/`](../networking-nat/) |

The course ends at [1:26:08](https://youtu.be/cHJiCs6fsIk?t=5168) with a recap card. All 106 chapters are on YouTube, so you can jump straight to an error.

## The mistakes, with their times

- Lesson 1: the docker inspect line that fails at [4:35](https://youtu.be/cHJiCs6fsIk?t=275).
- Lesson 2: port is already allocated at [12:22](https://youtu.be/cHJiCs6fsIk?t=742) and its fix at [17:43](https://youtu.be/cHJiCs6fsIk?t=1063), connection refused at [18:45](https://youtu.be/cHJiCs6fsIk?t=1125).
- Lesson 3: works inside, fails from the laptop at [27:41](https://youtu.be/cHJiCs6fsIk?t=1661), and why at [29:02](https://youtu.be/cHJiCs6fsIk?t=1742).
- Lesson 4: a typo and "bad address" at [44:02](https://youtu.be/cHJiCs6fsIk?t=2642).
- Lesson 5: two networks that can't talk at [59:18](https://youtu.be/cHJiCs6fsIk?t=3558), Pool overlaps at [1:01:12](https://youtu.be/cHJiCs6fsIk?t=3672).
- Lesson 6: the reply that never comes back at [1:16:03](https://youtu.be/cHJiCs6fsIk?t=4563), the internet can't reach your container at [1:19:01](https://youtu.be/cHJiCs6fsIk?t=4741), timed out or refused at [1:23:19](https://youtu.be/cHJiCs6fsIk?t=4999).

## Between lessons

- You need Docker: Docker Desktop on a Mac or Windows, or Docker on Linux. Each lesson starts its own containers and removes them at the end, in its "Clean up" chapter.
- Each lesson's own video and lab folder has every command, including the long ones the lessons point to.
- Lesson 6 reuses lesson 5's `10.20` and `10.30` ranges, which lesson 5's clean up already removed. Skipped that clean up? Run it first.

## More

The Docker networking lessons: [`docker-networking/`](../docker-networking/) and [`docker-compose-network/`](../docker-compose-network/).
