# Linux find and grep: practice files

For the video [Find files and text on Linux: find and grep for beginners](https://youtu.be/khdR2h1zA4k) (Linux command line, zero to hero, video 2). Before it: [Linux command line for beginners: your first 15 commands](https://youtu.be/EFhRZ_BSyfo).

Paste this into a Linux terminal (Ubuntu, WSL, Multipass or any Linux), then press Enter. It makes `~/lab` and moves you into it. If you still have `~/lab` from video 1, delete it first: `rm -r ~/lab`

```bash
mkdir -p ~/lab/notes/2026 ~/lab/photos ~/lab/shop ~/lab/old
cd ~/lab
printf 'buy milk\nlearn Linux\n' > todo.txt
printf 'eggs\nbread\ncoffee\n' > shopping.txt
printf 'gym on Monday\ndentist on Tuesday at 9am\npay the rent\n' > notes/2026/march.txt
touch photos/beach.jpg photos/cat.jpg
printf 'name=shop\nport=8080\n' > shop/config.txt
printf 'started on port 8080\nERROR could not connect to the database\nrequest done\n' > shop/app.log
printf 'name=shop\nport=8080\n' > old/config.txt
```

You get 14 lines from `find .`: photos (beach.jpg, cat.jpg), shopping.txt, todo.txt, old/config.txt, notes/2026/march.txt, shop/app.log and shop/config.txt.

Clean up when you are done:

```bash
cd ~
rm -r lab
```
