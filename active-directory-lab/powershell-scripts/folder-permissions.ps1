# Active Directory RBAC Lab - Configure Folder Permissions
# This script configures NTFS permissions on a shared folder to enforce RBAC
# Requires: Domain Administrator privileges and ActiveDirectory PowerShell module

# Import Active Directory module
Import-Module ActiveDirectory -ErrorAction Stop

# Define shared folder path
$SharedFolderPath = "C:\SharedData"

# Get domain information
$DomainDN = (Get-ADDomain).DistinguishedName
$DomainName = (Get-ADDomain).NetBIOSName

# Get security group SIDs
try {
    $StaffGroup = Get-ADGroup -Identity "Staff_RW"
    $StudentsGroup = Get-ADGroup -Identity "Students_RO"
    $StaffGroupSID = (New-Object System.Security.Principal.SecurityIdentifier($StaffGroup.SID)).Value
    $StudentsGroupSID = (New-Object System.Security.Principal.SecurityIdentifier($StudentsGroup.SID)).Value
} catch {
    Write-Error "Failed to retrieve security groups. Ensure create-groups.ps1 has been executed first."
    exit 1
}

# Create shared folder if it doesn't exist
if (-not (Test-Path $SharedFolderPath)) {
    Write-Host "Creating shared folder: $SharedFolderPath" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $SharedFolderPath -Force | Out-Null
    Write-Host "Folder created successfully." -ForegroundColor Green
} else {
    Write-Host "Shared folder already exists: $SharedFolderPath" -ForegroundColor Yellow
}

# Remove inherited permissions (this is critical for security)
Write-Host "`nRemoving inherited permissions..." -ForegroundColor Cyan
icacls $SharedFolderPath /inheritance:d | Out-Null
Write-Host "Inherited permissions removed." -ForegroundColor Green

# Remove all existing permissions (clean slate)
Write-Host "`nRemoving all existing permissions..." -ForegroundColor Cyan
icacls $SharedFolderPath /remove "Users" 2>$null | Out-Null
icacls $SharedFolderPath /remove "Authenticated Users" 2>$null | Out-Null
icacls $SharedFolderPath /remove "Everyone" 2>$null | Out-Null
Write-Host "Existing permissions removed." -ForegroundColor Green

# Grant Full Control to Administrators (for management)
Write-Host "`nGranting Full Control to Administrators..." -ForegroundColor Cyan
icacls $SharedFolderPath /grant "Administrators:(OI)(CI)F" | Out-Null
Write-Host "Administrators granted Full Control." -ForegroundColor Green

# Grant Full Control to System (for system operations)
Write-Host "`nGranting Full Control to System..." -ForegroundColor Cyan
icacls $SharedFolderPath /grant "SYSTEM:(OI)(CI)F" | Out-Null
Write-Host "System granted Full Control." -ForegroundColor Green

# Grant Modify permissions to Staff_RW group
# (OI) = Object Inherit - permissions apply to files in this folder
# (CI) = Container Inherit - permissions apply to subfolders
# (M) = Modify (Read, Write, Execute, Delete)
Write-Host "`nGranting Modify permissions to Staff_RW group..." -ForegroundColor Cyan
icacls $SharedFolderPath /grant "${DomainName}\Staff_RW:(OI)(CI)M" | Out-Null
Write-Host "Staff_RW group granted Modify permissions (Read, Write, Execute, Delete)." -ForegroundColor Green

# Grant Read & Execute permissions to Students_RO group
# (OI) = Object Inherit - permissions apply to files in this folder
# (CI) = Container Inherit - permissions apply to subfolders
# (RX) = Read & Execute (Read, Execute - NO Write, NO Delete)
Write-Host "`nGranting Read & Execute permissions to Students_RO group..." -ForegroundColor Cyan
icacls $SharedFolderPath /grant "${DomainName}\Students_RO:(OI)(CI)RX" | Out-Null
Write-Host "Students_RO group granted Read & Execute permissions (Read, Execute only)." -ForegroundColor Green

# Verify permissions
Write-Host "`nVerifying folder permissions..." -ForegroundColor Cyan
Write-Host "`nCurrent NTFS Permissions on $SharedFolderPath :" -ForegroundColor Yellow
icacls $SharedFolderPath

# Create sample files for testing
Write-Host "`nCreating sample files for testing..." -ForegroundColor Cyan
$SampleFile1 = Join-Path $SharedFolderPath "sample-document.txt"
$SampleFile2 = Join-Path $SharedFolderPath "readme.txt"

"Sample document for RBAC testing. Staff can modify this file." | Out-File -FilePath $SampleFile1 -Encoding UTF8
"Read-only file. Students can read but not modify." | Out-File -FilePath $SampleFile2 -Encoding UTF8

Write-Host "Sample files created:" -ForegroundColor Green
Write-Host "  - $SampleFile1" -ForegroundColor White
Write-Host "  - $SampleFile2" -ForegroundColor White

# Display permission summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "PERMISSION SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Folder: $SharedFolderPath" -ForegroundColor White
Write-Host ""
Write-Host "Administrators: Full Control (OI)(CI)" -ForegroundColor Green
Write-Host "System: Full Control (OI)(CI)" -ForegroundColor Green
Write-Host "Staff_RW: Modify (OI)(CI) - Read, Write, Execute, Delete" -ForegroundColor Yellow
Write-Host "Students_RO: Read & Execute (OI)(CI) - Read, Execute only" -ForegroundColor Yellow
Write-Host ""
Write-Host "(OI) = Object Inherit - applies to files" -ForegroundColor Gray
Write-Host "(CI) = Container Inherit - applies to subfolders" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nFolder permissions configuration completed successfully!" -ForegroundColor Green
Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "1. Test access with a staff account (should be able to write/modify)" -ForegroundColor White
Write-Host "2. Test access with a student account (should only be able to read)" -ForegroundColor White
Write-Host "3. Review Windows Security Event Log for access attempts" -ForegroundColor White

