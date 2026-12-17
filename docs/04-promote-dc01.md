# Step 4: Install AD DS and Promote DC01

## Goal
Install Active Directory Domain Services and promote DC01 to the first domain controller of a new forest, with DNS.

## Domain design
| Setting | Value |
|---|---|
| Forest / domain | corp.local |
| NetBIOS name | CORP |
| Domain controller | DC01 (10.10.10.10) |
| Functional level | Windows2016Domain (highest available on Server 2022) |
| DNS | AD-integrated, installed on DC01 |
| Forwarder | 8.8.8.8 |

**Why DNS is installed with AD:** clients find domain controllers through DNS SRV records. Without DNS, computers can't join the domain, users can't authenticate with Kerberos and Group Policy can't be applied.

## Commands
```powershell
# Install the AD DS role and management tools
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

# Create a new forest and promote DC01 (prompts for the DSRM password, then reboots)
Install-ADDSForest -DomainName "corp.local" -DomainNetbiosName "CORP" -InstallDns

# Forward external DNS queries so the lab can resolve internet names
Add-DnsServerForwarder -IPAddress 8.8.8.8
```

![AD DS installed](images/04a-adds-installed.png)

After the reboot, the sign-in screen shows the CORP domain:

![Domain login](images/04b-domain-login.png)

## Verification
```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-Service ADWS, DNS, Netlogon, KDC | Select-Object Name, Status
Resolve-DnsName corp.local
Get-DnsServerForwarder
Resolve-DnsName google.com -Type A
```

![Get-ADDomain](images/04c-get-addomain.png)

![AD services running](images/04d-services.png)

![corp.local resolves to DC01](images/04e-dns-resolve.png)

![DNS forwarder](images/04f-dns-forwarder.png)

![Internet name resolution](images/04g-internet-dns.png)

With the forwarder in place, `ping google.com` now works. It failed in step 3 because DC01 wasn't a DNS server yet.

## GUI verification
Server Manager shows the AD DS and DNS roles as healthy:

![Server Manager](images/04h-server-manager.png)

DC01 appears in the Domain Controllers OU as a Global Catalog server in Default-First-Site-Name:

![ADUC](images/04i-aduc.png)

The corp.local zone with the SRV records AD uses to locate domain controllers:

![DNS Manager](images/04j-dns-manager.png)

## Troubleshooting notes
- **Multi-command paste hid output:** pasting three commands at once displayed only the first command's table. PowerShell formats mixed output using the first object's properties. Running each command separately showed all results.
- **Forwarder already configured:** re-running `Add-DnsServerForwarder` returned an error because 8.8.8.8 was already set. Confirmed the configuration with `Get-DnsServerForwarder`.