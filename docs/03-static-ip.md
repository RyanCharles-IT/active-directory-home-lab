# Step 3: Rename DC01 and Configure a Static IP

## Goal
Give the server its permanent name and a static IP before promoting it to a domain controller.

## Configuration
| Setting | Value |
|---|---|
| Hostname | DC01 |
| IP address | 10.10.10.10/24 |
| Default gateway | 10.10.10.1 (Hyper-V host) |
| DNS server | 10.10.10.10 (itself) |

**Why rename first:** a DC's name is written into AD and DNS records during promotion, and renaming it later is complicated.

**Why a static IP:** every machine in the domain needs to find the DC at the same address. The Internal switch has no DHCP server, so DC01 started with only a self-assigned 169.254.x.x address.

**Why DNS points to itself:** DC01 becomes the domain's DNS server in step 4, and AD relies on DNS to work.

## Commands
```powershell
# Rename the server (reboots automatically)
Rename-Computer -NewName "DC01" -Restart

# Find the network adapter name
Get-NetAdapter

# Set the static IP and default gateway
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 10.10.10.10 -PrefixLength 24 -DefaultGateway 10.10.10.1

# Point DNS at itself
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 10.10.10.10
```

## Verification
```powershell
hostname
Get-NetIPConfiguration
ping 10.10.10.1
ping 8.8.8.8
```

![Hostname](images/03a-hostname.png)

![Static IP](images/03b-static-ip.png)

![Ping tests](images/03e-ping-tests.png)

`ping google.com` fails at this stage, which is expected. DC01 points to itself for DNS but isn't a DNS server until step 4.

## Troubleshooting notes
- **Parameter typo:** typed `-DefautGateway` instead of `-DefaultGateway`. PowerShell returned a parameter binding error naming the exact parameter it couldn't match. Tab completion prevents this.
- **Gateway not responding to ping:** `ping 10.10.10.1` from DC01 timed out, while `ping 8.8.8.8` succeeded, which showed routing and NAT were working. Windows 11 blocks inbound ICMP echo requests by default, so the host was ignoring pings sent directly to it. Created a scoped firewall rule on the host that allows ping only from the lab subnet:
  `New-NetFirewallRule -DisplayName "Allow ICMPv4 from AD Lab" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -RemoteAddress 10.10.10.0/24 -Action Allow`

![Ping blocked](images/03c-ping-blocked.png)

![Firewall rule](images/03d-firewall-rule.png)