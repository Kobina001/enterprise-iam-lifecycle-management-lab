# **11. Security Controls**

## **11.1 Overview**

Security controls were implemented throughout the Enterprise IAM Lifecycle Management Lab to protect identities, restrict unnecessary access and support secure identity administration.

Rather than relying on a single security mechanism, the project applied controls across Active Directory, PowerShell automation, service-account governance, JumpCloud integration, dynamic groups, SAML authentication and identity lifecycle management.

The main security objectives were to:

- Enforce password and account lockout policies.
- Apply least-privilege principles to administrative and integration accounts.
- Separate employee identities from service identities.
- Restrict unnecessary interactive access.
- Maintain a defined authoritative identity source.
- Control access through group membership.
- Synchronize identity lifecycle changes between Active Directory and JumpCloud.
- Generate audit reports to support identity governance.

The lab uses synthetic identities and a controlled virtual environment. These controls demonstrate practical IAM security concepts but should not be interpreted as a complete production security baseline.

## **11.2 Active Directory Password Security**

Active Directory was configured with a domain password policy through the Default Domain Policy.

The following settings were implemented:

| Password Control        | Configured Value |
| ----------------------- | ---------------- |
| Minimum password length | 12 characters    |
| Password history        | 12 passwords     |
| Maximum password age    | 90 days          |
| Minimum password age    | 1 day            |
| Password complexity     | Enabled          |
| Reversible encryption   | Disabled         |

These settings establish baseline password requirements for domain accounts.

Password complexity helps prevent the use of weak passwords, while password history reduces immediate password reuse. Disabling reversible encryption avoids storing passwords in a reversibly encrypted form.

## **11.3 Account Lockout Policy**

An account lockout policy was configured to reduce the risk of repeated password-guessing attempts.

| Account Lockout Control             | Configured Value   |
| ----------------------------------- | ------------------ |
| Account lockout threshold           | 5 invalid attempts |
| Account lockout duration            | 15 minutes         |
| Reset account lockout counter after | 15 minutes         |

This configuration temporarily locks an account after repeated unsuccessful authentication attempts.

It provides a basic defensive measure against password guessing while allowing accounts to become available again after the configured lockout period.

## **11.4 Least-Privilege Access Management**

The project used role- and department-based security groups to organize access rather than granting administrative permissions directly to every user.

The following Active Directory groups were established:

| Security Group        | Intended Purpose                             |
| --------------------- | -------------------------------------------- |
| `GRP_IT_Admins`       | IT administrative access classification      |
| `GRP_IT_Users`        | IT department user access                    |
| `GRP_Finance_Users`   | Finance department access                    |
| `GRP_HR_Staff`        | HR department access                         |
| `GRP_ServiceAccounts` | Service-account classification and inventory |

A key distinction is that membership in `GRP_IT_Admins` does not automatically make an account a Domain Administrator. Similarly, `GRP_ServiceAccounts` is an inventory and classification group, not an administrative privilege group.

This separation helps prevent the accidental assignment of excessive privileges.

## **11.5 Service-Account Security**

Three dedicated service accounts were created for non-human identity use.

| Service Account | Purpose                                | Ownership                      |
| --------------- | -------------------------------------- | ------------------------------ |
| `svc_jc_adsync` | JumpCloud Active Directory Integration | IT Operations                  |
| `svc_app01`     | Application service identity           | Application Support            |
| `svc_backup01`  | Backup service identity                | Infrastructure and Backup Team |

The following controls were implemented:

- Dedicated identities were created for individual service purposes.
- Account descriptions recorded ownership and purpose.
- Accounts were placed in the dedicated `ServiceAccounts` OU.
- Accounts were included in `GRP_ServiceAccounts` for identification and review.
- Unnecessary administrative group memberships were avoided.
- Interactive logon restrictions were applied to the service-account group.

### **JumpCloud integration account exception**

The `svc_jc_adsync` account was configured with `PasswordNeverExpires=True` to support the JumpCloud AD Import Agent integration.

This is an explicit exception to the normal password-expiration policy. It should not be interpreted as a general recommendation for service accounts.

Because automated password rotation was not implemented, periodic manual password review and rotation remain important operational controls.

## **11.6 Service-Account Interactive Logon Restrictions**

A Group Policy-based restriction was implemented to deny local logon and Remote Desktop interactive logon to members of the service-account group.

The purpose was to reduce the possibility of service identities being used as ordinary interactive user accounts.

This control separates service execution from normal human sign-in activity.

## **11.7 PowerShell Provisioning Security**

The employee onboarding script, `Invoke-JMLOnboarding.ps1`, incorporated several safeguards.

| Security Control            | Implementation                                                          |
| --------------------------- | ----------------------------------------------------------------------- |
| Input validation            | Required CSV fields are checked before account creation.                |
| Duplicate detection         | Duplicate usernames and email addresses are checked.                    |
| Department validation       | Only recognized departments are accepted.                               |
| OU validation               | Required destination OUs are checked.                                   |
| Group validation            | Required department groups are checked.                                 |
| Secure password input       | Initial passwords are requested securely rather than stored in the CSV. |
| First-logon password change | Newly provisioned users are required to change their initial password.  |
| Execution preview           | `-WhatIf` provides a preview before actual provisioning.                |
| Activity logging            | Provisioning outcomes are written to a CSV log.                         |

The script does not store user passwords in the onboarding CSV or execution log.

These controls help reduce errors during account creation and improve accountability by recording provisioning outcomes.

## **11.8 JumpCloud Integration Security**

The Active Directory-to-JumpCloud integration was configured around a defined identity authority model.

The security controls included:

- Active Directory remained the authoritative identity source.
- The integration used the dedicated `svc_jc_adsync` account.
- The integration account was not made a Domain Administrator.
- Delegated directory permissions were used for the integration.
- The import scope was restricted through `GG_JumpCloud_ADI_Import`.
- The integration was configured as a one-way Active Directory-to-JumpCloud import, without writeback.

The integration account received the permissions required for the configured import and synchronization operations, rather than broad domain administrative privileges.

This design reduces the privileges associated with the identity synchronization process and keeps identity administration centralized in Active Directory.

## **11.9 Identity Lifecycle Security**

The JumpCloud AD Import Agent was configured to suspend the corresponding JumpCloud identity when its Active Directory account was disabled.

The relevant behavior was:

| Lifecycle Event                   | Configured or Implemented Behavior                 |
| --------------------------------- | -------------------------------------------------- |
| Active Directory account disabled | Corresponding JumpCloud account is suspended.      |
| ADI identity dissociated          | JumpCloud identity is unbound rather than deleted. |

This supports account deactivation while retaining the cloud identity record for administrative review.

The leaver exercise involving `joel.test` was used to validate the relationship between disabling an Active Directory account and suspending its corresponding JumpCloud account.

This is important because disabling an account in the authoritative directory and suspending its cloud identity are separate operations. The integration must be configured correctly for the lifecycle change to be reflected across both systems.

## **11.10 Dynamic Group and Application Access Controls**

JumpCloud dynamic groups were configured using the synchronized Department attribute.

| Dynamic Group  | Membership Condition        |
| -------------- | --------------------------- |
| `Role-IT`      | Department equals `IT`      |
| `Role-Finance` | Department equals `Finance` |
| `Role-HR`      | Department equals `HR`      |

The SAML application `DEMO - RSA` was assigned to `Role-Finance`.

This provided a group-based access model in which department information determined dynamic group membership, and group assignment determined application eligibility.

The approach reduces the need for administrators to assign application access individually to every employee.

It also supports access changes following department transfers, provided the updated attribute is synchronized and dynamic membership is reevaluated.

## **11.11 SAML Authentication Security**

The project implemented SAML 2.0 federated authentication using JumpCloud as the Identity Provider and the RSA SAML Test Service as the Service Provider.

Security-related implementation areas included:

- Metadata exchange between the Identity Provider and Service Provider.
- Configuration of the SAML connector.
- Identity attribute mapping.
- Application assignment through the authorized Finance group.
- Testing of IdP-initiated and SP-initiated authentication.

The implementation demonstrates centralized authentication and group-based application authorization.

## **11.12 Audit and Monitoring Controls**

The project included a PowerShell audit script named `Get-IAMAuditReport.ps1`, which generated 13 CSV reports.

The reports cover:

- User-account inventory.
- Service-account inventory.
- Group inventory.
- Group membership.
- Privileged group membership.
- Disabled accounts.
- Accounts inactive for 90 days.
- Missing user attributes.
- OU inventory.
- Domain password policy.
- Fine-grained password policies.
- GPO inventory.
- Audit summary.

These reports provide visibility into the directory environment and support periodic identity reviews.

One limitation is that Active Directory inventory reports do not provide a complete history of JumpCloud authentication activity. Cloud authentication and SSO events required separate JumpCloud activity records or Directory Insights exports.

## **11.13 Security Control Summary**

| Security Area            | Implemented Control                   | Purpose                                            |
| ------------------------ | ------------------------------------- | -------------------------------------------------- |
| Password security        | Domain password policy                | Establishes password requirements                  |
| Account protection       | Account lockout policy                | Reduces repeated password-guessing attempts        |
| Access management        | Department and administrative groups  | Organizes access by role and department            |
| Service identities       | Dedicated service accounts            | Separates non-human identities from employees      |
| Interactive access       | Service-account logon restrictions    | Reduces inappropriate interactive use              |
| Provisioning             | Input validation and duplicate checks | Reduces account-creation errors                    |
| Password handling        | Secure password prompts               | Avoids storing initial passwords in CSV files      |
| Integration security     | Dedicated integration account         | Avoids using Domain Admin for synchronization      |
| Identity authority       | AD-authoritative integration          | Maintains a defined source of identity information |
| Cloud lifecycle          | Automatic suspension behavior         | Supports deactivation across connected directories |
| Application access       | Dynamic group assignment              | Centralizes access authorization                   |
| Federated authentication | SAML 2.0                              | Provides centralized authentication                |
| Auditability             | Thirteen PowerShell-generated reports | Supports identity and configuration reviews        |

## **11.14 Security Limitations and Future Improvements**

Although the lab demonstrates several important IAM security practices, some controls were not implemented and would be appropriate improvements for a production environment.

| Area                      | Current Lab Position                                            | Potential Improvement                                            |
| ------------------------- | --------------------------------------------------------------- | ---------------------------------------------------------------- |
| Service-account passwords | One integration account has a non-expiring password exception   | Introduce managed rotation and documented ownership reviews      |
| Privileged access         | Administrative groups and privileged membership are inventoried | Implement privileged access workflows and just-in-time elevation |
| MFA                       | Federated authentication was implemented                        | Enforce MFA for appropriate users and privileged accounts        |
| Access reviews            | Group membership can be inspected through reports               | Introduce scheduled access certification and approval workflows  |
| SIEM integration          | CSV audit reports are generated                                 | Centralize logs and security events in a SIEM                    |
| Authentication monitoring | AD inventory is available                                       | Integrate JumpCloud authentication and Directory Insights events |
| Provisioning approvals    | CSV-based onboarding automation is implemented                  | Add HR approval and authorization workflows                      |
| Secret management         | Passwords are not stored in onboarding CSVs or logs             | Introduce centralized secrets management                         |
| Session revocation        | Group-based application assignment is implemented               | Define application-session termination and revocation procedures |

These are improvement opportunities, not claims about controls already deployed in the lab.

## **11.15 Stage Outcome**

The security controls stage brought together the protective measures implemented throughout the project.

The lab demonstrated:

1. Password and account lockout enforcement in Active Directory.
2. Group-based access organization and separation of administrative privileges.
3. Dedicated service-account governance and interactive logon restrictions.
4. Secure PowerShell onboarding practices.
5. Least-privilege configuration for the JumpCloud integration.
6. AD-authoritative identity synchronization and cloud account suspension.
7. Department-based application authorization through dynamic groups.
8. Federated authentication using SAML 2.0.
9. PowerShell-based audit reporting.
