# **10. Audit and Reporting**

## **10.1 Overview**

This stage implemented PowerShell-based auditing and reporting for the Active Directory environment.

The objective was to create a repeatable way to collect identity, group, privilege, account-status, password-policy and Group Policy information from the domain and export the results into CSV files.

The audit was performed against the lab's Active Directory domain, `asap.corp.com`, using the PowerShell script:

`Get-IAMAuditReport.ps1`

The completed exercise generated **13 CSV reports**. These reports provide a structured snapshot of the directory environment and support reviews of account governance, privileged access, group membership, and directory configuration.


## **10.2 Audit Environment**

| Component                   | Configuration            |
| --------------------------- | ------------------------ |
| Domain controller           | `DC01`                   |
| Operating system            | Windows Server 2022      |
| Active Directory domain     | `asap.corp.com`          |
| Audit method                | PowerShell               |
| Audit script                | `Get-IAMAuditReport.ps1` |
| Report format               | CSV                      |
| Number of generated reports | 13                       |

The script uses the Active Directory PowerShell module to query directory objects and policy information. It also uses the Group Policy module to collect Group Policy Object inventory where that module is available.


## **10.3 Audit Script**

The audit script was developed to collect information from the existing domain rather than rely on manually prepared sample data.

Its reporting scope includes:

- Active Directory user accounts.
- Service accounts.
- Security groups and group membership.
- Privileged group membership.
- Disabled accounts.
- Accounts with no recorded logon activity within the 90-day review window.
- User accounts with missing attributes.
- Organizational units.
- Domain password policy.
- Fine-grained password policies.
- Group Policy Objects.
- A consolidated audit summary.

The script organizes the collected information into separate CSV reports. This makes it easier to review specific areas of the directory without having to interpret one large export.

## **10.4 The 13 Audit Reports**

The completed audit generated the following reports:

| No. | Report filename                            | Audit purpose                                                               |
| --- | ------------------------------------------ | --------------------------------------------------------------------------- |
| 01  | `01-AD-User-Inventory.csv`                 | Provides an inventory of Active Directory user accounts.                    |
| 02  | `02-AD-Service-Account-Inventory.csv`      | Identifies service accounts for governance and review.                      |
| 03  | `03-AD-Group-Inventory.csv`                | Lists Active Directory groups.                                              |
| 04  | `04-AD-Group-Membership.csv`               | Records direct group membership relationships.                              |
| 05  | `05-AD-Privileged-Group-Membership.csv`    | Reviews privileged group membership, including nested membership expansion. |
| 06  | `06-AD-Disabled-Accounts.csv`              | Identifies disabled user accounts.                                          |
| 07  | `07-AD-Inactive-Accounts-90-Days.csv`      | Identifies accounts with no recorded logon within the 90-day review window. |
| 08  | `08-AD-Missing-Attributes.csv`             | Identifies user records with missing attributes.                            |
| 09  | `09-AD-OU-Inventory.csv`                   | Lists the domain's organizational units.                                    |
| 10  | `10-AD-Domain-Password-Policy.csv`         | Records the domain password and account lockout policy settings.            |
| 11  | `11-AD-Fine-Grained-Password-Policies.csv` | Reports fine-grained password policies configured in the domain.            |
| 12  | `12-AD-GPO-Inventory.csv`                  | Inventories Group Policy Objects.                                           |
| 13  | `13-AD-Audit-Summary.csv`                  | Consolidates key counts and audit information into one summary.             |

## **10.5 Report Generation**

The audit was executed on `DC01` using an elevated PowerShell session.

The execution procedure documented for the project was:

1. Open PowerShell as Administrator on `DC01`.
2. Navigate to the directory containing `Get-IAMAuditReport.ps1`.
3. Temporarily allow script execution for the current PowerShell process.
4. Run the audit script.
5. Review the generated report directory and CSV files.

The commands were:

```
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

cd C:\Enterprise-IAM-Lab\scripts

.\Get-IAMAuditReport.ps1
```

The reports were organized in a timestamped directory under:

```
Enterprise-IAM-Lab
└── reports
    └── AD-Evidence
        └── YYYYMMDD-HHMMSS
            ├── 01-AD-User-Inventory.csv
            ├── 02-AD-Service-Account-Inventory.csv
            ├── 03-AD-Group-Inventory.csv
            ├── 04-AD-Group-Membership.csv
            ├── 05-AD-Privileged-Group-Membership.csv
            ├── 06-AD-Disabled-Accounts.csv
            ├── 07-AD-Inactive-Accounts-90-Days.csv
            ├── 08-AD-Missing-Attributes.csv
            ├── 09-AD-OU-Inventory.csv
            ├── 10-AD-Domain-Password-Policy.csv
            ├── 11-AD-Fine-Grained-Password-Policies.csv
            ├── 12-AD-GPO-Inventory.csv
            └── 13-AD-Audit-Summary.csv
```

The timestamp represents the audit run, helping distinguish one collection of reports from another.

## **10.6 Audit Review and Interpretation**

The reports support several practical IAM governance reviews.

**User and service-account inventory**

The user inventory provides a view of the directory's employee identities. The separate service-account inventory makes it easier to identify non-human accounts and review their ownership and purpose.

**Group membership and privileged access**

The group inventory and membership reports help administrators understand how access is organized. The privileged-group report provides a focused view of privileged membership, including nested membership expansion.

This is particularly important when reviewing whether users have been granted administrative access unnecessarily.

**Disabled and inactive accounts**

The disabled-account report helps identify accounts that are no longer enabled. The 90-day inactivity report provides a starting point for reviewing potentially dormant accounts.

An account appearing in an inactivity report should not automatically be deleted or disabled. Its status should be investigated and confirmed with the relevant account owner or administrator.

**Missing user attributes**

The missing-attributes report helps identify incomplete directory records. Missing department or other identity information can affect dynamic group membership, access assignment, reporting, and lifecycle processes.

**Password policies and Group Policy Objects**

The password-policy report provides visibility into the domain's password and account lockout settings. The fine-grained password-policy report provides information about any additional password policies configured in Active Directory.

The GPO inventory provides a list of Group Policy Objects, helping administrators understand which policies exist in the domain.

## **10.7 Important Technical Limitations**

The reports must be interpreted within the limits of the information collected.

1\. **LastLogonDate is not a complete authentication history.** Active Directory's `LastLogonDate` is an approximate replicated timestamp. It should not be treated as an exact record of every authentication event.

2\. **Direct and nested group membership are different.** The standard group-membership report records direct membership relationships, while the privileged-group report expands nested membership for its privileged-access review.

3\. **Service-account identification uses defined criteria.** The service-account report identifies accounts located in the `ServiceAccounts` OU or using the `svc_` username prefix.

4\. **GPO inventory is not a full policy export.** The GPO report inventories Group Policy Objects and their metadata; it does not export every individual setting contained in each policy.

5\. **Active Directory reports do not establish JumpCloud authentication history.** JumpCloud user states and SSO authentication events require separate JumpCloud exports or activity records. They should not be inferred from the AD reports.

## **10.8 Relationship to the Wider IAM Architecture**

The audit stage complements the other components of the lab.

| Previous implementation    | How the audit supports it                                                                      |
| -------------------------- | ---------------------------------------------------------------------------------------------- |
| Active Directory design    | Provides visibility into users, groups, and OUs.                                               |
| PowerShell provisioning    | Helps review provisioned accounts and their attributes.                                        |
| Service-account governance | Supports service-account inventory and review.                                                 |
| JumpCloud integration      | Provides the on-premises identity evidence that complements cloud-directory records.           |
| Dynamic groups             | Helps identify missing or incorrect department attributes that could affect membership.        |
| SAML SSO                   | Provides directory-side identity and group information; it does not replace SSO event logging. |
| JML lifecycle management   | Helps review disabled accounts and account status after lifecycle changes.                     |

This creates a connection between identity administration and identity oversight: the same environment used to provision and manage identities can also be inspected through repeatable audit reporting.

## **10.9 Stage Outcome**

The audit and reporting implementation produced:

- A PowerShell script named `Get-IAMAuditReport.ps1`.
- Thirteen CSV reports covering Active Directory identities, groups, privileges, account status, policies, and configuration.
- A consolidated audit summary.
- A structured collection of evidence suitable for further review and sanitization.

13 audit reports generated

The completed exercise demonstrated how PowerShell can be used to collect and organize directory information for IAM governance and administrative review.
