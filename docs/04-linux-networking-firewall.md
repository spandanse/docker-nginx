````
# Linux Networking and Firewall

## 1. Network Interfaces

A network interface connects a machine to a network.

```bash
ip -br addr
ip link
````

Key observations:

- `lo`: Loopback interface used for local communication.
- `wlp2s0`: Wi-Fi interface.
- `enp1s0`: Ethernet interface.
- `docker0` and `br-*`: Docker bridge interfaces.
- `veth*`: Virtual interfaces connecting container network namespaces to bridges.

## **2. IP Address and Subnet**

An IP address identifies a device on a network.

Example from the host:

```
192.168.13.149/24
```

- IP address: `192.168.13.149`
- Subnet: `192.168.13.0/24`
- Subnet mask: `255.255.255.0`
- `/24` means the first 24 bits identify the network.

Docker example:

```
172.24.0.0/16
```

A `/16` network uses `255.255.0.0` as its subnet mask.

## **3. Routing and Gateway**

A routing table determines where network traffic should go.

```
ip route
```

Check the route to a destination:

```
ip route get 8.8.8.8
```

Default gateway: The router used to reach destinations outside the local network.

Host gateway observed:

```
192.168.13.1
```

Test gateway connectivity:

```
ping -c 4 192.168.13.1
```

## **4. ARP and Neighbour Table**

ARP helps identify the MAC address associated with an IPv4 address on the local network.

View the neighbour table:

```
ip neigh
```

This displays discovered IP-to-MAC address mappings and their states.

## **5. Docker Networking on the Host**

Docker creates virtual network interfaces and bridges to connect containers.

Useful commands:

```
docker network ls
docker network inspect <network_name>
ip -br addr
ip route
```

Important components:

- **Bridge:** Connects containers on the same Docker network.
- **veth pair:** Connects a container's network namespace to a host-side bridge.
- **Network namespace:** Provides containers with isolated network interfaces and routing tables.

## **6. Linux Firewall**

A firewall controls which network traffic is allowed or blocked.

### **UFW**

UFW is a frontend for managing firewall rules.

Check its status:

```
sudo ufw status verbose
```

Observed result:

```
Status: inactive
```

This means UFW was inactive during inspection. It does not mean that no firewall rules exist.

### **nftables**

`nftables` is the Linux firewall framework.

Inspect the ruleset:

```
sudo nft list ruleset
```

Docker may manage firewall rules through iptables-compatible rules using the nftables backend.

Important Docker-related chains include:

- `DOCKER`
- `DOCKER-FORWARD`
- `DOCKER-USER`

Avoid manually modifying Docker-managed firewall rules.

## **7. How Docker Uses Firewall Rules**

Docker manages network traffic between the host and containers.

Important concepts:

- **DNAT:** Redirects incoming traffic to a container's IP address.
- **Masquerading (SNAT):** Allows container traffic to communicate outside its Docker network using the host's address.
- **Forwarding:** Allows traffic to pass between network interfaces.
- **DOCKER-USER:** A chain intended for user-defined firewall rules that are evaluated before Docker's forwarding rules.

Docker may create firewall rules even when UFW is inactive.

## **8. Useful Troubleshooting Commands**

```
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

**Safety note:** Do not flush firewall rules or modify Docker-managed chains while other Docker projects are running.

```
```
