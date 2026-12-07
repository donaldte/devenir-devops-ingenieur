# Une machine du TP 10 : Ubuntu 24.04, un serveur SSH, Python (pour Ansible) et le compte deploy.
FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server python3 sudo \
 && useradd --create-home --shell /bin/bash deploy \
 && printf 'deploy ALL=(ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/deploy \
 && chmod 440 /etc/sudoers.d/deploy \
 && install -d -m 700 -o deploy -g deploy /home/deploy/.ssh \
 && install -d -m 755 /run/sshd \
 && rm -f /etc/ssh/ssh_host_*
COPY --chown=deploy:deploy --chmod=600 authorized_keys /home/deploy/.ssh/authorized_keys
COPY --chmod=644 sshd-tp10.conf /etc/ssh/sshd_config.d/tp10.conf
COPY --chmod=755 demarrer /usr/local/sbin/demarrer
EXPOSE 22
CMD ["/usr/local/sbin/demarrer"]
