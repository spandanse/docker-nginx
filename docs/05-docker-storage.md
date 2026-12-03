# 05 — Docker Storage: Volumes, Bind Mounts and tmpfs

## 1. Docker Storage Overview

Containers have a writable layer, but data stored only inside that layer can be lost when a container is removed.

Docker provides three main storage mount types:

| Type | Storage location | Persistence |
|---|---|---|
| Volume | Docker-managed storage | Persistent |
| Bind mount | Host filesystem | Persistent |
| tmpfs | Host memory (RAM) | Temporary |

### Main differences

- **Volume:** Managed by Docker and independent of container lifecycle.
- **Bind mount:** Connects a host file or directory to a container path.
- **tmpfs:** Stores temporary data in memory. Data is discarded when the container stops.

---

## 2. Named Volumes

### Theory

- Docker creates and manages volumes.
- Volumes exist independently of containers.
- They are useful for persistent application and database data.
- Named volumes have user-defined names. Anonymous volumes receive automatically generated names.
- On Linux, Docker's default local volume storage is under `/var/lib/docker/volumes/`. We manage volumes using Docker commands rather than modifying this directory directly.

### Practical Work

**Create a named volume:**

```bash
docker volume create nginx-data
```

**List and inspect volumes:**

```bash
docker volume ls
docker volume inspect nginx-data
```

**Mount the volume inside a container:**

```bash
docker run -it --name volume-test -v nginx-data:/data alpine sh
```

Inside the container:

```sh
echo "Hello from named volume" > /data/test.txt
cat /data/test.txt
exit
```

**Verify persistence after container removal:**

```bash
docker rm volume-test
docker run --rm -v nginx-data:/data alpine cat /data/test.txt
```

The data remained available after removing the container.

**Test read-only access:**

```bash
docker run --rm -v nginx-data:/data:ro alpine sh
```

Inside the container:

```sh
cat /data/test.txt
echo "Trying to write" > /data/new.txt
```

Reading was allowed, but writing was denied.

---

## 3. Bind Mounts

### Theory

- A bind mount connects a host directory or file to a path inside a container.
- Changes made on either side are reflected on the other side.
- Docker does not manage the host directory.
- Useful for development, configuration files and sharing host data with containers.
- Read-only bind mounts can prevent containers from modifying host files.

### Practical Work

We used a directory under the project:

```text
~/Documents/docker-nginx/bind-mounts/volume-lab
```

**Create a host-side file:**

```bash
mkdir -p bind-mounts/volume-lab
echo "Created on host" > bind-mounts/volume-lab/host.txt
```

**Mount the directory inside a container:**

```bash
docker run -it --name bind-mount-test \
  -v "$(pwd)/bind-mounts/volume-lab:/data" \
  alpine sh
```

Inside the container:

```sh
ls -l /data
cat /data/host.txt

echo "Created inside container" > /data/container.txt
cat /data/container.txt
exit
```

**Verify container-to-host sharing:**

```bash
ls -l bind-mounts/volume-lab
cat bind-mounts/volume-lab/container.txt
```

Both files were visible on the host.

**Test read-only access:**

```bash
docker run --rm \
  -v "$(pwd)/bind-mounts/volume-lab:/data:ro" \
  alpine sh
```

Inside the container:

```sh
cat /data/host.txt
echo "Trying to write" > /data/new.txt
```

Reading worked, but writing was denied.

---

## 4. tmpfs Mounts

### Theory

- tmpfs stores data in host memory rather than a persistent volume or host directory.
- Data is discarded when the container stops.
- Useful for temporary files, caches and sensitive temporary data.
- Not suitable for data that must survive container restarts.

### Practical Work

**Create a container with a tmpfs mount:**

```bash
docker run -d --name tmpfs-test \
  --tmpfs /data \
  alpine sleep infinity
```

**Create and read a temporary file:**

```bash
docker exec tmpfs-test sh -c \
  'echo "Temporary data" > /data/test.txt'

docker exec tmpfs-test cat /data/test.txt
```

**Inspect the mount:**

```bash
docker inspect tmpfs-test --format '{{json .Mounts}}'
```

The mount type was `tmpfs`.

**Verify temporary storage:**

```bash
docker stop tmpfs-test
docker start tmpfs-test
docker exec tmpfs-test ls -la /data
```

The previous file was gone after the container stopped.

**Remove the container:**

```bash
docker rm -f tmpfs-test
```

---

## 5. Docker Compose Named Volumes

### Theory

Docker Compose can automatically create and manage named volumes.

- Declare the volume under the top-level `volumes` section.
- Mount it inside a service using the service's `volumes` section.
- `docker compose down` preserves named volumes by default.
- `docker compose down -v` also removes Compose-managed volumes.

### Practical Work

We created `compose-volumes.yaml` with a named volume called `compose-data`, mounted inside the container at `/data`.

**Start the service:**

```bash
docker compose -f compose-volumes.yaml up -d
```

**Inspect the container mount:**

```bash
docker inspect volume-compose-test --format '{{json .Mounts}}'
```

Our output confirmed:

- Mount type: `volume`
- Volume name: `docker-nginx_compose-data`
- Container destination: `/data`
- Access mode: `rw`

**Create and read a file:**

```bash
docker exec volume-compose-test sh -c \
  'echo "Created using Docker Compose" > /data/compose.txt'

docker exec volume-compose-test cat /data/compose.txt
```

**Stop and remove the service:**

```bash
docker compose -f compose-volumes.yaml down
```

**Verify volume persistence:**

```bash
docker volume ls
docker volume inspect docker-nginx_compose-data
```

The named volume remained after `docker compose down`.

To remove Compose-managed volumes as well:

```bash
docker compose -f compose-volumes.yaml down -v
```

**Warning:** This removes the Compose-managed volume and its data.

---

## 6. Docker Compose Bind Mounts

### Theory

Compose can mount host directories into multiple containers.

This allows containers to share files without creating a Docker-managed volume.

### Practical Work

We used the existing `compose.yaml` configuration to mount `bind-mounts/vol1` and `bind-mounts/vol2` into both `cont1` and `cont2`.

**Start the services:**

```bash
docker compose up -d
```

**Check files created through the containers:**

```bash
cat bind-mounts/vol1/from-cont1.txt
cat bind-mounts/vol2/from-cont2.txt
```

Both files were available on the host, confirming that changes made through the containers were reflected in the bind-mounted directories.

**Stop the services:**

```bash
docker compose down
```

---

## 7. Read-Write and Read-Only Access

### Theory

Mounts are read-write (`rw`) by default.

- `rw`: Container can read and write through the mount.
- `ro` or `readonly`: Container can read but cannot write through the mount.
- Read-only mounts help protect host files and persistent data from accidental modification.

### Syntax

```bash
-v my-volume:/data       # Read-write (default)
-v my-volume:/data:ro    # Read-only
```

We tested read-only access with both named volumes and bind mounts.

---

## 8. Important Commands

### Volume Management

```bash
docker volume ls
docker volume create my-volume
docker volume inspect my-volume
docker volume rm my-volume
```

### Inspect Container Mounts

```bash
docker inspect <container-name> --format '{{json .Mounts}}'
```

### Docker Compose

```bash
docker compose -f compose-volumes.yaml up -d
docker compose -f compose-volumes.yaml down

docker compose up -d
docker compose down
```

---

## 9. Key Learnings

- Containers and persistent storage have separate lifecycles.
- Named volumes are managed by Docker.
- Bind mounts connect host directories with containers.
- tmpfs provides temporary memory-backed storage.
- `rw` is the default access mode; `ro` prevents writes through the mount.
- Compose preserves named volumes when using `down` by default.
- `down -v` also removes Compose-managed volumes.

---