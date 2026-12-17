# Active Directory Home Lab

A Windows Server 2022 Active Directory environment built on Hyper-V to practice domain administration, Group Policy and PowerShell automation.

## Lab environment
| Component | Details |
|---|---|
| Host | ASUS Zenbook S14, 32 GB RAM, Windows 11 Pro |
| Hypervisor | Hyper-V |
| Virtual switch | NATSwitch (Internal + NAT) |
| Lab network | 10.10.10.0/24 (gateway 10.10.10.1) |
| Domain controller | DC01, Windows Server 2022 (10.10.10.10) |
| Domain | corp.local |

## What I built
- [x] Created an isolated Internal virtual switch with NAT ([docs](docs/01-virtual-switch.md))
- [x] Created the DC01 virtual machine
- [x] Configured a static IP and DNS on DC01
- [x] Installed AD DS and promoted DC01 to a domain controller
- [ ] Created an OU structure for users, computers and groups
- [ ] Joined a Windows 11 client to the domain
- [ ] Created and applied Group Policy Objects
- [ ] Automated user creation with PowerShell

## Skills practiced
Hyper-V · Networking (NAT, static IPs) · Active Directory · DNS · Group Policy · PowerShell

## What I learned
Each step's doc includes troubleshooting notes on problems I hit and how I fixed them.
