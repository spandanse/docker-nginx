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

## Observations

- Both containers were connected to the same user-defined bridge network.
- Containers could communicate using their container names.
- Docker's embedded DNS resolved the container names.
- Ping tests succeeded with 0% packet loss.

## Theory

A user-defined bridge network allows containers on the same network to
communicate with each other.

Docker provides automatic DNS resolution for container names on
user-defined networks.

Ping uses ICMP to test network-level reachability. Successful ping
does not necessarily mean that an application service is running.

## Conclusion

Successfully created two Docker containers, connected them to a custom
bridge network, and verified communication in both directions.
