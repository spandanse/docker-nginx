# 01 — Docker Container Networking Lab

## Objective
Create two containers, connect them through a user-defined bridge network, test communication, SSH between them, and share files using bind mounts.

## 1. Create the Network

```bash
docker network create mynetwork
docker network ls
docker network inspect mynetwork
```

- Network name: `mynetwork`
- Driver: `bridge`

## 2. Create the Containers

We used Alpine Linux containers named `cont1` and `cont2`.

```bash
docker run -dit --name cont1 --network mynetwork alpine
docker run -dit --name cont2 --network mynetwork alpine
```

Check the running containers:

```bash
docker ps
```

## 3. Install Tools

Install ping and SSH tools inside both containers:

```bash
docker exec cont1 apk add --no-cache iputils openssh
docker exec cont2 apk add --no-cache iputils openssh
```

## 4. Test Container Communication

From `cont1`:

```bash
docker exec cont1 ping cont2
```

From `cont2`:

```bash
docker exec cont2 ping cont1
```

**Result:** Both containers communicated successfully. Container names were resolved through Docker's DNS.

## 5. Configure and Test SSH

We configured SSH inside the containers and set the root password.

Connect from `cont1` to `cont2`:

```bash
docker exec -it cont1 ssh root@cont2
```

After connecting, we ran:

```bash
hostname
exit
```

**Result:** SSH connection between the containers worked.

> Root login and password authentication were used only for this learning lab. This is not a production configuration.

## 6. Test Bind Mounts

Two directories were created on the host:

```text
bind-mounts/
├── vol1/
└── vol2/
```

They were mounted into both containers:

```bash
-v ./bind-mounts/vol1:/data/vol1
-v ./bind-mounts/vol2:/data/vol2
```

Inside `cont1`, we created a file:

```bash
echo "Created by cont1" > /data/vol1/from-cont1.txt
```

Inside `cont2`, we created another file:

```bash
echo "Created by cont2" > /data/vol2/from-cont2.txt
```

We then read the files from the other container and checked them on the host.

**Result:** Files created inside containers were visible on the host and accessible from the other container through the shared bind mounts.

## Key Concepts

- **Bridge network:** Connects containers on the same Docker host.
- **DNS:** Allows containers to communicate using names.
- **Bind mount:** Shares a host directory with a container.

## Cleanup

```bash
docker rm -f cont1 cont2
docker network rm mynetwork
```

This cleanup applies only to the containers and network created for this manual lab.