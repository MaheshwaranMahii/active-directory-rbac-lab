# Active Directory Role-Based Access Control (RBAC) Lab

## Overview

This project demonstrates a comprehensive Role-Based Access Control (RBAC) implementation using Microsoft Active Directory in a restricted college network environment. The lab enforces granular access controls where staff members can upload and modify information, while students are restricted to read-only access.

**Note:** This lab is designed for educational purposes and is implemented in a restricted college network environment without live production Active Directory access. All scripts and configurations are provided for demonstration and learning purposes.

## Objectives

- Implement role-based access control using Active Directory security groups
- Enforce NTFS permissions following the least privilege security model
- Demonstrate separation of duties between staff and student user roles
- Establish comprehensive auditing and logging mechanisms
- Apply enterprise-grade password policies at the domain level

## Architecture Components

### Organizational Units (OUs)

The Active Directory structure is organized into the following OUs:

- **Staff OU**: Contains all staff user accounts
- **Students OU**: Contains all student user accounts
- **Groups OU**: Contains security groups for role assignment

### Security Groups

Two primary security groups are used to enforce RBAC:

- **Staff_RW**: Read/Write access group for staff members
- **Students_RO**: Read-Only access group for students

### User Accounts

- **Staff Users**: Assigned to `Staff_RW` group
  - Example: `staff.john.doe`, `staff.jane.smith`
- **Student Users**: Assigned to `Students_RO` group
  - Example: `student.alice.johnson`, `student.bob.williams`

### File System Permissions

A shared data folder (`C:\SharedData`) is configured with the following NTFS permissions:

- **Staff_RW Group**: Modify permissions (Read, Write, Execute, Delete)
- **Students_RO Group**: Read & Execute permissions only
- **Administrators**: Full Control (for management purposes)
- **System**: Full Control (for system operations)

## Permission Matrix

| User Role | Read Files | Write Files | Modify Files | Delete Files | Upload Files |
|-----------|------------|-------------|--------------|--------------|--------------|
| **Staff** | ✅ Yes     | ✅ Yes      | ✅ Yes       | ✅ Yes       | ✅ Yes       |
| **Student** | ✅ Yes   | ❌ No       | ❌ No        | ❌ No        | ❌ No        |

## Security Principles

### Least Privilege

The implementation follows the principle of least privilege, ensuring users receive only the minimum permissions necessary to perform their job functions. Students are granted read-only access, preventing unauthorized modifications or deletions.

### Defense in Depth

Multiple layers of security are implemented:

1. **Active Directory Groups**: Role-based group membership
2. **NTFS Permissions**: File system-level access control
3. **Password Policies**: Strong authentication requirements
4. **Audit Logging**: Comprehensive event monitoring

### Separation of Duties

Clear separation between staff and student roles ensures that:
- Staff can manage and update information
- Students can only consume information
- No single user has excessive privileges

### Auditing and Monitoring

All access attempts are logged to Windows Security Event Log:
- Successful read operations
- Successful write/modify operations
- Denied access attempts (with reason codes)
- Account lockout events
- Password policy violations

## Implementation Scripts

### 1. create-groups.ps1
Creates Active Directory security groups (`Staff_RW` and `Students_RO`) in the designated Groups OU.

### 2. create-users.ps1
Creates sample staff and student user accounts with proper group memberships and organizational unit assignments.

### 3. folder-permissions.ps1
Configures NTFS permissions on the shared data folder, removing inherited permissions and applying role-based access controls.

### 4. password-policy.ps1
Enforces domain-level password policies including minimum length, complexity requirements, and account lockout thresholds.

## Prerequisites

- Windows Server with Active Directory Domain Services (AD DS) installed
- Domain Administrator privileges
- PowerShell 5.1 or later
- ActiveDirectory PowerShell module installed
- Appropriate network connectivity to domain controller

## Usage Instructions

1. **Review Scripts**: Examine each PowerShell script to understand the configuration
2. **Modify Parameters**: Update OU paths, usernames, and folder paths as needed for your environment
3. **Execute in Order**:
   ```powershell
   .\create-groups.ps1
   .\create-users.ps1
   .\folder-permissions.ps1
   .\password-policy.ps1
   ```
4. **Verify Configuration**: Test access with staff and student accounts
5. **Review Logs**: Check Windows Event Viewer for access control events

## Security Considerations

- All scripts should be reviewed and tested in a non-production environment first
- Domain Administrator credentials are required for execution
- Scripts modify Active Directory and file system permissions - use with caution
- Ensure proper backup procedures are in place before execution
- Regular security audits should be performed to verify permission assignments

## Sample Logs

Sample security event logs demonstrating access control enforcement are available in the `logs-sample/` directory. These logs show:
- Successful read operations by students
- Denied write attempts by students
- Successful write operations by staff
- Account lockout events

## Project Structure

```
active-directory-lab/
├── README.md
├── architecture/
│   └── ad-rbac-architecture.png
├── powershell-scripts/
│   ├── create-users.ps1
│   ├── create-groups.ps1
│   ├── folder-permissions.ps1
│   └── password-policy.ps1
└── logs-sample/
    └── access-control-events.txt
```

## Compliance and Best Practices

This implementation aligns with:
- NIST Cybersecurity Framework
- Microsoft Security Baseline recommendations
- CIS Controls for Active Directory
- Principle of least privilege
- Defense in depth security model

## Author

Senior Cybersecurity Engineer - Educational Lab Project

## License

This project is provided for educational and demonstration purposes only.

