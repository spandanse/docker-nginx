# 04 — Linux Networking and Firewall

## What Is Linux Networking?

Linux networking allows a machine to communicate with:
- Other devices on a local network
- The internet
- Docker containers
- Other networks through a gateway

Linux manages networking through interfaces, IP addresses, routing tables, and network namespaces.

## Network Interfaces

A network interface connects a machine to a network.

Useful commands:

```bash
ip -br addr
ip link
```

Key interfaces observed on our host:

| Interface | Purpose |
|---|---|
| `lo` | Loopback interface for local communication |
| `wlp2s0` | Wi-Fi interface |
| `enp1s0` | Ethernet interface |
| `docker0` | Default Docker bridge |
| `br-*` | Docker bridge interfaces |
| `veth*` | Virtual interfaces connecting containers to bridges |

## IP Address and Subnet

An IP address identifies a device on a network.

Example from our host:

```text
192.168.13.149/24
```

- IP address: `192.168.13.149`
- Subnet: `192.168.13.0/24`
- Subnet mask: `255.255.255.0`
- `/24` means the first 24 bits identify the network.

Docker example:

```text
172.24.0.0/16
```

A `/16` network uses `255.255.0.0` as its subnet mask.

## Routing and Gateway

A routing table determines where network traffic should go.

Useful commands:

```bash
ip route
ip route get 8.8.8.8
```

Default gateway: The router used to reach destinations outside the local network.

Our observed default gateway:

```text
192.168.13.1
```

Test gateway connectivity:

```bash
ping -c 4 192.168.13.1
```

## ARP and Neighbour Table

ARP (Address Resolution Protocol) helps identify the MAC address associated with an IPv4 address on the local network.

View the neighbour table:

```bash
ip neigh
```

It displays discovered IP-to-MAC address mappings and their states.

## Docker Networking on the Host

Docker creates virtual network interfaces and bridges to connect containers.

Important components:

| Component | Purpose |
|---|---|
| Bridge | Connects containers on the same Docker network |
| veth pair | Connects a container's network namespace to a host-side bridge |
| Network namespace | Provides isolated network interfaces and routing tables |

Useful commands:

```bash
docker network ls
docker network inspect <network_name>
ip -br addr
ip route
```

## Linux Firewall

A firewall controls which network traffic is allowed or blocked.

### UFW

UFW (Uncomplicated Firewall) is a frontend for managing firewall rules.

Check its status:

```bash
sudo ufw status verbose
```

Our observed result:

```text
Status: inactive
```

This means UFW was inactive during inspection. It does not mean that no firewall rules exist.

### nftables

`nftables` is the Linux firewall framework.

Inspect the ruleset:

```bash
sudo nft list ruleset
```

Docker may manage firewall rules through iptables-compatible rules using the nftables backend.

Important Docker-related chains include:

- `DOCKER`
- `DOCKER-FORWARD`
- `DOCKER-USER`

Avoid manually modifying Docker-managed firewall rules.

## How Docker Uses Firewall Rules

Docker manages network traffic between the host and containers.

Important concepts:

| Term | Meaning |
|---|---|
| DNAT | Redirects incoming traffic to a container's IP address |
| Masquerading (SNAT) | Allows container traffic to communicate outside its Docker network using the host's address |
| Forwarding | Allows traffic to pass between network interfaces |
| DOCKER-USER | Chain intended for user-defined firewall rules, evaluated before Docker's forwarding rules |

Docker may create firewall rules even when UFW is inactive.

## Useful Troubleshooting Commands

```bash
ip -br addr
ip route
ip route get 8.8.8.8
ip neigh
ping -c 4 192.168.13.1
ping -c 4 8.8.8.8
docker network ls
docker network inspect <network_name>
sudo ufw status verbose
sudo nft list ruleset
```

## Important

- UFW being inactive does not necessarily mean the system has no firewall rules.
- Docker manages its own network and firewall rules.
- Do not flush firewall rules or manually modify Docker-managed chains while other Docker projects are running.
