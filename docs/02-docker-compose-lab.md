# 02 — Docker Compose Lab

## Objective
Recreate the networking and bind-mount lab using Docker Compose instead of manually creating containers.

## 1. Project Files

```text
docker-nginx/
├── Dockerfile
├── compose.yaml
├── bind-mounts/
│   ├── vol1/
│   └── vol2/
└── docs/
```

## 2. Dockerfile

We created a custom Alpine image with ping and SSH tools installed.

```dockerfile
FROM alpine:3.22

RUN apk add --no-cache iputils openssh

RUN mkdir -p /run/sshd

RUN sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

CMD ["sh", "-c", "ssh-keygen -A && /usr/sbin/sshd && exec sleep infinity"]
```

## 3. Docker Compose Configuration

We created two services, `cont1` and `cont2`.

Both services:
- Build from the same Dockerfile
- Join the same bridge network
- Mount the same host directories

The network is created automatically by Compose.

## 4. Start the Lab

```bash
docker compose up -d --build
docker compose ps
```

**Result:** Both containers started successfully.

Compose created the network:

```text
docker-nginx_mynetwork
```

Compose adds the project name as a prefix to the network name.

## 5. Inspect the Network

```bash
docker network ls
docker network inspect docker-nginx_mynetwork
```

Observed:
- Driver: `bridge`
- Subnet: `172.28.0.0/16`
- Gateway: `172.28.0.1`
- `cont1`: `172.28.0.2`
- `cont2`: `172.28.0.3`

Container IPs can change when containers are recreated. Use service names for communication.

## 6. Test Communication

```bash
docker compose exec cont1 ping cont2
docker compose exec cont2 ping cont1
```

**Result:** Both directions worked with 0% packet loss.

## 7. Test SSH

We set the root password inside `cont2`:

```bash
docker compose exec -it cont2 passwd
```

Then connected from `cont1`:

```bash
docker compose exec -it cont1 ssh root@cont2
```

We verified the connection using:

```bash
hostname
exit
```

**Result:** SSH worked between the Compose containers.

> SSH root/password authentication is for this lab only, not production.

## 8. Test Bind Mounts

From `cont1`:

```bash
docker compose exec cont1 sh
echo "Created by cont1 through Compose" > /data/vol1/from-cont1.txt
exit
```

From `cont2`:

```bash
docker compose exec cont2 cat /data/vol1/from-cont1.txt
```

From `cont2`, we also created:

```bash
docker compose exec cont2 sh
echo "Created by cont2 through Compose" > /data/vol2/from-cont2.txt
exit
```

We verified the files on the host:

```bash
cat bind-mounts/vol1/from-cont1.txt
cat bind-mounts/vol2/from-cont2.txt
```

**Result:** Container-created files were visible on the host and accessible from the other container.

## 9. Stop the Lab

```bash
docker compose down
```

This removes the Compose containers and network. Host files in `bind-mounts/` remain.

## Key Learning

Docker Compose defines and manages multiple containers and their shared network and volumes from one YAML file.