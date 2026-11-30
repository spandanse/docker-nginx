FROM alpine:3.22

RUN apk add --no-cache iputils openssh

RUN mkdir -p /run/sshd

RUN sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

CMD ["sh", "-c", "ssh-keygen -A && /usr/sbin/sshd && exec sleep infinity"]