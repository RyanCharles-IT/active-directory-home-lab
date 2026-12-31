$root = "DC=corp,DC=local"
# Ask for the password so it's never saved in the script
$pw = Read-Host "Temp password" -AsSecureString

# Repeat for each person in the CSV
foreach ($u in Import-Csv C:\Lab\users.csv) {
  # Build the username: Jane Doe = jdoe
  $sam = ($u.FirstName.Substring(0,1) + $u.LastName).ToLower()

  # Skip users who already exist
  if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
    Write-Host "$sam exists, skipping"; continue
  }

  # Account settings; Path picks the department OU
  $new = @{
    Name                  = "$($u.FirstName) $($u.LastName)"
    GivenName             = $u.FirstName
    Surname               = $u.LastName
    SamAccountName        = $sam
    UserPrincipalName     = "$sam@corp.local"
    Department            = $u.Department
    Path                  = "OU=$($u.Department),OU=Users,OU=Corp,$root"
    AccountPassword       = $pw
    Enabled               = $true
    ChangePasswordAtLogon = $true
  }

  # Create the user and add them to their group
  New-ADUser @new
  Add-ADGroupMember "GG_$($u.Department)" -Members $sam
  Write-Host "Created $sam"
}
