# Step 5: OU Structure and Bulk User Creation

## Goal

Build a department-based OU structure in `corp.local`, create a security group for each department, and use PowerShell to create users from a CSV file.

## Design

```
corp.local
└── Corp
    ├── Computers
    ├── Groups
    │   ├── GG_IT
    │   ├── GG_HR
    │   └── GG_Sales
    └── Users
        ├── IT
        ├── HR
        └── Sales
```

- **Why a `Corp` OU:** the default `Users` and `Computers` folders are containers, not OUs, so Group Policy can't be linked to them.
- **Why department OUs:** each department can get its own Group Policy settings.
- **Why groups as well:** OUs decide which policies apply. Security groups decide what users can access. `GG` stands for Global Group.

## 1. Check the starting point

I confirmed the domain and listed the existing OUs before making changes.

```powershell
Get-ADDomain | Select-Object DNSRoot
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
```

![Domain and OUs before changes](images/05-01-before.png)

## 2. Create the OUs and groups

Script: [`New-LabOUs.ps1`](../scripts/New-LabOUs.ps1)

The script checks whether each OU and group exists before creating it, so it is safe to run more than once.

![OU script output](images/05-02-ou-script.png)

![OU tree and security groups](images/05-03-ou-tree.png)

## 3. Create users from a CSV

Script: [`New-LabUsers.ps1`](../scripts/New-LabUsers.ps1)

Data: [`users.csv`](../scripts/users.csv) (fictional users)

For each row in the CSV, the script:

1. Builds a username from the first initial and last name (Jane Doe becomes `jdoe`)
2. Skips the user if the account already exists
3. Creates the account in the matching department OU
4. Adds the user to the matching department group

The temporary password is entered at runtime with `Read-Host -AsSecureString`, so it is never stored in the script. Users must change it at first logon.

![User script output](images/05-04-user-script.png)

## 4. Verify

```powershell
Get-ADUser -Filter * -SearchBase "OU=Corp,DC=corp,DC=local" -Properties Department |
  Select-Object Name, SamAccountName, Department, Enabled
"IT","HR","Sales" | ForEach-Object { "GG_$_"; (Get-ADGroupMember "GG_$_").Name }
```

![Users and group membership](images/05-05-verify.png)

**Result:** 6 enabled users, with 2 in each department group.

## What I learned

- The difference between an OU and a default container
- When to use an OU and when to use a security group
- How to keep data (CSV) separate from code (script)
- How to write scripts that are safe to rerun
- How to handle passwords without saving them in a script

## Next step

Step 6: Join a Windows 11 client to the domain.
