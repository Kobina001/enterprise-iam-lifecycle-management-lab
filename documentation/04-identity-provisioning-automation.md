# **04. Identity Provisioning Automation**

## **4.1 Overview**

This stage of the Enterprise Identity and Access Management (IAM) Lifecycle Management Lab focuses on automating employee onboarding using Windows PowerShell and Active Directory.

The objective was to replace repetitive manual account creation with a structured provisioning process that reads employee information from a CSV file, validates the records, creates accounts in the correct organizational units, assigns department security groups and records the outcome of each operation.

The automation was implemented using:

- **PowerShell** for identity provisioning.
- **Active Directory PowerShell module** for directory operations.
- **CSV** as the employee data source.
- **Active Directory Domain Services** as the target identity directory.
- **Domain password policy** to enforce password requirements.

The primary script developed for this stage is:

`Invoke-JMLOnboarding.ps1`

The script was designed to process multiple employee records in one execution while handling invalid input and provisioning failures without silently ignoring them.

## **4.2 Business Scenario**

The fictional organization has three departments: IT, Finance and Human Resources.

When new employees join, IT administrators need to create their directory accounts, place them in the correct department OU, populate their identity information and assign the appropriate security group.

Performing these activities manually for every employee can introduce errors, inconsistent account configuration and unnecessary administrative effort.

The onboarding automation addresses this by using a standardized employee data file and predefined department mappings.

The initial onboarding batch contained 15 synthetic employee records:

| Department | Number of employees | Target OU                 | Security group      |
| ---------- | ------------------- | ------------------------- | ------------------- |
| IT         | 5                   | `EnterpriseUsers/IT`      | `GRP_IT_Users`      |
| Finance    | 5                   | `EnterpriseUsers/Finance` | `GRP_Finance_Users` |
| HR         | 5                   | `EnterpriseUsers/HR`      | `GRP_HR_Staff`      |
| **Total**  | **15**              |                           |                     |

The employee records were distributed evenly across the three departments.

## **4.3 Project Directory Structure**

The PowerShell automation environment was organized under:

`C:\Enterprise-IAM-Lab`

The working directory structure was:

```
C:\Enterprise-IAM-Lab
│
├── scripts
│   └── Invoke-JMLOnboarding.ps1
│
├── data
│   └── hr_newhires_sample.csv
│
└── logs
    └── onboarding-log.csv
```

Each directory has a specific responsibility:

| Directory | Purpose                                 |
| --------- | --------------------------------------- |
| `scripts` | Stores the PowerShell automation script |
| `data`    | Stores the employee CSV input file      |
| `logs`    | Stores the provisioning execution log   |

This separation keeps the automation logic, input data and execution records organized and easier to maintain.

## **4.4 Employee CSV Data Source**

The onboarding script uses a CSV file named:

`hr_newhires_sample.csv`

The CSV represents an employee onboarding request supplied by the organization's HR function.

The file contains four employee attributes:

| CSV field    | Purpose                  |
| ------------ | ------------------------ |
| `FirstName`  | Employee's first name    |
| `LastName`   | Employee's last name     |
| `Department` | Employee's department    |
| `Email`      | Employee's email address |

The script generates the employee's username using the first and last names rather than requiring usernames to be manually entered into the CSV.

For example:

| First name | Last name | Generated username |
| ---------- | --------- | ------------------ |
| Ama        | Mensah    | `ama.mensah`       |
| Kofi       | Asare     | `kofi.asare`       |
| Akosua     | Owusu     | `akosua.owusu`     |

This approach provides a consistent username format across the employee population.

The CSV contains no employee passwords. Initial passwords are supplied securely during script execution rather than being stored in the employee data file.

## **4.5 Provisioning Workflow**

The script follows a structured onboarding sequence.

1. **Import employee records**

   Reads employee information from `hr_newhires_sample.csv`.
2. **Validate employee information**

   Checks that required fields are present and that the employee records contain acceptable values.
3. **Generate usernames**

   Generates lowercase usernames using the employee's first and last names.
4. **Check for duplicates**

   Checks for existing usernames and email addresses in Active Directory, as well as duplicate usernames and email addresses within the CSV.
5. **Resolve department placement**

   Maps each approved department to its corresponding Active Directory OU and security group.
6. **Create Active Directory accounts**

   Creates the employee accounts using the validated information.
7. **Configure initial passwords**

   Prompts for initial passwords securely and applies the requirement to change the password at the next logon.
8. **Assign department group membership**

   Adds each successfully provisioned employee to the appropriate department security group.
9. **Record the outcome**

   Writes successful and failed operations to the onboarding CSV log.
10. **Display an execution summary**

    Displays the number of input records, successful operations, failures, and preview operations.

The script does not grant Domain Admin membership as part of employee onboarding.

## **4.6 Department-to-OU and Group Mapping**

The script uses predefined department mappings to determine where each employee account should be created and which security group should be assigned.

| Department value | Target Active Directory OU                             | Assigned security group |
| ---------------- | ------------------------------------------------------ | ----------------------- |
| IT               | `OU=IT,OU=EnterpriseUsers,DC=asap,DC=corp,DC=com`      | `GRP_IT_Users`          |
| Finance          | `OU=Finance,OU=EnterpriseUsers,DC=asap,DC=corp,DC=com` | `GRP_Finance_Users`     |
| HR               | `OU=HR,OU=EnterpriseUsers,DC=asap,DC=corp,DC=com`      | `GRP_HR_Staff`          |

This mapping ensures that employees are not placed into arbitrary locations based on unrecognized department values.

For example, an employee whose department is Finance is created in the Finance OU and assigned to `GRP_Finance_Users`.

An unrecognized department, such as Marketing, is rejected rather than being automatically placed into one of the existing department OUs.

This is important because an incorrect OU or group assignment can lead to inappropriate access or inconsistent identity records.

## **4.7 Validation and Error Handling**

A key part of the implementation is ensuring that the script does not blindly create accounts from every row in the CSV.

The validation controls include:

| Validation control        | Expected behaviour                                                             |
| ------------------------- | ------------------------------------------------------------------------------ |
| Required-field validation | Rejects records with missing required information                              |
| Duplicate username check  | Prevents duplicate usernames within the CSV and against existing AD users      |
| Duplicate email check     | Detects duplicate email addresses within the CSV and against existing AD users |
| Department validation     | Rejects departments that do not have an approved OU and group mapping          |
| OU verification           | Checks that the target OUs exist                                               |
| Group verification        | Checks that the required department security groups exist                      |
| Existing account check    | Avoids creating an account when the username already exists                    |
| Error handling            | Records failures and continues processing subsequent records                   |

The implementation also distinguishes between validation failures and account-creation failures.

This distinction is useful because an employee record can be rejected before provisioning begins, or it can pass validation but fail during an Active Directory operation.

### **Preview mode**

The script supports the `-WhatIf` parameter.

This allows the administrator to preview the proposed onboarding operations without creating the employee accounts.

The preview can be executed using:

```
.\scripts\Invoke-JMLOnboarding.ps1 -WhatIf
```

The preview mode is useful before running a batch against the live directory because it allows the administrator to inspect the proposed operations first.

### **Validation test scenarios**

A separate test CSV, `hr_validation_test.csv`, was prepared to exercise the validation controls.

The test scenarios included:

| Test record                    | Condition                    | Expected result |
| ------------------------------ | ---------------------------- | --------------- |
| Test Employee — IT             | Duplicate username and email | Rejected        |
| Test Employee — Finance        | Duplicate username and email | Rejected        |
| Invalid Department — Marketing | Unsupported department       | Rejected        |
| Missing Email — HR             | Required email field missing | Rejected        |

The validation test was designed to run in preview mode so that no test accounts would be created.

These are the documented test scenarios and expected behaviours; they should only be described as successfully passed in the final test results if the corresponding execution evidence confirms that.

## **4.8 Password Handling**

The onboarding process uses the domain password policy configured in Active Directory.

The script prompts the administrator to provide an initial password for each employee during execution. The password is entered as a secure input rather than being stored in the employee CSV.

The script also configures newly created accounts to require a password change at the next logon.

This supports the principle that an administrator should not permanently control an employee's initial password.

The relevant domain password requirements include:

- Minimum password length of 12 characters.
- Password complexity enabled.
- Password history of 12 passwords.
- Maximum password age of 90 days.
- Minimum password age of one day.
- Reversible password encryption disabled.

A password that does not satisfy the domain policy can cause the corresponding account-creation operation to fail.

Passwords are not included in the onboarding log.

## **4.9 Provisioning Logs**

The script records provisioning outcomes in:

`C:\Enterprise-IAM-Lab\logs\onboarding-log.csv`

The log provides a record of what happened during each employee onboarding operation.

The documented log fields are:

| Field        | Description                                           |
| ------------ | ----------------------------------------------------- |
| `Timestamp`  | Date and time of the operation                        |
| `Username`   | Employee username                                     |
| `Email`      | Employee email address                                |
| `Department` | Employee department                                   |
| `Status`     | Operation outcome                                     |
| `Details`    | Additional information about the operation or failure |

The script uses the following outcome categories:

- `SUCCESS` — Account creation and department group assignment completed.
- `FAILED` — The employee's provisioning operation encountered an error.
- `WHATIF` — The operation was previewed without making directory changes.

This logging approach makes it possible to review individual employee outcomes without relying exclusively on the PowerShell console output.

It also provides a record that can be used when troubleshooting provisioning failures or reviewing administrative activity.

## **4.10 Execution and Verification**

The script was executed on the Windows Server 2022 domain controller, `DC01`, against the `asap.corp.com` domain.

The documented execution process included:

**1. Prepare the PowerShell session**

The script execution policy was temporarily adjusted for the current PowerShell process:

```
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This did not permanently change the machine's execution policy.

**2. Navigate to the project directory**

```
Set-Location C:\Enterprise-IAM-Lab
```

**3. Preview the onboarding operation**

```
.\scripts\Invoke-JMLOnboarding.ps1 -WhatIf
```

**4. Execute the onboarding process**

```
.\scripts\Invoke-JMLOnboarding.ps1
```

The script prompted for the initial password for each employee.

**5. Verify the created accounts**

The resulting employee accounts were checked in Active Directory, including their department information and account status.

The department security groups were also checked to confirm the corresponding membership assignments.

**6. Review the execution log**

The onboarding log was imported into PowerShell for inspection:

```
Import-Csv C:\Enterprise-IAM-Lab\logs\onboarding-log.csv |
Format-Table -AutoSize
```

The log was used to review the status and details of the provisioning operations.

## **4.11 Actual Execution Results**

14 accounts created successfully

The onboarding exercise processed 15 synthetic employee records.

The actual documented result was:

Employee records

# **15**

Successful accounts

# **14**

Failed accounts

# **1**

Success rate

# **93.3%**

14 successful

1 failed

### **Failed provisioning record**

The record that failed was:

| Attribute         | Value                                                       |
| ----------------- | ----------------------------------------------------------- |
| Employee username | `ama.mensah`                                                |
| Department        | IT                                                          |
| Failure reason    | Initial password did not satisfy the domain password policy |

The failure demonstrates why provisioning automation needs error handling and execution logging.

Rather than treating the entire batch as successful, the process recorded the unsuccessful operation while allowing the other employee records to be processed.

The resulting 14 successfully created employee identities were subsequently available for the JumpCloud Active Directory Import Agent integration. `ama.mensah` was not part of the imported employee population.

## **4.12 Security Considerations**

The onboarding implementation incorporates several identity-security practices.

**No passwords in CSV files**

Employee data files contain identity attributes, not initial passwords.

**No passwords in execution logs**

The onboarding log records operational outcomes without recording employee passwords.

**Duplicate prevention**

The script checks for duplicate usernames and email addresses to reduce the risk of conflicting identity records.

**Controlled department mapping**

Only approved departments are mapped to the predefined OUs and security groups.

**Least privilege**

The onboarding process does not automatically grant Domain Admin privileges.

**Preview before execution**

The `-WhatIf` parameter provides a way to review proposed operations before making directory changes.

**Failure visibility**

Provisioning errors are recorded rather than silently ignored.

These controls help make the onboarding process more predictable, auditable, and manageable.

## **4.13 Evidence **

| Evidence                                   | Purpose                                                                                  |
| ------------------------------------------ | ---------------------------------------------------------------------------------------- |
| Employee CSV screenshot                    | Shows the 15 synthetic employee records                                                  |
| PowerShell script screenshot               | Shows the onboarding automation implementation                                           |
| Preview execution screenshot               | Demonstrates the `-WhatIf` functionality                                                 |
| Execution summary screenshot               | Shows the actual provisioning result                                                     |
| Active Directory user inventory screenshot | Demonstrates the created employee accounts                                               |
| Department group membership screenshots    | Demonstrate department-based group assignments                                           |
| Onboarding log screenshot                  | Shows recorded successes and failures                                                    |
| Failed account screenshot or log entry     | Demonstrates the `ama.mensah` password-policy failure                                    |
| Validation test evidence                   | Shows the results of duplicate, missing-field, and invalid-department tests, if captured |


## **4.14 Summary**

The identity provisioning stage introduced PowerShell automation into the Active Directory environment.

The `Invoke-JMLOnboarding.ps1` script reads employee information from a CSV file, validates the records, generates usernames, checks for duplicates, maps departments to their corresponding OUs and security groups, creates accounts, configures initial passwords, and records execution outcomes.

The onboarding exercise processed 15 synthetic employee records. Fourteen accounts were successfully created, while `ama.mensah` failed because its initial password did not satisfy the domain password policy.

The implementation demonstrates how PowerShell can reduce repetitive identity administration, improve provisioning consistency, and provide an auditable record of onboarding operations.

It also establishes the foundation for the subsequent hybrid identity integration with JumpCloud.

**Next document: 05. Service Account Governance**

That document will cover the three service accounts, ownership and purpose metadata, group classification, interactive logon restrictions, least-privilege considerations, and the password-expiration exception for `svc_jc_adsync`.
