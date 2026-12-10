# **03. Active Directory Design**

## **3.1 Overview**

Active Directory Domain Services (AD DS) provides the on-premises identity foundation for this lab. It is responsible for managing domain user accounts, organizational units, security groups, authentication and domain-level security policies.

The environment represents a fictional organization with three departments:

- Information Technology (IT)
- Finance
- Human Resources (HR)

The Active Directory domain is `asap.corp.com`, hosted on a Windows Server 2022 domain controller named `DC01`. A Windows 10 workstation named `CLIENT01` is joined to the domain to represent an employee workstation.

The directory structure separates employee identities, security groups, and service accounts. This provides a foundation for role-based access control, automated identity provisioning, service-account governance and integration with JumpCloud.

All employee identities used in the lab are synthetic test accounts.


## **3.2 Domain and Infrastructure Configuration**

| Component               | Configuration                    |
| ----------------------- | -------------------------------- |
| Domain controller       | `DC01`                           |
| Server operating system | Windows Server 2022              |
| Active Directory domain | `asap.corp.com`                  |
| NetBIOS domain name     | `ASAP`                           |
| Directory service       | Active Directory Domain Services |
| DNS                     | Windows Server DNS               |
| Client workstation      | `CLIENT01`                       |
| Client operating system | Windows 10                       |
| Virtualization platform | VMware Workstation               |
| Network mode            | NAT                              |

`DC01` hosts Active Directory Domain Services and DNS. `CLIENT01` is connected to the same VMware NAT network and joined to the `asap.corp.com` domain.

The workstation uses the domain controller for DNS resolution so that it can locate and communicate with the domain services required for domain authentication.

## **3.3 Active Directory Organizational Unit Structure**

The directory uses a custom OU hierarchy to separate employee accounts, security groups, and non-human service identities.

```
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

The custom OUs were created under the domain using Active Directory Users and Computers.

### **OU design and purpose**

| Organizational Unit       | Purpose                                             |
| ------------------------- | --------------------------------------------------- |
| `EnterpriseUsers`         | Parent OU for ordinary employee identities          |
| `EnterpriseUsers/IT`      | Contains IT department user accounts                |
| `EnterpriseUsers/Finance` | Contains Finance department user accounts           |
| `EnterpriseUsers/HR`      | Contains Human Resources user accounts              |
| `SecurityGroups`          | Contains the lab's Active Directory security groups |
| `ServiceAccounts`         | Contains dedicated non-human service identities     |

The `EnterpriseUsers` OU provides a common location for employee accounts while its child OUs separate employees by department.

The `SecurityGroups` OU keeps access-control groups separate from user accounts. The `ServiceAccounts` OU separates non-human identities from ordinary employees.

The default Active Directory containers, including `Users`, `Computers` and `Domain Controllers`, were left in place rather than repurposed for the custom structure. The custom OU structure was also configured with protection against accidental deletion during creation.

## **3.4 Active Directory Security Groups**

The lab uses Global Security groups to organize identities according to department and administrative responsibility.

The groups are stored in the `SecurityGroups` OU.

| Security Group        | Purpose                                               |
| --------------------- | ----------------------------------------------------- |
| `GRP_IT_Admins`       | Represents authorized IT administrative users         |
| `GRP_IT_Users`        | Represents ordinary IT department users               |
| `GRP_Finance_Users`   | Represents Finance department users                   |
| `GRP_HR_Staff`        | Represents Human Resources users                      |
| `GRP_ServiceAccounts` | Identifies and classifies designated service accounts |

The four initial employee-related groups were created with:

- **Group scope:** Global
- **Group type:** Security

`GRP_ServiceAccounts` was subsequently introduced as an inventory and classification group for non-human identities. Membership in this group does not itself grant administrative privileges.

### **Role-based access control approach**

The lab follows a group-based access-control model.

Instead of assigning permissions directly to individual employee accounts, users are placed into groups that represent their department or responsibility.

For example:

- IT employees are associated with `GRP_IT_Users`.
- Finance employees are associated with `GRP_Finance_Users`.
- HR employees are associated with `GRP_HR_Staff`.
- Authorized IT administrative users are represented by `GRP_IT_Admins`.

This makes access administration easier to manage and review. When an employee joins or changes departments, their group membership can be updated instead of manually changing permissions across multiple resources.

`GRP_IT_Admins` represents an administrative role; membership in it does not automatically make a user a member of the Domain Admins group.

## **3.5 Domain Password Policy**

The domain password policy was configured through Group Policy Management in the **Default Domain Policy**.

The settings are located under:

`Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy`

The following configuration was applied:

| Password policy                             | Configured value |
| ------------------------------------------- | ---------------- |
| Enforce password history                    | 12 passwords     |
| Maximum password age                        | 90 days          |
| Minimum password age                        | 1 day            |
| Minimum password length                     | 12 characters    |
| Password must meet complexity requirements  | Enabled          |
| Store passwords using reversible encryption | Disabled         |

These settings establish the domain's password requirements and help prevent users from repeatedly reusing recent passwords.

The policy also affected the PowerShell onboarding exercise: one employee record, `ama.mensah`, failed because its supplied initial password did not satisfy the domain password policy.

## **3.6 Account Lockout Policy**

The domain account lockout policy was configured in the same Default Domain Policy.

Configuration path:

`Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Account Lockout Policy`

The configured values are:

| Account lockout policy              | Configured value   |
| ----------------------------------- | ------------------ |
| Account lockout threshold           | 5 invalid attempts |
| Account lockout duration            | 15 minutes         |
| Reset account lockout counter after | 15 minutes         |

The purpose of this policy is to limit repeated unsuccessful authentication attempts against domain accounts.

The lockout threshold determines how many invalid attempts trigger a lockout. The duration determines how long the account remains locked before it can automatically become available again. The counter-reset interval determines when the unsuccessful-attempt count is reset.

These are domain-level account policies rather than settings intended to be managed separately on each workstation.

## **3.7 Employee Identity Attributes and Placement**

Employee accounts are organized according to their department.

| Department | Active Directory location | Department group    |
| ---------- | ------------------------- | ------------------- |
| IT         | `EnterpriseUsers/IT`      | `GRP_IT_Users`      |
| Finance    | `EnterpriseUsers/Finance` | `GRP_Finance_Users` |
| HR         | `EnterpriseUsers/HR`      | `GRP_HR_Staff`      |

Employee records use directory attributes to describe the identity and its organizational context.

The lab's employee-account configuration includes information such as:

- First name and last name
- Display name
- User logon name
- Department
- Job title
- Email address, where supplied in the employee record
- Account status
- Security-group membership

For example, the initial IT test identity was configured with:

| Attribute        | Value              |
| ---------------- | ------------------ |
| First name       | Kwame              |
| Last name        | Mensah             |
| Full name        | Kwame Mensah       |
| User logon name  | `kwame.mensah`     |
| Department       | IT                 |
| Job title        | IT Support Analyst |
| Department group | `GRP_IT_Users`     |

The account was created in the IT OU, assigned to the IT security group, and configured to require a password change at the next logon.

The same general organizational approach was used for employee identities in Finance and HR.

## **3.8 Service Account Placement**

Non-human identities are kept separate from employee accounts.

The lab uses a dedicated `ServiceAccounts` OU containing three service identities:

| Service account | Purpose                                 | Recorded owner                 |
| --------------- | --------------------------------------- | ------------------------------ |
| `svc_jc_adsync` | JumpCloud Active Directory Integration  | IT Operations                  |
| `svc_app01`     | Enterprise application service identity | Application Support            |
| `svc_backup01`  | Enterprise backup service identity      | Infrastructure and Backup Team |

The accounts are also classified through membership in `GRP_ServiceAccounts`.

This separation makes it easier to identify service identities during administrative reviews and audit reporting. It also avoids mixing application and integration identities with ordinary employee accounts.

The service-account governance controls are documented in **05. Service Account Governance**.

## **3.9 Active Directory Design Principles**

The directory structure was built around the following principles:

**1. Separation of identities**

Employee accounts, security groups and service accounts are organized in separate OUs. This makes the directory easier to navigate and manage.

**2. Department-based organization**

Employee identities are placed in OUs corresponding to their departments. This supports consistent identity administration and department-based provisioning.

**3. Group-based access management**

Security groups represent department membership and administrative responsibilities. Access can therefore be managed through group membership rather than assigning permissions individually to every user.

**4. Least privilege**

Administrative responsibility is represented separately from ordinary IT department membership. The `GRP_IT_Admins` group does not automatically grant Domain Admin privileges.

**5. Consistent identity attributes**

Department and other employee attributes provide organizational information that can be used by provisioning automation and downstream identity services.

**6. Separation of human and non-human identities**

Service accounts are maintained in their own OU and classified separately from employee identities.

**7. Centralized domain security policies**

Password and account lockout policies are configured at the domain level through Group Policy Management.

## **3.10 Verification and Evidence**

| Evidence                              | What it demonstrates                                          |
| ------------------------------------- | ------------------------------------------------------------- |
| Domain overview screenshot            | The `asap.corp.com` domain is present in Active Directory     |
| Domain Controllers screenshot         | `DC01` is registered as the domain controller                 |
| DNS screenshot                        | The domain's forward lookup zone exists                       |
| OU hierarchy screenshot               | The custom OU structure is present                            |
| Security Groups screenshot            | The department and administrative groups exist                |
| Service Accounts screenshot           | The service identities are separated into their own OU        |
| Group membership screenshots          | Department users are assigned to the relevant security groups |
| Default Domain Policy screenshot      | Password policy settings                                      |
| Account Lockout Policy screenshot     | Lockout threshold, duration, and reset interval               |
| CLIENT01 domain-membership screenshot | The Windows 10 workstation is joined to the domain            |

Repository location:

```
evidence/
└── 01-active-directory/
    ├── 01-domain-overview.png
    ├── 02-domain-controller.png
    ├── 03-dns-configuration.png
    ├── 04-ou-hierarchy.png
    ├── 05-security-groups.png
    ├── 06-service-accounts-ou.png
    ├── 07-group-membership.png
    ├── 08-password-policy.png
    ├── 09-account-lockout-policy.png
    └── 10-client-domain-membership.png
```


## **3.11 Design Limitations**

This is a controlled lab environment designed to demonstrate Active Directory administration and IAM concepts. It is not a complete production enterprise directory deployment.

The implementation demonstrates:

- A single-domain Active Directory environment.
- A single domain controller.
- Department-based OU organization.
- Security-group-based access management.
- Domain-level password and account lockout policies.
- Separation of employee and service identities.
- Integration preparation for hybrid identity management.

A production deployment would require additional design and operational controls, including domain-controller redundancy, formal privileged-access management, documented recovery procedures, change management, monitoring and more extensive access reviews.

The lab does not claim to implement those additional capabilities.

## **3.12 Summary**

The Active Directory environment establishes the on-premises identity foundation for the Enterprise IAM Lifecycle Management Lab.

Windows Server 2022 was configured as the domain controller for `asap.corp.com`, with DNS supporting domain operations. A Windows 10 workstation was joined to the domain.

The custom OU hierarchy separates IT, Finance, and HR employee identities from security groups and service accounts. Global Security groups provide the foundation for department-based access management and administrative-role separation.

Domain password and account lockout policies establish baseline authentication controls. The directory structure also supports PowerShell-based provisioning, service-account governance, JumpCloud integration, lifecycle management, and audit reporting.

This Active Directory design serves as the authoritative on-premises identity foundation for the hybrid IAM architecture.
