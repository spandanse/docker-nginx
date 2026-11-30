
# Docker Container Networking — Lab Record

## Objective

Create two Docker containers and establish communication between them
using a custom Docker bridge network.

The lab also covers SSH communication between containers and shared
host directories using Docker bind mounts.

## Environment

- Docker Engine: 29.7.2
- Docker Compose: 5.5.0
- Git: 2.43.0
- Base image: alpine:3.22
- Host OS: Linux

---

## Step 1: Create Containers

### Create cont1

#### Command

```bash
docker run -dit --name cont1 alpine:3.22 sh
```

#### Output

```text
b3228a8f7ecf786e72042223d554c4392f4df0f9a34f3e4ff050e3906472d6ca
```

### Create cont2

#### Command

```bash
docker run -dit --name cont2 alpine:3.22 sh
```

#### Output

```text
26365b6c7764eba983ad04f97c2fa46c128c4899e8ef3a6fdcabc64da1c450a9
```

### Concepts Learned

- `docker run` creates and starts a container.
- `-d` runs the container in detached mode.
- `-i` keeps standard input open.
- `-t` allocates a pseudo-terminal.
- `sh` runs a shell inside the Alpine container.

---

## Step 2: Create a Custom Network

### Command

```bash
docker network create mynetwork
```

### Output

```text
cca469dec8d970a04f0c0d994c9946128be00001623a6fdbed9183b38d346baa
```

### Concepts Learned

- Docker networks allow containers to communicate.
- A user-defined bridge network provides container-name DNS resolution.
- Containers on the same user-defined bridge network can communicate
  with each other.

---

## Step 3: Connect Containers to the Network

### Connect cont1

#### Command

```bash
docker network connect mynetwork cont1
```

#### Output

No output was returned. The command completed successfully.

### Connect cont2

#### Command

```bash
docker network connect mynetwork cont2
```

#### Output

No output was returned. The command completed successfully.

### Concepts Learned

- `docker network connect` attaches an existing container to a network.
- Containers can be connected to user-defined networks after creation.

---

## Step 4: Install Ping

The Alpine image does not include the full ping utility by default.
The `iputils` package was installed in both containers.

### Install in cont1

#### Command

```bash
docker exec cont1 apk add --no-cache iputils
```

#### Output

```text
fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/main/x86_64/APKINDEX.tar.gz
fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/community/x86_64/APKINDEX.tar.gz
(1/6) Installing libcap2 (2.78-r0)
(2/6) Installing iputils-arping (20240905-r0)
(3/6) Installing iputils-clockdiff (20240905-r0)
(4/6) Installing iputils-ping (20240905-r0)
(5/6) Installing iputils-tracepath (20240905-r0)
(6/6) Installing iputils (20240905-r0)
Executing busybox-1.37.0-r20.trigger
OK: 8 MiB in 22 packages
```

### Install in cont2

#### Command

```bash
docker exec cont2 apk add --no-cache iputils
```

#### Output

```text
fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/main/x86_64/APKINDEX.tar.gz
fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/community/x86_64/APKINDEX.tar.gz
(1/6) Installing libcap2 (2.78-r0)
(2/6) Installing iputils-arping (20240905-r0)
(3/6) Installing iputils-clockdiff (20240905-r0)
(4/6) Installing iputils-ping (20240905-r0)
(5/6) Installing iputils-tracepath (20240905-r0)
(6/6) Installing iputils (20240905-r0)
Executing busybox-1.37.0-r20.trigger
OK: 8 MiB in 22 packages
```

### Concepts Learned

- `docker exec` runs a command inside a running container.
- `apk` is Alpine Linux's package manager.
- `--no-cache` avoids retaining the package index cache.

---

## Step 5: Test Communication

### Test from cont1 to cont2

#### Command

```bash
docker exec cont1 ping -c 4 cont2
```

#### Output

```text
PING cont2 (172.26.0.3) 56(84) bytes of data.
64 bytes from cont2.mynetwork (172.26.0.3): icmp_seq=1 ttl=64 time=0.101 ms
64 bytes from cont2.mynetwork (172.26.0.3): icmp_seq=2 ttl=64 time=0.135 ms
64 bytes from cont2.mynetwork (172.26.0.3): icmp_seq=3 ttl=64 time=0.124 ms
64 bytes from cont2.mynetwork (172.26.0.3): icmp_seq=4 ttl=64 time=0.120 ms

--- cont2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3056ms
rtt min/avg/max/mdev = 0.101/0.120/0.135/0.012 ms
```

### Test from cont2 to cont1

#### Command

```bash
docker exec cont2 ping -c 3 cont1
```

#### Output

```text
PING cont1 (172.26.0.2) 56(84) bytes of data.
64 bytes from cont1.mynetwork (172.26.0.2): icmp_seq=1 ttl=64 time=0.036 ms
64 bytes from cont1.mynetwork (172.26.0.2): icmp_seq=2 ttl=64 time=0.091 ms
64 bytes from cont1.mynetwork (172.26.0.2): icmp_seq=3 ttl=64 time=0.136 ms

--- cont1 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2026ms
rtt min/avg/max/mdev = 0.036/0.087/0.136/0.040 ms
```

### Result

Both containers successfully communicated with each other using their
container names.

Both ping tests completed with 0% packet loss.

### Concepts Learned

- Ping uses ICMP to test network-level reachability.
- Docker's embedded DNS resolved the container names.
- Container IP addresses can be used for communication, but container
  names are more convenient on user-defined networks.

---

## Step 6: Configure SSH Between Containers

### Objective

Establish an SSH connection from `cont1` to `cont2` using the custom
Docker bridge network.

### Install OpenSSH in cont2

#### Command

```bash
docker exec cont2 apk add --no-cache openssh
```

### Generate SSH Host Keys

#### Command

```bash
docker exec cont2 ssh-keygen -A
```

### Set Root Password

#### Command

```bash
docker exec -it cont2 passwd
```

A temporary password was configured for the root user in `cont2`.

### Configure SSH Server

Root password authentication was enabled for this isolated lab.

#### Configuration

```text
PermitRootLogin yes
PasswordAuthentication yes
```

### Start SSH Server

#### Command

```bash
docker exec cont2 /usr/sbin/sshd
```

### Install SSH Client in cont1

#### Command

```bash
docker exec cont1 apk add --no-cache openssh-client
```

### Connect from cont1 to cont2

#### Command

```bash
docker exec -it cont1 ssh root@cont2
```

### Initial Connection Output

```text
The authenticity of host 'cont2 (172.26.0.3)' can't be established.
ED25519 key fingerprint is SHA256:oaSg8OchM6uOxldP3hRYNnfqaQKxbvQDkEUQoFpsdss.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes

Warning: Permanently added 'cont2' (ED25519) to the list of known hosts.
```

The initial password authentication attempts failed. The SSH server
configuration was then updated to permit root password authentication
for this isolated lab.

### Final Result

Successfully connected from `cont1` to `cont2` using SSH after configuring
root password authentication and restarting the SSH server.

### SSH Concepts Learned

- SSH client and SSH server
- `sshd` service
- TCP communication using port 22
- SSH host-key verification
- Password authentication
- SSH server configuration
- Difference between ICMP ping and SSH
- Container-to-container communication using Docker DNS

### Security Note

Root password authentication was enabled only for this isolated learning
exercise.

In production environments, avoid direct root login and prefer a
dedicated user with SSH key-based authentication.

---

## Step 7: Bind Mounts and Cross-Container File Access

### Objective

Create two host directories and mount them into both containers.

- `vol1` is the primary volume for `cont1`.
- `vol2` is the primary volume for `cont2`.
- Both containers can access each other's directories.

### Create Host Directories

#### Command

```bash
mkdir -p bind-mounts/vol1 bind-mounts/vol2
```

The directories are stored inside the project directory on the host.

### Recreate Containers with Bind Mounts

Docker bind mounts are configured when a container is created.
The existing containers were removed and recreated with the required
mount configuration.

#### Recreate cont1

```bash
docker run -dit \
  --name cont1 \
  --network mynetwork \
  --mount type=bind,source="$(pwd)/bind-mounts/vol1",target=/data/vol1 \
  --mount type=bind,source="$(pwd)/bind-mounts/vol2",target=/data/vol2 \
  alpine:3.22 sh
```

#### Recreate cont2

```bash
docker run -dit \
  --name cont2 \
  --network mynetwork \
  --mount type=bind,source="$(pwd)/bind-mounts/vol2",target=/data/vol2 \
  --mount type=bind,source="$(pwd)/bind-mounts/vol1",target=/data/vol1 \
  alpine:3.22 sh
```

The custom network `mynetwork` was preserved.

The host directories were not deleted.

### Mount Mapping

| Host Directory | cont1 Path | cont2 Path |
|---|---|---|
| `bind-mounts/vol1` | `/data/vol1` | `/data/vol1` |
| `bind-mounts/vol2` | `/data/vol2` | `/data/vol2` |

Both containers have read-write access to both bind mounts.

### Verify Mounts

#### Commands

```bash
docker inspect cont1 --format '{{json .Mounts}}'
docker inspect cont2 --format '{{json .Mounts}}'
```

Both containers showed the expected bind mounts with read-write access.

### Test Access to vol1

#### Create a file from cont1

```bash
docker exec cont1 sh -c 'echo "Created by cont1" > /data/vol1/from-cont1.txt'
```

#### Read the file from cont2

```bash
docker exec cont2 cat /data/vol1/from-cont1.txt
```

#### Output

```text
Created by cont1
```

### Test Access to vol2

#### Create a file from cont2

```bash
docker exec cont2 sh -c 'echo "Created by cont2" > /data/vol2/from-cont2.txt'
```

#### Read the file from cont1

```bash
docker exec cont1 cat /data/vol2/from-cont2.txt
```

#### Output

```text
Created by cont2
```

### Verify Files on the Host

#### Commands

```bash
cat bind-mounts/vol1/from-cont1.txt
cat bind-mounts/vol2/from-cont2.txt
```

The files were accessible directly from the host filesystem.

### Concepts Learned

- Docker bind mounts
- Host filesystem and container filesystem mapping
- Shared host directories between containers
- Read-write mount access
- Container data persistence
- Difference between bind mounts and named volumes

### Security and Permissions Note

Bind mounts expose host directories to containers.

Container processes can modify host files when the mount is read-write
and their Linux permissions allow it.

Container root may create root-owned files on the host. Application
users and appropriate file permissions should be configured carefully.

---

## Observations

- Both containers were connected to the same user-defined bridge network.
- Containers could communicate using their container names.
- Docker's embedded DNS resolved the container names.
- Ping tests succeeded with 0% packet loss.
- SSH communication was successfully established from cont1 to cont2.
- Both ICMP (ping) and TCP-based SSH communication were tested.
- Host directories were bind-mounted into both containers.
- cont1 and cont2 successfully accessed each other's directories.
- Files created inside containers were visible on the host.
- Bind-mounted data remained outside the container writable layer.

---

## Theory

A user-defined bridge network allows containers on the same network to
communicate with each other.

Docker provides automatic DNS resolution for container names on
user-defined networks.

Ping uses ICMP to test network-level reachability. Successful ping
does not necessarily mean that an application service is running.

SSH uses TCP and provides an authenticated remote shell connection.

A bind mount maps a host directory into a container. The data is stored
on the host and can be shared between multiple containers.

---

## Conclusion

Successfully created two Docker containers, connected them to a custom
bridge network, and verified bidirectional communication using ping.

Also configured an SSH server in cont2 and established an SSH connection
from cont1 using Docker's container-name DNS resolution.

Finally, created host directories and mounted them into both containers
using bind mounts. Verified that each container could access files
created by the other container.

The containers were recreated during the bind-mount exercise. The
current containers have the required bind mounts and remain connected
to `mynetwork`.



## Docker Compose Lab

### Objective

Recreate the two-container networking and bind-mount lab using Docker Compose instead of manually creating containers and networks.

This demonstrates how Compose defines and manages multiple containers from a single YAML configuration.

### Project Files

- `Dockerfile` — builds the Alpine-based image with networking and SSH tools
- `compose.yaml` — defines the two services, their network, and bind mounts
- `bind-mounts/vol1/` — host directory mounted into both containers
- `bind-mounts/vol2/` — host directory mounted into both containers

### Starting the Lab

Build the image and start the containers:

```bash
docker compose up -d --build
```

Check the services:

```bash
docker compose ps
```

Compose created the following network:

```text
docker-nginx_mynetwork
```

The network uses the bridge driver.

### Container Networking

Test communication from `cont1` to `cont2`:

```bash
docker compose exec cont1 ping -c 4 cont2
```

Test communication from `cont2` to `cont1`:

```bash
docker compose exec cont2 ping -c 4 cont1
```

**Observed result:**

- Both containers successfully pinged each other
- Both tests reported 0% packet loss
- Container names were resolved to IP addresses through Docker's internal DNS

Inspect the network:

```bash
docker network inspect docker-nginx_mynetwork
```

Observed addresses during this test:

| Component | Address |
|---|---|
| Network subnet | `172.28.0.0/16` |
| Gateway | `172.28.0.1` |
| cont1 | `172.28.0.2` |
| cont2 | `172.28.0.3` |

These IP addresses are dynamically assigned and may change when containers are recreated. Service names should be used instead of hardcoding container IPs.

### SSH Between Containers

Set a root password inside `cont2`:

```bash
docker compose exec -it cont2 passwd
```

Connect from `cont1`:

```bash
docker compose exec -it cont1 ssh root@cont2
```

The SSH connection succeeded using the service name `cont2`.

This verifies application-level communication over SSH, in addition to the ICMP connectivity tested with ping.

**Security note:** Root password authentication is enabled only for this learning lab. It is not a recommended production configuration.

### Bind Mount Verification

Create a file from `cont1`:

```bash
docker compose exec cont1 sh -c 'echo "Created by cont1 through Compose" > /data/vol1/from-cont1.txt'
```

Read it from `cont2`:

```bash
docker compose exec cont2 cat /data/vol1/from-cont1.txt
```

Create a file from `cont2`:

```bash
docker compose exec cont2 sh -c 'echo "Created by cont2 through Compose" > /data/vol2/from-cont2.txt'
```

Read it from `cont1`:

```bash
docker compose exec cont1 cat /data/vol2/from-cont2.txt
```

Verify the files on the host:

```bash
cat bind-mounts/vol1/from-cont1.txt
cat bind-mounts/vol2/from-cont2.txt
```

**Observed result:**

- Each container could read files created by the other
- The files were visible in the corresponding host directories
- The data is stored on the host, not only in the container writable layer

### Important Concepts Learned

1. Docker Compose defines services and their configuration in YAML.
2. `docker compose up -d --build` builds images and starts services.
3. Compose creates and manages a project network.
4. Services on the same Compose network can communicate using service names.
5. Bind mounts connect host directories to paths inside containers.
6. Container recreation does not delete files stored in bind-mounted host directories.
7. Ping verifies network reachability, while SSH verifies a service-level connection.

### Stopping the Lab

Stop and remove the Compose containers and network:

```bash
docker compose down
```

Bind-mounted host files are preserved.

To start the lab again:

```bash
docker compose up -d
```