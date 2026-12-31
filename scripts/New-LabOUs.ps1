$root = "DC=corp,DC=local"

function New-LabOU ($Name, $Path) {
  $dn = "OU=$Name,$Path"
  if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'")) {
    New-ADOrganizationalUnit -Name $Name -Path $Path
    Write-Host "Created $dn"
  }
}

New-LabOU "Corp" $root
foreach ($ou in "Users","Computers","Groups") { New-LabOU $ou "OU=Corp,$root" }

foreach ($dept in "IT","HR","Sales") {
  New-LabOU $dept "OU=Users,OU=Corp,$root"
  if (-not (Get-ADGroup -Filter "Name -eq 'GG_$dept'")) {
    New-ADGroup -Name "GG_$dept" -GroupScope Global -Path "OU=Groups,OU=Corp,$root"
    Write-Host "Created GG_$dept"
  }
}
