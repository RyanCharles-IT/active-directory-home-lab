# Step 6: Join a Windows 11 Client to the Domain

## Goal

Build a Windows 11 VM, join it to `corp.local`, and confirm a domain user can sign in.

| Setting | Value |
|---|---|
| VM name | CLIENT01 |
| IP address | 10.10.10.20/24 |
| Gateway | 10.10.10.1 |
| DNS server | 10.10.10.10 (DC01) |
| OU | `OU=Computers,OU=Corp,DC=corp,DC=local` |

## 1. Build the VM

```powershell
New-Item -ItemType Directory -Force "C:\Hyper-V"
New-VM -Name CLIENT01 -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "C:\Hyper-V\CLIENT01.vhdx" -NewVHDSizeBytes 80GB -SwitchName NATSwitch
Set-VMProcessor CLIENT01 -Count 2
Set-VMKeyProtector CLIENT01 -NewLocalKeyProtector
Enable-VMTPM CLIENT01

$iso = "$HOME\Downloads\Client Windows 11.iso"
Add-VMDvdDrive CLIENT01 -Path $iso
Set-VMFirmware CLIENT01 -FirstBootDevice (Get-VMDvdDrive CLIENT01)
```

Windows 11 requires UEFI, Secure Boot and TPM 2.0. A Generation 2 VM provides the first two, and the virtual TPM covers the third.

![CLIENT01 VM settings](images/06-vm-settings.png)

## 2. Set a static IP and DNS

The lab has no DHCP server yet, so I set the network manually during Windows setup (Shift+F10):

```cmd
netsh interface ip set address "Ethernet" static 10.10.10.20 255.255.255.0 10.10.10.1
netsh interface ip set dns "Ethernet" static 10.10.10.10
```

DNS points to DC01 because domain clients use DNS to find a domain controller. A public DNS server has no records for `corp.local`.

![CLIENT01 network settings](images/06-client-network.png)

*Taken before the rename, so it shows the default Windows hostname.*

## 3. Rename the PC and test DNS

```powershell
Rename-Computer CLIENT01 -Restart
Resolve-DnsName _ldap._tcp.dc._msdcs.corp.local -Type SRV
```

The SRV record returned `dc01.corp.local` at 10.10.10.10, so the client could locate the domain controller.

![DNS SRV record test](images/06-dns-test.png)

## 4. Join the domain

```powershell
Add-Computer -DomainName corp.local -OUPath "OU=Computers,OU=Corp,DC=corp,DC=local" -Credential Administrator@corp.local -Restart
```

I placed the PC in my own Computers OU because GPOs can't be linked to the default Computers container.

![CLIENT01 in the Computers OU](images/06-aduc-client.png)

## 5. Sign in as a domain user

I reset a Sales user's password on DC01, then signed in to CLIENT01 with that account:

```powershell
Set-ADAccountPassword npatel -Reset -NewPassword (Read-Host "New password" -AsSecureString)
```

On CLIENT01:

```powershell
whoami
$env:LOGONSERVER
```

The results show `corp\npatel` was signed in by `\\DC01`.

![Domain user sign-in](images/06-domain-login.png)

## Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| `Add-VMDvdDrive` couldn't find the ISO | Wrong file path | Corrected the path, then reran the DVD drive and boot order commands |
| VM showed "No operating system was loaded" | Missed the "Press any key to boot" prompt | Restarted the VM and pressed a key right away |
| Setup showed "No Internet" | No DHCP server on the lab network | Set a static IP and DNS with `netsh` |

## What I learned

- AD clients find domain controllers through DNS SRV records, so DNS has to work before a join will.
- OUs control which GPOs apply, while security groups control access to resources.
- A distinguished name is an object's full path in AD, read from right to left.
