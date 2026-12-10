# **01. Project Overview**

## **1. Project Overview**

This project demonstrates the design and implementation of an enterprise-style Identity and Access Management (IAM) environment using Microsoft Active Directory and JumpCloud.

The lab was built to simulate how an organization can manage employee identities, control access to corporate resources, automate identity provisioning, integrate on-premises directory services with a cloud identity platform and maintain visibility into identity-related activities.

The implementation follows an identity lifecycle management approach, covering employee onboarding, department-based access assignment, identity synchronization, Single Sign-On (SSO), employee transfers, account deactivation, service account governance and Active Directory auditing.

The environment combines on-premises Active Directory with JumpCloud to demonstrate a hybrid identity architecture in which Active Directory remains the authoritative source for employee identities and passwords, while JumpCloud provides cloud directory integration, dynamic group management and federated authentication.

This is a practical implementation and testing lab built with Windows Server 2022, Windows 10, PowerShell, VMware Workstation, Active Directory and JumpCloud.

## **2. Project Objectives**

The primary objective was to build and test an integrated IAM environment that demonstrates how identity management processes can be structured and automated in an enterprise environment.

The specific objectives were to:

- Build an on-premises Active Directory domain and establish a structured organizational unit (OU) hierarchy.
- Implement role-based access control (RBAC) using Active Directory security groups.
- Configure domain password and account lockout policies.
- Automate employee onboarding using PowerShell and CSV-based employee records.
- Validate employee information and prevent common provisioning errors.
- Establish governance controls for non-human identities and service accounts.
- Integrate Active Directory with JumpCloud using the Active Directory Import Agent.
- Maintain Active Directory as the authoritative identity source.
- Configure department-based dynamic groups in JumpCloud.
- Implement SAML 2.0 Single Sign-On using JumpCloud's built-in DEMO - RSA application and an external SAML test service provider.
- Demonstrate Joiner, Mover and Leaver (JML) identity lifecycle processes.
- Configure account suspension behavior when an Active Directory account is disabled.
- Develop a PowerShell-based Active Directory audit and reporting solution.
- Generate structured CSV reports to support identity governance and security reviews.

## **3. Business Scenario**

The lab represents a fictional organization with three primary business departments:

- Information Technology (IT)
- Finance
- Human Resources (HR)

The organization uses an on-premises Active Directory environment to manage employee identities and department membership.

As the organization adopts cloud-based identity services, it needs a way to synchronize employee identities with a cloud directory without introducing conflicting identity authorities.

The lab addresses this scenario by implementing a hybrid identity model.

Active Directory manages employee identity attributes and passwords. JumpCloud imports the intended identities from Active Directory and uses synchronized department information to manage dynamic group membership and application access.

The implementation also considers non-human identities, account lifecycle changes, authentication and audit reporting.

All employee records used in the lab are synthetic test identities. They do not represent actual employees or a real organization.

## **4. Lab Environment**

The environment was built using virtual machines hosted on VMware Workstation.

| Component                  | Configuration / Purpose                    |
| -------------------------- | ------------------------------------------ |
| Virtualization platform    | VMware Workstation                         |
| Network configuration      | NAT                                        |
| Domain Controller          | DC01                                       |
| Server operating system    | Windows Server 2022                        |
| Client workstation         | CLIENT01                                   |
| Client operating system    | Windows 10                                 |
| Active Directory domain    | asap.corp.com                              |
| NetBIOS domain name        | ASAP                                       |
| Directory service          | Microsoft Active Directory Domain Services |
| DNS                        | Windows Server DNS                         |
| Automation                 | Windows PowerShell                         |
| Cloud identity platform    | JumpCloud                                  |
| Directory integration      | JumpCloud Active Directory Import Agent    |
| SSO protocol               | SAML 2.0                                   |
| SAML application           | DEMO - RSA                                 |
| SAML test service provider | RSA SAML Test Service                      |

### **4.1 Active Directory Organizational Structure**

The Active Directory environment uses the following organizational unit structure:

**Domain: asap.corp.com**

- **EnterpriseUsers**
  - IT
  - Finance
  - HR
- **SecurityGroups**
- **ServiceAccounts**

This structure separates ordinary employee identities, security groups, and non-human service identities.

### **4.2 Active Directory Security Groups**

The lab uses the following department and administrative groups:

| Security Group      | Purpose                                       |
| ------------------- | --------------------------------------------- |
| GRP_IT_Admins       | Represents authorized IT administrative users |
| GRP_IT_Users        | Represents ordinary IT department users       |
| GRP_Finance_Users   | Represents Finance department users           |
| GRP_HR_Staff        | Represents HR department users                |
| GRP_ServiceAccounts | Groups designated service identities          |

Department-based access is assigned through group membership rather than granting permissions individually to each employee.

## **5. Project Scope**

The project covers the following IAM capabilities.

### **5.1 Active Directory Infrastructure**

- Deployment of Windows Server 2022 as a Domain Controller.
- Creation of the `asap.corp.com` domain.
- DNS configuration.
- Joining the Windows 10 client workstation to the domain.
- Creation of the enterprise OU hierarchy.
- Creation of department and administrative security groups.
- Configuration of domain password and account lockout policies.

### **5.2 PowerShell Identity Provisioning Automation**

A PowerShell onboarding script, `Invoke-JMLOnboarding.ps1`, was developed to automate employee account creation.

The script:

- Reads employee information from a CSV file.
- Validates required employee attributes.
- Checks for existing usernames and email addresses.
- Maps departments to their corresponding Active Directory OUs.
- Creates employee accounts.
- Assigns department security group membership.
- Configures the initial password and password-change requirement.
- Records provisioning outcomes in a CSV log.

The onboarding exercise used 15 synthetic employee records. Fourteen accounts were successfully created during the documented run. The `ama.mensah` record failed because its initial password did not satisfy the domain password policy.

### **5.3 Service Account Governance**

Three dedicated service accounts were created:

| Service Account | Purpose                                |
| --------------- | -------------------------------------- |
| `svc_jc_adsync` | JumpCloud Active Directory Integration |
| `svc_app01`     | Application service identity           |
| `svc_backup01`  | Backup service identity                |

The accounts were separated from ordinary employee accounts and placed in the dedicated `ServiceAccounts` OU.

Governance measures included ownership and purpose descriptions, service account group membership, restrictions on interactive logon and avoiding unnecessary Domain Admin privileges.

The `svc_jc_adsync` account has a documented password-expiration exception to support the configured integration. This exception requires periodic manual password rotation and review.

### **5.4 Hybrid Identity Integration**

The JumpCloud Active Directory Import Agent was configured to import selected identities from Active Directory into JumpCloud.

The integration uses:

- Active Directory as the authoritative identity source.
- A dedicated integration identity, `svc_jc_adsync`.
- A defined import scope using `GG_JumpCloud_ADI_Import`.
- One-way synchronization from Active Directory to JumpCloud.
- No directory writeback from JumpCloud to Active Directory.

Fourteen employee identities were successfully imported. The failed `ama.mensah` onboarding record was not included in the imported employee population.

### **5.5 Dynamic Groups and Access Governance**

Three JumpCloud dynamic groups were configured using the synchronized Department attribute.

| JumpCloud Group | Membership Rule           |
| --------------- | ------------------------- |
| Role-IT         | Department equals IT      |
| Role-Finance    | Department equals Finance |
| Role-HR         | Department equals HR      |

These groups provide a department-based mechanism for organizing identities and assigning access to resources.

The dynamic group configuration was tested and the initial membership issue was corrected.

### **5.6 SAML 2.0 Single Sign-On**

The lab implemented SAML-based federated authentication using JumpCloud's built-in `DEMO - RSA` application and the RSA SAML Test Service Provider.

The implementation involved exchanging service provider and identity provider metadata, configuring the SAML application and assigning the application to the appropriate JumpCloud group.

The `Role-Finance` group was used for application assignment.

SAML testing was subsequently completed, with screenshots retained as implementation evidence.

### **5.7 Joiner, Mover and Leaver Lifecycle Management**

The lab included end-to-end identity lifecycle exercises.

| Lifecycle Event | Test Identity    | Activity                                                                                             |
| --------------- | ---------------- | ---------------------------------------------------------------------------------------------------- |
| Joiner          | `joel.test`      | Created a new Finance employee identity                                                              |
| Mover           | `abena.frimpong` | Changed an employee's department from Finance to IT                                                  |
| Leaver          | `joel.test`      | Disabled the employee's Active Directory account and verified the corresponding JumpCloud suspension |

The JumpCloud AD Import Agent was configured to suspend the corresponding JumpCloud user when an Active Directory account is disabled.

This approach demonstrates how an identity lifecycle change in the authoritative directory can be reflected in the connected cloud directory.

### **5.8 Active Directory Audit and Reporting**

A PowerShell audit script, `Get-IAMAuditReport.ps1`, was developed to collect identity and configuration information from the Active Directory environment.

The completed audit exercise generated 13 CSV reports covering the following areas:

| No. | Report Filename                            | Description                              |
| --- | ------------------------------------------ | ---------------------------------------- |
| 1   | `01-AD-User-Inventory.csv`                 | Active Directory user inventory          |
| 2   | `02-AD-Service-Account-Inventory.csv`      | Service account inventory                |
| 3   | `03-AD-Group-Inventory.csv`                | Security group inventory                 |
| 4   | `04-AD-Group-Membership.csv`               | Group membership information             |
| 5   | `05-AD-Privileged-Group-Membership.csv`    | Privileged group membership              |
| 6   | `06-AD-Disabled-Accounts.csv`              | Disabled Active Directory accounts       |
| 7   | `07-AD-Inactive-Accounts-90-Days.csv`      | Accounts inactive for 90 days            |
| 8   | `08-AD-Missing-Attributes.csv`             | Accounts with missing attributes         |
| 9   | `09-AD-OU-Inventory.csv`                   | Organizational unit inventory            |
| 10  | `10-AD-Domain-Password-Policy.csv`         | Domain password policy information       |
| 11  | `11-AD-Fine-Grained-Password-Policies.csv` | Fine-grained password policy information |
| 12  | `12-AD-GPO-Inventory.csv`                  | Group Policy Object inventory            |
| 13  | `13-AD-Audit-Summary.csv`                  | Overall audit summary                    |

The reports provide structured evidence for reviewing the directory environment and identifying potential identity governance issues.

## **6. High-Level Architecture**

The project uses a hybrid identity architecture.

At a high level, the identity flow is:

1. Employee records are supplied through a CSV file.
2. PowerShell automates employee provisioning in Active Directory.
3. Active Directory maintains employee identities, attributes, passwords and department group membership.
4. The JumpCloud Active Directory Import Agent imports the intended identities into JumpCloud.
5. JumpCloud dynamic groups organize users according to their synchronized department attributes.
6. The assigned JumpCloud group controls access to the configured SAML application.
7. Employee lifecycle changes in Active Directory are synchronized to JumpCloud.
8. PowerShell audit automation collects Active Directory evidence into CSV reports.

The Windows 10 workstation provides a domain-joined client environment for validating the on-premises directory infrastructure.

The detailed architecture and identity data flows are documented in `02-architecture.md`.

## **7. Implementation Stages**

The project was organized into seven implementation stages.

| Stage   | Description                                                        |
| ------- | ------------------------------------------------------------------ |
| Stage 1 | Active Directory infrastructure preparation and domain deployment  |
| Stage 2 | PowerShell employee onboarding automation                          |
| Stage 3 | Non-human identity and service account governance                  |
| Stage 4 | Active Directory and JumpCloud integration                         |
| Stage 5 | Dynamic groups and access governance                               |
| Stage 6 | SAML 2.0 Single Sign-On implementation                             |
| Stage 7 | Joiner, Mover, Leaver testing and Active Directory audit reporting |

Each stage built on the previous implementation to create an integrated IAM environment.

## **8. Security Considerations**

Security controls were incorporated throughout the lab.

Key considerations included:

- Maintaining a defined authoritative identity source.
- Using group-based access assignment.
- Applying password complexity and account lockout policies.
- Separating service accounts from employee identities.
- Avoiding unnecessary Domain Admin privileges.
- Restricting interactive logon for designated service accounts.
- Using a dedicated identity for directory integration.
- Limiting the scope of identities imported into JumpCloud.
- Suspending cloud identities when corresponding Active Directory accounts are disabled.
- Reviewing privileged group membership and account status through audit reports.
- Excluding passwords, private keys, API keys, Connect Keys, and other authentication secrets from public repository content.

The lab uses synthetic identities and a controlled virtual environment. Its controls demonstrate practical IAM concepts but should not be interpreted as a complete production security baseline.

## **9. Project Outcomes**

The implementation produced the following outcomes:

- Established an Active Directory domain using Windows Server 2022.
- Created a structured OU hierarchy for employees, security groups, and service accounts.
- Implemented department-based Active Directory security groups.
- Configured domain password and account lockout policies.
- Developed a PowerShell employee onboarding automation script.
- Successfully provisioned 14 of the 15 employee records during the documented onboarding run.
- Created and governed three dedicated service accounts.
- Integrated Active Directory with JumpCloud using the AD Import Agent.
- Successfully imported 14 employee identities into JumpCloud.
- Configured and tested department-based dynamic groups.
- Implemented SAML 2.0 SSO using the DEMO - RSA application and RSA SAML Test Service.
- Completed Joiner, Mover, and Leaver lifecycle exercises.
- Configured account disablement synchronization to suspend the corresponding JumpCloud identity.
- Developed a PowerShell Active Directory audit script.
- Generated 13 Active Directory audit CSV reports.
- Retained screenshots and report files as project evidence.

The implementation demonstrates how directory services, identity provisioning automation, hybrid identity integration, access governance, federated authentication, lifecycle management, and audit reporting can work together.

## **10. Lab Limitations**

This project is a controlled technical lab rather than a production enterprise IAM deployment.

The following limitations should be considered:

- The environment uses a single Active Directory domain controller.
- Employee identities and organizational data are synthetic.
- The onboarding automation uses a CSV input rather than a live HR information system.
- The JumpCloud integration is configured as a one-way import, without writeback.
- The service account password-expiration exception requires manual review and rotation.
- The lab does not implement a full enterprise access request and approval workflow.
- The environment does not represent a high-availability or disaster-recovery deployment.
- Audit reports represent the Active Directory state collected by the audit script; they are not a complete record of cloud authentication activity.
- Active Directory `LastLogonDate` is an approximate replicated timestamp and should not be treated as a real-time SSO authentication history.

These limitations are intentional boundaries of the lab's scope and provide opportunities for future improvements.

## **11. Skills Demonstrated**

This project demonstrates practical experience with:

- Identity and Access Management (IAM)
- Microsoft Active Directory Domain Services
- Active Directory Organizational Units and Group Management
- Role-Based Access Control (RBAC)
- PowerShell Automation
- CSV-Based Identity Provisioning
- Joiner, Mover, and Leaver (JML) Processes
- Service Account Governance
- Hybrid Identity Management
- JumpCloud Directory Integration
- Dynamic Group Management
- SAML 2.0 Federation and Single Sign-On
- Identity Lifecycle Synchronization
- Account Suspension and Access Revocation
- Active Directory Security Auditing
- PowerShell-Based CSV Reporting
- IAM Documentation and Evidence Management

## **12. Repository Structure**

The project repository is organized to separate implementation scripts, documentation, architecture diagrams, reports, and supporting evidence.

**Repository layout:**

\- `enterprise-iam-lifecycle-management-lab/`

- `README.md`
- `architecture/`
  - `architecture-diagram.png`
- `documentation/`
  - `01-project-overview.md`
  - `02-architecture.md`
  - `03-active-directory-design.md`
  - `04-identity-provisioning-automation.md`
  - `05-service-account-governance.md`
  - `06-jumpcloud-integration.md`
  - `07-dynamic-groups-and-access-governance.md`
  - `08-saml-sso-implementation.md`
  - `09-joiner-mover-leaver-process.md`
  - `10-audit-and-reporting.md`
  - `11-security-controls.md`
  - `12-testing-and-results.md`
- `scripts/`
  - `Invoke-JMLOnboarding.ps1`
  - `IAMAuditReport.ps1`
  - `Import_Employees.ps1`
  - `Service_Account_Creation.ps1`
- `data/`
  - `hr_newhires_sample.csv`
  - `hr_validation_test.csv`
- `reports/`
  - `active-directory/`
  - `jumpcloud/`
- `evidence/`
  - `01-active-directory/`
  - `02-powershell-automation/`
  - `03-service-account-governance/`
  - `04-jumpcloud-integration/`
  - `05-dynamic-groups/`
  - `06-saml-sso/`
  - `07-lifecycle-management/`
  - `08-audit-reports/`

## **13. Conclusion**

The Enterprise IAM Lifecycle Management Lab demonstrates the implementation of a hybrid identity environment that connects on-premises Active Directory with a cloud identity platform.

By combining PowerShell automation, directory synchronization, RBAC, dynamic groups, SAML federation, lifecycle management, service account governance, and audit reporting, the project illustrates how identity management processes can be structured to support organizational security and operational consistency.
