# 03 — Docker Networks

## What Is Docker Networking?

Docker networking allows containers to communicate with:
- Other containers
- The host machine
- External networks

Containers use isolated network namespaces.

## Basic Terms

| Term | Meaning |
|---|---|
| Network namespace | Isolates a container's network interfaces and routes |
| IP address | Address assigned to a container on a network |
| Bridge | Virtual network switch connecting containers |
| DNS | Resolves container or service names to IP addresses |
| Port mapping | Makes a container port accessible through a host port |

## Docker Network Drivers

| Driver | Use |
|---|---|
| `bridge` | Connect containers on the same Docker host |
| `host` | Container shares the host's network namespace |
| `none` | No normal network connectivity |
| `overlay` | Connect containers across multiple Docker hosts |
| `macvlan` | Gives a container its own MAC address on a network |
| `ipvlan` | Connects containers using IP-based network configuration |

## Default Bridge vs User-Defined Bridge

**Default bridge**
- Created automatically by Docker
- Containers generally use IP addresses for communication

**User-defined bridge**
- Created manually or by Compose
- Supports automatic DNS resolution by container/service name
- Provides better network isolation

Our manual lab used `mynetwork`. Our Compose lab used `docker-nginx_mynetwork`.

## Container Ports

Port mapping format:

```yaml
ports:
  - "8080:80"
```

- `8080` = host port
- `80` = container port

This makes the container's port 80 accessible through host port 8080.

Containers on the same Docker network can communicate directly using container/service names and listening ports. Host port publishing is not required for that communication.

## Useful Commands

```bash
docker network ls
docker network inspect NETWORK_NAME
docker network create NETWORK_NAME
docker network connect NETWORK_NAME CONTAINER_NAME
docker network disconnect NETWORK_NAME CONTAINER_NAME
docker network rm NETWORK_NAME
```

## Practical Learning

In our labs, we:
- Created a user-defined bridge network
- Connected two containers
- Tested communication using ping
- Verified DNS using container names
- Inspected container IP addresses and network details
- Recreated the setup using Docker Compose

## Important

Do not publish every container port to the host unnecessarily. Publish only the ports that need to be accessed from outside the Docker network.