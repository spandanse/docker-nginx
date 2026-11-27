# Docker Container Networking — Lab Record

## Objective

Create two Docker containers and establish communication between them
using a custom Docker bridge network.

## Environment

- Docker Engine: 29.7.2
- Docker Compose: 5.5.0
- Git: 2.43.0
- Base image: alpine:3.22

---

## Step 1: Create Containers

### Command

```bash
docker run -dit --name cont1 alpine:3.22 sh
```

### Output

```text
b3228a8f7ecf786e72042223d554c4392f4df0f9a34f3e4ff050e3906472d6ca
```

### Command

```bash
docker run -dit --name cont2 alpine:3.22 sh
```

### Output

```text
26365b6c7764eba983ad04f97c2fa46c128c4899e8ef3a6fdcabc64da1c450a9
```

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

---

## Step 3: Connect Containers to the Network

### Command

```bash
docker network connect mynetwork cont1
```

### Output

```text
(No output is normally returned when successful)
```

### Command

```bash
docker network connect mynetwork cont2
```

### Output

```text
(No output is normally returned when successful)
```

---

## Step 4: Install Ping

### Command

```bash
docker exec cont1 apk add --no-cache iputils
```

### Output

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

### Command

```bash
docker exec cont2 apk add --no-cache iputils
```

### Output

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

---

## Step 5: Test Communication

### From cont1 to cont2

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

### From cont2 to cont1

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

---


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
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes

Warning: Permanently added 'cont2' (ED25519) to the list of known hosts.
```

The initial password authentication attempts failed because the SSH
server configuration did not permit the attempted root login.

### Final Result

Successfully connected from `cont1` to `cont2` using SSH after configuring
root password authentication and restarting the SSH server.

## SSH Concepts Learned

- SSH client and SSH server
- `sshd` service
- TCP communication using port 22
- SSH host-key verification
- Password authentication
- SSH server configuration
- Difference between ICMP ping and SSH
- Container-to-container communication using Docker DNS

## Security Note

Root password authentication was enabled only for this isolated learning
exercise. In production environments, avoid direct root login and prefer
a dedicated user with SSH key-based authentication.


## Observations

- Both containers were connected to the same user-defined bridge network.
- Containers could communicate using their container names.
- Docker's embedded DNS resolved the container names.
- Ping tests succeeded with 0% packet loss.
- SSH communication was successfully established from cont1 to cont2.
- Both ICMP (ping) and TCP-based SSH communication were tested.

## Theory

A user-defined bridge network allows containers on the same network to
communicate with each other.

Docker provides automatic DNS resolution for container names on
user-defined networks.

Ping uses ICMP to test network-level reachability. Successful ping
does not necessarily mean that an application service is running.

## Conclusion

Successfully created two Docker containers, connected them to a custom
bridge network, and verified bidirectional communication using ping.

Also configured an SSH server in cont2 and established an SSH connection
from cont1 using Docker's container-name DNS resolution.
