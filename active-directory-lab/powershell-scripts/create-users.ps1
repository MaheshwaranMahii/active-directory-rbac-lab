# Active Directory RBAC Lab - Create Users
# This script creates sample staff and student user accounts
# Requires: Domain Administrator privileges and ActiveDirectory PowerShell module

# Import Active Directory module
Import-Module ActiveDirectory -ErrorAction Stop

# Define domain and OU paths
$DomainDN = (Get-ADDomain).DistinguishedName
$DomainName = (Get-ADDomain).DNSRoot
$StaffOU = "OU=Staff,$DomainDN"
$StudentsOU = "OU=Students,$DomainDN"

# Check and create OUs if they don't exist
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$StaffOU'" -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Staff OU..." -ForegroundColor Yellow
    New-ADOrganizationalUnit -Name "Staff" -Path $DomainDN -ProtectedFromAccidentalDeletion $true
}

if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$StudentsOU'" -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Students OU..." -ForegroundColor Yellow
    New-ADOrganizationalUnit -Name "Students" -Path $DomainDN -ProtectedFromAccidentalDeletion $true
}

# Define staff users
$StaffUsers = @(
    @{
        GivenName = "John"
        Surname = "Doe"
        SamAccountName = "staff.john.doe"
        UserPrincipalName = "staff.john.doe@$DomainName"
        DisplayName = "John Doe"
        Description = "Staff Member - IT Department"
        Department = "Information Technology"
        Title = "Systems Administrator"
    },
    @{
        GivenName = "Jane"
        Surname = "Smith"
        SamAccountName = "staff.jane.smith"
        UserPrincipalName = "staff.jane.smith@$DomainName"
        DisplayName = "Jane Smith"
        Description = "Staff Member - Academic Affairs"
        Department = "Academic Affairs"
        Title = "Academic Coordinator"
    },
    @{
        GivenName = "Robert"
        Surname = "Johnson"
        SamAccountName = "staff.robert.johnson"
        UserPrincipalName = "staff.robert.johnson@$DomainName"
        DisplayName = "Robert Johnson"
        Description = "Staff Member - Student Services"
        Department = "Student Services"
        Title = "Student Services Manager"
    }
)

# Define student users
$StudentUsers = @(
    @{
        GivenName = "Alice"
        Surname = "Johnson"
        SamAccountName = "student.alice.johnson"
        UserPrincipalName = "student.alice.johnson@$DomainName"
        DisplayName = "Alice Johnson"
        Description = "Student Account"
        Department = "Computer Science"
        Title = "Student"
    },
    @{
        GivenName = "Bob"
        Surname = "Williams"
        SamAccountName = "student.bob.williams"
        UserPrincipalName = "student.bob.williams@$DomainName"
        DisplayName = "Bob Williams"
        Description = "Student Account"
        Department = "Information Systems"
        Title = "Student"
    },
    @{
        GivenName = "Carol"
        Surname = "Brown"
        SamAccountName = "student.carol.brown"
        UserPrincipalName = "student.carol.brown@$DomainName"
        DisplayName = "Carol Brown"
        Description = "Student Account"
        Department = "Cybersecurity"
        Title = "Student"
    }
)

# Function to create user account
function New-ADUserAccount {
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$UserInfo,
        [Parameter(Mandatory=$true)]
        [string]$TargetOU,
        [Parameter(Mandatory=$true)]
        [string]$GroupName
    )
    
    try {
        # Check if user already exists
        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$($UserInfo.SamAccountName)'" -ErrorAction SilentlyContinue
        
        if ($ExistingUser) {
            Write-Host "User '$($UserInfo.SamAccountName)' already exists. Skipping creation." -ForegroundColor Yellow
        } else {
            # Generate secure random password
            $Password = -join ((65..90) + (97..122) + (48..57) + (33,35,36,37,38,42,43,45,61,63,64) | Get-Random -Count 16 | ForEach-Object {[char]$_})
            $SecurePassword = ConvertTo-SecureString $Password -AsPlainText -Force
            
            # Create user account
            New-ADUser `
                -GivenName $UserInfo.GivenName `
                -Surname $UserInfo.Surname `
                -SamAccountName $UserInfo.SamAccountName `
                -UserPrincipalName $UserInfo.UserPrincipalName `
                -DisplayName $UserInfo.DisplayName `
                -Name "$($UserInfo.GivenName) $($UserInfo.Surname)" `
                -Description $UserInfo.Description `
                -Department $UserInfo.Department `
                -Title $UserInfo.Title `
                -Path $TargetOU `
                -AccountPassword $SecurePassword `
                -Enabled $true `
                -PasswordNeverExpires $false `
                -CannotChangePassword $false `
                -ChangePasswordAtLogon $true
            
            Write-Host "Created user: $($UserInfo.SamAccountName) (Password: $Password)" -ForegroundColor Green
            
            # Add user to appropriate group
            Add-ADGroupMember -Identity $GroupName -Members $UserInfo.SamAccountName
            Write-Host "  Added to group: $GroupName" -ForegroundColor Cyan
        }
    }
    catch {
        Write-Error "Failed to create user '$($UserInfo.SamAccountName)': $($_.Exception.Message)"
    }
}

# Create staff users
Write-Host "`nCreating Staff Users..." -ForegroundColor Cyan
foreach ($User in $StaffUsers) {
    New-ADUserAccount -UserInfo $User -TargetOU $StaffOU -GroupName "Staff_RW"
}

# Create student users
Write-Host "`nCreating Student Users..." -ForegroundColor Cyan
foreach ($User in $StudentUsers) {
    New-ADUserAccount -UserInfo $User -TargetOU $StudentsOU -GroupName "Students_RO"
}

# Verify user creation and group membership
Write-Host "`nVerifying user accounts and group memberships..." -ForegroundColor Cyan

$StaffGroupMembers = Get-ADGroupMember -Identity "Staff_RW" | Select-Object -ExpandProperty SamAccountName
Write-Host "`nStaff_RW Group Members:" -ForegroundColor Yellow
$StaffGroupMembers | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }

$StudentGroupMembers = Get-ADGroupMember -Identity "Students_RO" | Select-Object -ExpandProperty SamAccountName
Write-Host "`nStudents_RO Group Members:" -ForegroundColor Yellow
$StudentGroupMembers | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }

Write-Host "`nUser creation completed successfully!" -ForegroundColor Green
Write-Host "`nIMPORTANT: Note the passwords displayed above. Users will be required to change password at first logon." -ForegroundColor Yellow

