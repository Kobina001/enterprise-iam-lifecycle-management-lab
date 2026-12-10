# **05. Service Account Governance**

## **1. Overview**

This stage of the Enterprise IAM Lifecycle Management Lab focused on establishing governance controls for non-human identities in Active Directory.

Service accounts are used by applications, infrastructure services, integrations, and automated processes. Unlike ordinary employee accounts, they are not associated with an individual employee's daily interactive access. They therefore require separate management controls to reduce the risk of unauthorized access, excessive privileges, and misuse.

Three dedicated service accounts were created in the `asap.corp.com` Active Directory domain. Each account was assigned a specific purpose, an ownership description, and appropriate restrictions.

The implementation focused on:

- Separating service identities from employee accounts.
- Recording account ownership and purpose.
- Group-based classification of service accounts.
- Applying least-privilege principles.
- Restricting interactive logon.
- Applying an integration-specific password-expiration exception.
- Delegating only the required Active Directory permissions to the JumpCloud integration account.

## **2. Service Account Inventory**

Three service accounts were created for the lab.

| Service Account | Purpose                                 | Assigned Owner                 |
| --------------- | --------------------------------------- | ------------------------------ |
| `svc_jc_adsync` | JumpCloud Active Directory Integration  | IT Operations                  |
| `svc_app01`     | Enterprise application service identity | Application Support            |
| `svc_backup01`  | Enterprise backup service identity      | Infrastructure and Backup Team |

Each account was created as a separate Active Directory identity rather than reusing an employee's account.

The accounts were configured with descriptive metadata identifying their owner and purpose. This makes it easier for administrators to understand why an account exists and which operational function is responsible for it.

## **3. Active Directory Organizational Structure**

A dedicated `ServiceAccounts` Organizational Unit was used to separate non-human identities from ordinary employee accounts.

The resulting directory structure was:

```
asap.corp.com
│
├── EnterpriseUsers
│   ├── IT
│   ├── Finance
│   └── HR
│
├── SecurityGroups
│   ├── GRP_IT_Admins
│   ├── GRP_IT_Users
│   ├── GRP_Finance_Users
│   ├── GRP_HR_Staff
│   └── GRP_ServiceAccounts
│
└── ServiceAccounts
    ├── svc_jc_adsync
    ├── svc_app01
    └── svc_backup01
```

This structure provides a clear separation between:

- Employee identities, which are organized by department.
- Security groups, which are used for access classification and management.
- Service identities, which are maintained independently of employee accounts.

Keeping service accounts in a dedicated OU also makes it easier to locate, review, and apply appropriate administrative controls to them.

## **4. Service Account Classification Group**

A dedicated Active Directory security group named `GRP_ServiceAccounts` was created.

The group was configured as a Global Security group and used to classify the three service accounts.

Its purpose is to provide a central way to identify service identities when applying governance controls and performing account reviews.

**Important:** Membership in `GRP_ServiceAccounts` does not automatically grant administrative privileges. It is an inventory and classification group, not a privileged access group.

The three service accounts were added to this group.

## **5. Ownership and Purpose Metadata**

Each service account was assigned a description containing its owner and operational purpose.

The descriptions followed this structure:

```
Owner: [Assigned Owner] | Purpose: [Account Purpose] | Managed service identity
```

For example, the JumpCloud integration account was identified as belonging to IT Operations and serving the JumpCloud Active Directory Integration.

Recording ownership and purpose provides important governance information. If an account is discovered during an audit, an administrator can identify its intended use and the team responsible for it without having to investigate the account from scratch.

This also supports future service-account reviews, where accounts can be assessed to determine whether they are still required and whether their assigned permissions remain appropriate.

## **6. Least-Privilege Access Controls**

The service accounts were designed around the principle of least privilege.

Creating an account with a service-related name does not justify granting it administrative access. Each account should receive only the permissions required by its actual operational function.

The initial privilege model was:

| Account         | Intended Access                                                         | Privileges Not Granted Automatically         |
| --------------- | ----------------------------------------------------------------------- | -------------------------------------------- |
| `svc_jc_adsync` | Standard AD account with specifically delegated integration permissions | Domain Admin, Enterprise Admin               |
| `svc_app01`     | Basic service identity                                                  | Unnecessary domain or application privileges |
| `svc_backup01`  | Basic service identity                                                  | Backup Operators, Domain Admin               |

The service accounts were not intended to be members of the following privileged groups:

- Domain Admins
- Enterprise Admins
- Administrators
- Account Operators
- Backup Operators

In particular, `svc_jc_adsync` was not made a Domain Admin simply to simplify the JumpCloud integration.

Instead, its required permissions were investigated and delegated separately during the JumpCloud integration stage.

## **7. Interactive Logon Restrictions**

Service accounts should not be used as ordinary employee desktop accounts.

To enforce this separation, a Group Policy Object was configured to restrict interactive logon for members of `GRP_ServiceAccounts`.

The policy was named:

`GPO-Deny-Interactive-Logon-ServiceAccounts`

Two user-right assignments were configured.

| User Right Assignment                       | Configuration                         |
| ------------------------------------------- | ------------------------------------- |
| Deny log on locally                         | Applied to `ASAP\GRP_ServiceAccounts` |
| Deny log on through Remote Desktop Services | Applied to `ASAP\GRP_ServiceAccounts` |

The policy was linked at the domain level so that it could apply to domain computers, including `DC01` and `CLIENT01`.

### **7.1 Logon Rights Deliberately Left Unrestricted**

The following restrictions were deliberately not configured:

- Deny log on as a service.
- Deny log on as a batch job.
- Deny access to this computer from the network.

These rights were left unrestricted because service accounts may need to perform legitimate background operations, authenticate over the network or run scheduled tasks.

Applying unnecessary restrictions could interfere with the operation of services that depend on these accounts.

### **7.2 Group Policy Application**

The policy was refreshed on both domain computers using:

```
gpupdate /force
```

Policy application was checked using:

```
gpresult /r
```

The expected policy name in the resulting Group Policy information was:

`GPO-Deny-Interactive-Logon-ServiceAccounts`

The effective user-right assignments were also intended to be checked for conflicting policy configurations.

## **8. Service Account Password Management**

Each service account was initially created with an individual password.

The initial account configuration used:

- A unique password for each account.
- Passwords meeting the domain password policy.
- `ChangePasswordAtLogon` set to `False`.
- `PasswordNeverExpires` initially set to `False`.

The initial password-expiration configuration was subsequently adjusted for the JumpCloud integration account after reviewing the integration requirements.

### **8.1 JumpCloud Integration Account Exception**

The `svc_jc_adsync` account received a specific password-expiration exception.

Its configuration was changed to:

```
Set-ADUser svc_jc_adsync -PasswordNeverExpires $true
```

This exception was applied specifically to the JumpCloud Active Directory Import Agent service identity. It was not applied to all three service accounts.

The reason for the exception was to support the integration's documented account requirements.

However, setting a password to never expire does not eliminate the need for password management. The account requires periodic manual password rotation and review.

The exception was treated as a documented operational decision rather than a general password-management practice.

## **9. JumpCloud Integration Permissions**

The `svc_jc_adsync` account was later used by the JumpCloud Active Directory Import Agent.

Rather than granting it broad administrative privileges, specific permissions were delegated.

The integration required two categories of permissions.

### **9.1 Read Access to Employee Information**

Read access was delegated to `svc_jc_adsync` over the `EnterpriseUsers` OU.

The delegated permission was:

\- Read all user information.

This allowed the integration identity to read the employee information within the selected user container.

### **9.2 Directory Replication Permissions**

The following permissions were also assigned at the domain level:

- Replicating Directory Changes.
- Replicating Directory Changes All.

These permissions were configured separately from ordinary read access.

The account was not granted Full Control over the domain and was not added to Domain Admins.

### **9.3 Integration Scope Separation**

The JumpCloud integration also used a separate security group:

`GG_JumpCloud_ADI_Import`

This group controlled which employee identities were selected for import into JumpCloud.

It served a different purpose from `GRP_ServiceAccounts`:

| Group                     | Purpose                                                       |
| ------------------------- | ------------------------------------------------------------- |
| `GRP_ServiceAccounts`     | Classifies and identifies service accounts                    |
| `GG_JumpCloud_ADI_Import` | Defines the employee identities selected for JumpCloud import |

The separation prevents service-account classification from being confused with the integration's employee import scope.

## **10. Verification and Auditability**

The service-account configuration included verification checks to confirm account placement, group membership, password settings and privileged group membership.

The following PowerShell commands were used as verification procedures.

### **10.1 Verify the Service Accounts**

```
Get-ADUser -Filter 'SamAccountName -like "svc_*"' `
-SearchBase "OU=ServiceAccounts,DC=asap,DC=corp,DC=com" `
-Properties Description,Enabled,PasswordNeverExpires,PasswordLastSet |
Select-Object Name,SamAccountName,Enabled,PasswordNeverExpires,PasswordLastSet,Description |
Format-Table -Wrap -AutoSize
```

This retrieves the service accounts and their relevant account properties.

### **10.2 Verify Service Account Group Membership**

```
Get-ADGroupMember -Identity "GRP_ServiceAccounts" |
Select-Object Name,SamAccountName,ObjectClass
```

The expected membership consists of the three service accounts.

### **10.3 Verify Domain Admin Membership**

```
Get-ADGroupMember -Identity "Domain Admins" |
Select-Object Name,SamAccountName
```

### **10.4 Verify the JumpCloud Integration Account**

```
Get-ADUser svc_jc_adsync -Properties `
Enabled,Description,PasswordNeverExpires,PasswordLastSet |
Select-Object Name,SamAccountName,Enabled,Description,
PasswordNeverExpires,PasswordLastSet
```

This allows the administrator to inspect the integration account's status and password-expiration configuration.

## **11. Security Evidence**

The service-account governance stage has an associated evidence collection covering the account configuration and applied controls.

The following evidence items are relevant:

| Evidence                         | What It Demonstrates                                    |
| -------------------------------- | ------------------------------------------------------- |
| ServiceAccounts OU screenshot    | Separation of service identities from employee accounts |
| Service account inventory        | The three dedicated accounts and their descriptions     |
| `GRP_ServiceAccounts` membership | Classification of the service identities                |
| Password properties              | Individual password and expiration configurations       |
| Group Policy configuration       | The two interactive logon restrictions                  |
| `gpresult` output                | Group Policy application                                |
| Domain Admins membership         | Absence of service accounts from Domain Admins          |


Repository location:

```
evidence/
└── 03-service-account-governance/
    ├── service-accounts-ou.png
    ├── service-account-inventory.png
    ├── service-account-group-membership.png
    ├── service-account-password-settings.png
    ├── interactive-logon-restrictions.png
    ├── group-policy-application.png
    └── domain-admins-membership.png
```


## **12. Security Considerations and Limitations**

The implementation demonstrates several important service-account governance practices:

1. **Dedicated identities:** Each service has its own account rather than sharing an employee identity.
2. **Account ownership:** The descriptions identify the responsible team and purpose.
3. **Central classification:** A dedicated security group makes service accounts easier to identify.
4. **Least privilege:** Administrative privileges are not granted automatically.
5. **Interactive access restrictions:** Local and Remote Desktop interactive logon are denied to the service-account group.
6. **Controlled password exception:** The JumpCloud integration account has a documented password-expiration exception with manual rotation requirements.
7. **Scoped integration permissions:** The JumpCloud account receives specific delegated permissions rather than broad domain administration rights.
8. **Auditability:** Account properties and group memberships can be inspected through Active Directory and included in audit reporting.

The lab does not implement a dedicated privileged access management platform or automated service-account password rotation. The JumpCloud integration account's password rotation remains a manual operational responsibility.


## **13. Conclusion**

The Service Account Governance stage established a separate management structure for non-human identities within the Active Directory environment.

Three dedicated service accounts were created, assigned ownership and purpose metadata, and classified through a dedicated security group. Interactive logon restrictions were configured through Group Policy, and unnecessary administrative privileges were avoided.

The most significant integration-related control was the configuration of `svc_jc_adsync`. Instead of granting the account Domain Admin privileges, specific read and directory replication permissions were delegated to support the JumpCloud Active Directory Import Agent.
