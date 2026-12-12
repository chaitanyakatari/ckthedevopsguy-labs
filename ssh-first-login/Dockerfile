# Practice SSH server: Debian + OpenSSH. User ck, password practice.
FROM debian:stable-slim
RUN apt-get update && apt-get install -y openssh-server rsync python3
RUN useradd -m -s /bin/bash ck && echo "ck:practice" | chpasswd
RUN rm /etc/ssh/ssh_host_* && mkdir -p /run/sshd
RUN echo "PrintLastLog no" > /etc/ssh/sshd_config.d/short.conf
CMD ["sh", "-c", "ssh-keygen -A && exec /usr/sbin/sshd -D -e"]
