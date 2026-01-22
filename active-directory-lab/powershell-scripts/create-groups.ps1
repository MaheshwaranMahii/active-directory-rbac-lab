# Active Directory RBAC Lab - Create Security Groups
# This script creates the security groups required for role-based access control
# Requires: Domain Administrator privileges and ActiveDirectory PowerShell module

# Import Active Directory module
Import-Module ActiveDirectory -ErrorAction Stop

# Define domain and OU paths
$DomainDN = (Get-ADDomain).DistinguishedName
$GroupsOU = "OU=Groups,$DomainDN"

# Check if Groups OU exists, create if it doesn't
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$GroupsOU'" -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Groups OU..." -ForegroundColor Yellow
    New-ADOrganizationalUnit -Name "Groups" -Path $DomainDN -ProtectedFromAccidentalDeletion $true
    Write-Host "Groups OU created successfully." -ForegroundColor Green
}

# Define security groups to create
$SecurityGroups = @(
    @{
        Name = "Staff_RW"
        Description = "Staff members with Read/Write access to shared resources"
        GroupCategory = "Security"
        GroupScope = "Global"
    },
    @{
        Name = "Students_RO"
        Description = "Student users with Read-Only access to shared resources"
        GroupCategory = "Security"
        GroupScope = "Global"
    }
)

# Create each security group
foreach ($Group in $SecurityGroups) {
    try {
        # Check if group already exists
        $ExistingGroup = Get-ADGroup -Filter "Name -eq '$($Group.Name)'" -ErrorAction SilentlyContinue
        
        if ($ExistingGroup) {
            Write-Host "Group '$($Group.Name)' already exists. Skipping creation." -ForegroundColor Yellow
        } else {
            # Create the security group
            New-ADGroup `
                -Name $Group.Name `
                -Description $Group.Description `
                -GroupCategory $Group.GroupCategory `
                -GroupScope $Group.GroupScope `
                -Path $GroupsOU `
                -ProtectedFromAccidentalDeletion $true
            
            Write-Host "Successfully created security group: $($Group.Name)" -ForegroundColor Green
        }
    }
    catch {
        Write-Error "Failed to create group '$($Group.Name)': $($_.Exception.Message)"
        exit 1
    }
}

# Verify groups were created
Write-Host "`nVerifying group creation..." -ForegroundColor Cyan
$CreatedGroups = Get-ADGroup -Filter "Name -like 'Staff_RW' -or Name -like 'Students_RO'" -Properties Description

foreach ($Group in $CreatedGroups) {
    Write-Host "  - $($Group.Name): $($Group.Description)" -ForegroundColor White
}

Write-Host "`nSecurity groups creation completed successfully!" -ForegroundColor Green

