# Enterprise IAM Lifecycle Management Lab

A hands-on Enterprise Identity and Access Management (IAM) project demonstrating centralized identity administration, automated user provisioning, access governance, service account management, Single Sign-On (SSO), Joiner-Mover-Leaver (JML) lifecycle automation and identity auditing.

## Project Overview

This project implements a simulated enterprise IAM environment using **Microsoft Active Directory, PowerShell and JumpCloud**.

The lab demonstrates how an organization can manage employee identities throughout their lifecycle, enforce access controls, synchronize identities between an on-premises directory and a cloud identity platform and maintain visibility into users, groups, service accounts and directory security configurations.

The environment uses a Windows Server 2022 domain controller, a Windows 10 domain-joined workstation and a JumpCloud tenant integrated with Active Directory.

The project was designed to demonstrate practical IAM engineering and identity governance concepts through actual configuration, automation, integration and testing.

## Project Objectives

- Build an enterprise-style Active Directory environment with structured organizational units and security groups.
- Automate employee onboarding using PowerShell.
- Implement service account governance and restrictions on interactive logon.
- Integrate Active Directory with JumpCloud as the authoritative identity source.
- Configure dynamic groups based on employee department attributes.
- Implement SAML 2.0 Single Sign-On and test application access.
- Demonstrate Joiner-Mover-Leaver identity lifecycle processes.
- Generate automated Active Directory audit and reporting outputs.
- Apply least-privilege principles and document security controls.

## Architecture

The lab uses Active Directory as the primary identity source, with JumpCloud providing cloud directory integration, dynamic group management and SAML-based application authentication.

**High-level identity flow:**

1. Employee records are supplied through a CSV file.
2. A PowerShell provisioning script validates the records and creates eligible accounts in Active Directory.
3. Users are placed into the appropriate organizational units and department security groups.
4. JumpCloud's Active Directory Integration Agent synchronizes eligible identities from Active Directory.
5. JumpCloud dynamic groups evaluate synchronized department attributes and determine group membership.
6. Group assignments control access to the configured SAML application.
7. Lifecycle changes in Active Directory are reflected in JumpCloud through directory synchronization.
8. PowerShell audit automation generates reports about directory users, groups, service accounts, policies, and other configurations.

### Architecture Diagram

![Enterprise IAM Architecture](architecture/architecture-diagram.png)

## Technologies and Tools

| Technology | Purpose |
|---|---|
| Windows Server 2022 | Active Directory domain controller |
| Active Directory Domain Services | Centralized identity and directory management |
| DNS | Domain name resolution |
| Windows 10 | Domain-joined client workstation |
| VMware Workstation | Virtualized lab environment |
| PowerShell | Identity provisioning, lifecycle automation, and auditing |
| JumpCloud | Cloud directory, identity synchronization, and access governance |
| JumpCloud AD Integration Agent | Active Directory-to-JumpCloud synchronization |
| SAML 2.0 | Federated authentication and Single Sign-On |
| RSA SAML Test Service Provider | SAML integration and authentication testing |
| CSV | Employee input data and audit report output |

## Lab Environment

The lab was built using VMware Workstation with a NAT network configuration.

| Component | Configuration |
|---|---|
| Domain Controller | DC01 |
| Operating System | Windows Server 2022 |
| Client Workstation | CLIENT01 |
| Client Operating System | Windows 10 |
| Active Directory Domain | `asap.corp.com` |
| NetBIOS Name | `ASAP` |
| Cloud Identity Platform | JumpCloud |
| Identity Source | Active Directory |

### Active Directory Organizational Structure

The domain uses a structured OU hierarchy to separate employee identities, security groups and service accounts.

```text
asap.corp.com
│
├── EnterpriseUsers
│   ├── IT
│   ├── Finance
│   └── HR
│
├── SecurityGroups
│
└── ServiceAccounts
```

Department-specific security groups include:

- `GRP_IT_Admins`
- `GRP_IT_Users`
- `GRP_Finance_Users`
- `GRP_HR_Staff`
- `GRP_ServiceAccounts`

## Implemented IAM Capabilities

### 1. Active Directory Design and Configuration

Configured the Active Directory domain and established an organizational structure for employee identities, security groups and service accounts.

Implemented:

- Active Directory Domain Services and DNS.
- Department-based organizational units.
- Security group structure.
- Domain password policy.
- Account lockout policy.
- Organizational unit protection against accidental deletion.

### 2. PowerShell Identity Provisioning Automation

Developed `Invoke-JMLOnboarding.ps1` to automate employee onboarding using HR-style CSV input.

The script implements:

- CSV employee record processing.
- Required-field validation.
- Department validation.
- Duplicate username and email checks.
- Active Directory account creation.
- Department-based OU placement.
- Security group assignment.
- Secure initial password prompting.
- Mandatory password change at first logon.
- Execution logging and summary reporting.
- `-WhatIf` support for simulation.

The onboarding dataset contained 15 synthetic employee records across IT, Finance, and HR.

**Recorded execution result:** 14 successful account provisioning operations and one failure caused by an initial password that did not satisfy the domain password policy.

### 3. Service Account Governance

Created dedicated service identities for directory integration, application services and backup operations.

Service accounts were:

- Stored in a dedicated ServiceAccounts OU.
- Documented with descriptions identifying their intended purpose.
- Classified through `GRP_ServiceAccounts`.
- Restricted from interactive local and Remote Desktop logon through Group Policy.
- Kept separate from ordinary employee accounts and privileged administrative groups.

The JumpCloud integration account uses delegated directory permissions rather than Domain Admin membership.

### 4. JumpCloud and Active Directory Integration

Integrated the on-premises Active Directory environment with JumpCloud using the JumpCloud Active Directory Integration Agent.

Implemented:

- Active Directory as the authoritative identity source.
- One-way Active Directory-to-JumpCloud synchronization.
- A dedicated integration service account.
- A defined import scope.
- Delegated directory permissions.
- User attribute synchronization.
- Password authority configuration.
- Account suspension and unbinding behavior for relevant integration events.

**Recorded result:** 14 successfully provisioned employee identities were imported into JumpCloud.

### 5. Dynamic Groups and Access Governance

Configured department-based dynamic groups in JumpCloud using synchronized employee Department attributes.

Implemented:

- `Role-IT`
- `Role-Finance`
- `Role-HR`

Dynamic group membership was evaluated using department-based rules rather than relying exclusively on manually maintained cloud group membership.

The Finance dynamic group was assigned to the configured SAML application to demonstrate group-based application access.

A department transfer exercise was also performed to verify that a user's dynamic group membership changed when their department attribute changed.

### 6. SAML 2.0 Single Sign-On

Configured the JumpCloud built-in `DEMO - RSA` SAML application and integrated it with the RSA SAML Test Service Provider.

Implemented and tested:

- Service Provider metadata import.
- Identity Provider metadata exchange.
- SAML application configuration.
- Group-based application assignment.
- IdP-initiated SSO.
- SP-initiated SSO.
- Identity attribute transmission.
- Authorized and unauthorized access scenarios.
- Access removal following a group membership change.

Screenshots and other available test evidence are organized under `evidence/06-saml-sso/`.

### 7. Joiner-Mover-Leaver (JML) Lifecycle Management

Demonstrated employee identity lifecycle processes across Active Directory and JumpCloud.

**Joiner**

Created a new Finance employee identity using the onboarding process, assigned the appropriate OU and security group, synchronized the identity to JumpCloud, and verified the relevant dynamic group and application access.

**Mover**

Changed an employee's department from Finance to IT, updated the corresponding Active Directory placement and group membership, and verified the resulting JumpCloud dynamic group transition. The original department was subsequently restored.

**Leaver**

Disabled an employee account in Active Directory and verified that the synchronized JumpCloud identity entered a suspended state.

The leaver exercise retained the identity rather than deleting it, preserving the account record.

### 8. Automated Identity Auditing and Reporting

Developed `Get-IAMAuditReport.ps1` to collect Active Directory information and generate 13 CSV audit reports.

The reports cover:

1. Active Directory user inventory.
2. Service account inventory.
3. Security group inventory.
4. Group membership.
5. Privileged group membership.
6. Disabled accounts.
7. Accounts inactive for 90 days.
8. Missing user attributes.
9. Organizational unit inventory.
10. Domain password policy.
11. Fine-grained password policies.
12. Group Policy Object inventory.
13. Audit summary.

The reports provide a structured view of directory identities, access assignments, account status, and security-related configurations.

## Repository Structure

```text
enterprise-iam-lifecycle-management-lab/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── architecture/
│   ├── architecture-diagram.png
│   
│
├── documentation/
│   ├── 01-project-overview.md
│   ├── 02-architecture.md
│   ├── 03-active-directory-design.md
│   ├── 04-identity-provisioning-automation.md
│   ├── 05-service-account-governance.md
│   ├── 06-jumpcloud-integration.md
│   ├── 07-dynamic-groups-and-access-governance.md
│   ├── 08-saml-sso-implementation.md
│   ├── 09-joiner-mover-leaver-process.md
│   ├── 10-audit-and-reporting.md
│   ├── 11-security-controls.md
│   └── 12-testing-and-results.md
│
├── scripts/
│   ├── Invoke-JMLOnboarding.ps1
│   └── Get-IAMAuditReport.ps1
│
├── data/
│   └── hr_newhires_sample.csv
│
├── reports/
│   ├── active-directory/
│   ├── jumpcloud/
│   
│
├── evidence/
    ├── 01-active-directory/
    ├── 02-powershell-automation/
    ├── 03-service-account-governance/
    ├── 04-jumpcloud-integration/
    ├── 05-dynamic-groups/
    ├── 06-saml-sso/
    ├── 07-lifecycle-management/
    └── 08-audit-reports/


```

## Testing and Results

The project included functional testing across the major IAM components.

| Area | Validation |
|---|---|
| Active Directory | Domain, OU, security group, and policy configuration |
| Identity Provisioning | CSV processing, account creation, validation and logging |
| Service Accounts | Dedicated identities, group classification and interactive logon restrictions |
| JumpCloud Integration | Directory synchronization and imported identity verification |
| Dynamic Groups | Department-based membership and mover transition |
| SAML SSO | IdP-initiated and SP-initiated authentication |
| Application Access | Authorized and unauthorized access scenarios |
| JML | Joiner, mover and leaver lifecycle exercises |
| Audit and Reporting | Generation of 13 CSV reports |

Detailed test descriptions and results are available in [`documentation/12-testing-and-results.md`](documentation/12-testing-and-results.md).

## Security Considerations

The lab incorporates several security controls and identity governance practices:

- Least-privilege access principles.
- Separation of employee and service identities.
- Dedicated service account classification.
- Restrictions on interactive service account logon.
- Domain password and account lockout policies.
- Department-based access assignments.
- Delegated permissions for directory integration.
- Account suspension during the demonstrated leaver process.
- Audit reporting for directory identities and access configurations.

The JumpCloud integration uses one-way synchronization. Changes made in JumpCloud are not written back to Active Directory.

## Limitations and Future Improvements

This project is a functional lab environment and not a production enterprise deployment.

Current limitations include:

- A single Active Directory domain controller.
- Synthetic employee records rather than real HR data.
- CSV-based onboarding input rather than a live HR system integration.
- One-way directory synchronization.
- Manual operational review and password rotation for the documented non-expiring integration service account exception.
- No fully automated multi-stage access approval workflow.
- Additional centralized authentication-event monitoring and session revocation workflows could be implemented.

Potential future improvements include:

- Integration with an HR information system.
- Automated access request and approval workflows.
- Privileged Access Management (PAM) integration.
- Automated service account password rotation.
- Expanded identity lifecycle automation.
- Centralized authentication and access-event monitoring.
- Additional conditional access and risk-based authentication controls.

## Documentation

The `documentation/` directory contains the detailed technical documentation for each project stage.

| Document | Description |
|---|---|
| [01 — Project Overview](documentation/01-project-overview.md) | Project scope, objectives, and implementation summary |
| [02 — Architecture](documentation/02-architecture.md) | Lab architecture and identity flow |
| [03 — Active Directory Design](documentation/03-active-directory-design.md) | Domain, OUs, groups, and directory policies |
| [04 — Identity Provisioning Automation](documentation/04-identity-provisioning-automation.md) | PowerShell onboarding automation |
| [05 — Service Account Governance](documentation/05-service-account-governance.md) | Service identities and access restrictions |
| [06 — JumpCloud Integration](documentation/06-jumpcloud-integration.md) | Directory integration and synchronization |
| [07 — Dynamic Groups and Access Governance](documentation/07-dynamic-groups-and-access-governance.md) | Dynamic group rules and application access |
| [08 — SAML SSO Implementation](documentation/08-saml-sso-implementation.md) | SAML application configuration and testing |
| [09 — Joiner-Mover-Leaver Process](documentation/09-joiner-mover-leaver-process.md) | Identity lifecycle scenarios |
| [10 — Audit and Reporting](documentation/10-audit-and-reporting.md) | Automated directory audit reports |
| [11 — Security Controls](documentation/11-security-controls.md) | Implemented security controls |
| [12 — Testing and Results](documentation/12-testing-and-results.md) | Test scenarios and outcomes |

## Running the PowerShell Scripts

The scripts are designed to run in an appropriately configured Windows Server environment with the required Active Directory PowerShell module and permissions.

### Identity Provisioning

Run PowerShell as an account authorized to create and manage Active Directory users.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

Set-Location C:\Enterprise-IAM-Lab

# Simulate onboarding
.\scripts\Invoke-JMLOnboarding.ps1 -WhatIf

# Execute onboarding
.\scripts\Invoke-JMLOnboarding.ps1
```

The script reads employee information from the CSV input file and records execution results in the configured log directory.

### Identity Audit and Reporting

Run the audit script in the Active Directory environment using an account with sufficient directory read permissions.

```powershell
.\scripts\Get-IAMAuditReport.ps1
```

The script generates CSV reports for the configured Active Directory audit categories.

Refer to the individual script documentation for execution requirements and output details.

## Disclaimer

This repository documents a personal educational and technical lab project. All employee records are synthetic and intended for demonstration purposes.

The environment is not intended to represent a complete production IAM deployment. Configuration values, permissions, and operational procedures should be reviewed and adapted before use in a real organization.

No real passwords, API keys, private certificates, access tokens, or other authentication secrets should be included in this repository.

## Author

**Nana Kobina Ansah Mensah**

Cybersecurity | Identity and Access Management (IAM) | Active Directory | PowerShell | Identity Governance

This project demonstrates practical experience in identity provisioning, directory integration, access governance, SAML federation, identity lifecycle management and automated auditing.
