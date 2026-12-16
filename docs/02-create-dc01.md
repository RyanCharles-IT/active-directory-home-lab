# Step 2: Create the DC01 Virtual Machine

## Goal
Create the VM that will become the lab's first domain controller and install Windows Server 2022.

## VM specs
| Setting | Value |
|---|---|
| Name | DC01 |
| Generation | 2 (UEFI, Secure Boot) |
| Memory | 4 GB |
| Processors | 2 vCPU |
| Disk | 60 GB VHDX |
| Network | NATSwitch |
| OS | Windows Server 2022 Standard (Desktop Experience) |

**Why these specs:** 4 GB RAM and 2 vCPUs are enough for AD DS and DNS in a lab, and they leave room on my 32 GB host for a client VM and more servers. Generation 2 is the modern standard and supports Secure Boot.

## Build steps (Hyper-V Manager)
1. **New → Virtual Machine**
2. Named the VM **DC01**

![VM name](images/02a-vm-name.png)

3. Selected **Generation 2**

![Generation](images/02b-vm-generation.png)

4. Assigned **4096 MB** of memory
5. Connected it to **NATSwitch**

![Network](images/02c-vm-network.png)

6. Created a new **60 GB** virtual hard disk
7. Attached the Windows Server 2022 ISO as the install source
8. Reviewed the summary and clicked **Finish**

![Summary](images/02d-vm-summary.png)

9. Opened **Settings → Processor** and set **2** virtual processors

![Processor](images/02e-vm-processor.png)

## OS installation
1. Booted from the ISO (pressed a key at "Press any key to boot from CD or DVD")
2. Selected **Windows Server 2022 Standard (Desktop Experience)** to get the GUI
3. Chose **Custom install** on the new 60 GB disk
4. Set the local Administrator password

![OS edition](images/02f-os-edition.png)

![Server Manager](images/02g-server-manager.png)

## PowerShell equivalent
The same VM can be built from the host with PowerShell:
```powershell
New-VM -Name "DC01" -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "C:\HyperV\DC01\DC01.vhdx" -NewVHDSizeBytes 60GB -SwitchName "NATSwitch"
Set-VMProcessor -VMName "DC01" -Count 2
Add-VMDvdDrive -VMName "DC01" -Path "C:\ISOs\WindowsServer2022.iso"
Set-VMFirmware -VMName "DC01" -FirstBootDevice (Get-VMDvdDrive -VMName "DC01")
```

## Verification
```powershell
Get-VM -Name "DC01" | Select-Object Name, State, ProcessorCount, MemoryStartup, Generation
```

![Get-VM output](images/02h-get-vm.png)
