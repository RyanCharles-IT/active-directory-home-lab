# Step 1: Virtual Switch and NAT

## Goal
Create an isolated lab network for the domain. VMs can reach the internet, but the lab stays separate from my home network.

## Design
| Setting | Value |
|---|---|
| Switch name | NATSwitch |
| Switch type | Internal |
| Lab network | 10.10.10.0/24 |
| Host gateway IP | 10.10.10.1 |
| NAT rule | NATNetwork |

**Why Internal + NAT:** An External switch would put the lab VMs on my home network, and a domain controller running DNS there could interfere with other devices. An Internal switch keeps the lab isolated. NAT on the host gives the VMs outbound internet access for updates.

## Commands
```powershell
# Create an internal virtual switch (host and VMs only)
New-VMSwitch -Name "NATSwitch" -SwitchType Internal

# Assign the host's switch adapter an IP. It acts as the lab's default gateway
New-NetIPAddress -IPAddress 10.10.10.1 -PrefixLength 24 -InterfaceAlias "vEthernet (NATSwitch)"

# Translate lab traffic out through the host's internet connection
New-NetNat -Name "NATNetwork" -InternalIPInterfaceAddressPrefix 10.10.10.0/24
```

## Verification
```powershell
Get-VMSwitch -Name "NATSwitch" | Select-Object Name, SwitchType
Get-NetIPAddress -InterfaceAlias "vEthernet (NATSwitch)" -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength
Get-NetNat | Select-Object Name, InternalIPInterfaceAddressPrefix, Active
```

![Virtual switch](images/01a-vmswitch.png)
![Host gateway IP](images/01b-host-ip.png)
![NAT rule](images/01c-nat.png)
![Virtual Switch Manager](images/01d-switch-manager.png)

## Troubleshooting notes
- **Typo in a cmdlet name:** typed `Remove-NetNet` instead of `Remove-NetNat` while removing the old NAT rule. Using Tab completion prevents this.
- **Blank output column:** a misspelled property name in `Select-Object` returned an empty column instead of an error. Fixed by using the exact property name, `InternalIPInterfaceAddressPrefix`.
- **Management VLAN accidentally enabled:** the VLAN ID box got checked in Virtual Switch Manager, and applying it returned an error. Verified the switch state with `Get-VMNetworkAdapterVlan -ManagementOS` and confirmed the adapter was untagged.
