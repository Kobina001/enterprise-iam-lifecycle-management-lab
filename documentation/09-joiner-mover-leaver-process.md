# **09. Joiner-Mover-Leaver (JML) Process**

## **9.1 Overview**

This stage implemented and tested the Joiner-Mover-Leaver (JML) identity lifecycle process across Active Directory and JumpCloud.

The objective was to demonstrate how employee identities are created, updated and disabled in the authoritative directory, and how those changes are reflected in the connected cloud identity platform.

The implementation covered three lifecycle events:

1. **Joiner:** Create and provision a new employee identity.
2. **Mover:** Update an employee's department and associated access.
3. **Leaver:** Disable an employee account and verify the corresponding JumpCloud suspension.

The lab retained the following identity authority model:

- Active Directory manages employee identities, attributes, and passwords.
- JumpCloud receives identity changes through the Active Directory Import Agent (ADI).
- JumpCloud dynamic groups organize employees according to their synchronized Department attributes.
- JumpCloud group assignments determine access to the configured SAML application, `DEMO - RSA`.

## **9.2 JML Architecture and Identity Flow**

The lifecycle process used the existing hybrid identity architecture.

| Component                    | Responsibility                                                           |
| ---------------------------- | ------------------------------------------------------------------------ |
| Active Directory             | Authoritative employee identity directory                                |
| PowerShell onboarding script | Automates employee account creation                                      |
| JumpCloud AD Import Agent    | Imports and synchronizes selected identities                             |
| JumpCloud dynamic groups     | Organizes users by department                                            |
| `DEMO - RSA`                 | SAML application used to demonstrate group-based access                  |
| ADI disable action           | Suspends the corresponding JumpCloud user when an AD account is disabled |

The important principle was that employee lifecycle changes originated in Active Directory. JumpCloud reflected those changes through the configured integration rather than becoming a second independent source of identity information.

## **9.3 Joiner — Employee Onboarding**

**Test identity:** `joel.test`

The Joiner exercise simulated the onboarding of a new Finance employee.

The test identity was defined as follows:

| Attribute               | Value                       |
| ----------------------- | --------------------------- |
| First name              | Joel                        |
| Last name               | Test                        |
| Username                | `joel.test`                 |
| Department              | Finance                     |
| Email                   | `joel.test@example.com`     |
| Active Directory OU     | `EnterpriseUsers → Finance` |
| Active Directory group  | `GRP_Finance_Users`         |
| JumpCloud dynamic group | `Role-Finance`              |

The employee record was added to the existing onboarding CSV format and processed through the PowerShell provisioning workflow.

### **9.3.1 Provisioning Process**

The existing `Invoke-JMLOnboarding.ps1` script was reused rather than creating a separate onboarding process.

The workflow covered:

1. Preparing the employee record in the onboarding CSV.
2. Validating the required employee information.
3. Creating the account in the appropriate Active Directory OU.
4. Assigning the Finance department security group.
5. Applying the initial password and password-change requirement.
6. Recording the provisioning outcome in the onboarding log.

The account was also included in the JumpCloud ADI import scope so that it could be imported into the cloud directory.

### **9.3.2 JumpCloud Integration**

After provisioning, the new employee identity was synchronized into JumpCloud.

The expected identity relationship was:

- Active Directory Department: `Finance`
- JumpCloud Department: `Finance`
- JumpCloud dynamic group: `Role-Finance`

This connected the employee's original directory identity to the department-based group membership model.

The new identity was also used in the subsequent Leaver exercise, allowing the same account to demonstrate the lifecycle from onboarding through account deactivation.


## **9.4 Mover — Department Transfer**

**Test identity:** `abena.frimpong`

The Mover exercise simulated an employee transferring from Finance to IT.

The purpose was to demonstrate that a department change in Active Directory could update the employee's directory placement, department security group membership and JumpCloud dynamic group membership.

### **9.4.1 Original Identity State**

The employee's original department was Finance.

| Attribute               | Before Transfer             |
| ----------------------- | --------------------------- |
| Username                | `abena.frimpong`            |
| Department              | Finance                     |
| Active Directory OU     | `EnterpriseUsers → Finance` |
| Active Directory group  | `GRP_Finance_Users`         |
| JumpCloud dynamic group | `Role-Finance`              |

### **9.4.2 Active Directory Changes**

The transfer involved updating the employee's Department attribute and moving the account to the IT organizational unit.

The Active Directory operations included:

- Changing Department from `Finance` to `IT`.
- Moving the account from the Finance OU to the IT OU.
- Removing membership in `GRP_Finance_Users`.
- Adding membership in `GRP_IT_Users`.

The target OU was:

`OU=IT,OU=EnterpriseUsers,DC=asap,DC=corp,DC=com`

### **9.4.3 JumpCloud Synchronization**

After the Active Directory changes, the AD Import Agent synchronized the updated employee information to JumpCloud.

The expected membership transition was:

| Attribute                                         | Before              | After                                 |
| ------------------------------------------------- | ------------------- | ------------------------------------- |
| Department                                        | Finance             | IT                                    |
| Dynamic group                                     | `Role-Finance`      | `Role-IT`                             |
| Department security group                         | `GRP_Finance_Users` | `GRP_IT_Users`                        |
| SAML application assignment through Finance group | Authorized          | No longer assigned through that group |

This demonstrated how a department transfer can change an employee's group-based access without requiring administrators to manually maintain the corresponding JumpCloud dynamic group membership.

### **9.4.4 Restoration After Testing**

The transfer was a controlled lab exercise. The employee's original Finance department state was restored after the test.

The restoration involved returning the Department attribute, OU placement, and department security group membership to Finance, followed by synchronization to JumpCloud.

The intended final state was for `abena.frimpong` to return to `Role-Finance`.

## **9.5 Leaver — Account Deactivation and Access Revocation**

**Test identity:** `joel.test`

The Leaver exercise demonstrated how an employee's account could be disabled in Active Directory and how the connected JumpCloud identity would respond.

The same test identity created during the Joiner exercise was used. This allowed the lab to demonstrate both onboarding and offboarding using one employee record.

### **9.5.1 Active Directory Disable Behaviour**

The employee's Active Directory account was disabled.

The account was not deleted. Disabling the account preserved the identity record for administrative review and audit purposes.

### **9.5.2 JumpCloud ADI Disable Configuration**

Before the Leaver test, the AD Import Agent behaviour was configured to suspend the corresponding JumpCloud user when the Active Directory account was disabled.

The relevant settings were:

| Configuration Setting  | Value     |
| ---------------------- | --------- |
| `UserDisableAction`    | `suspend` |
| `UserDissociateAction` | `unbind`  |

These settings represent two different lifecycle behaviours:

- **Suspend:** When the corresponding Active Directory account is disabled, the JumpCloud user is suspended.
- **Unbind:** When an identity is dissociated from the ADI integration, it is disconnected from that integration rather than automatically deleted.

The selected configuration preserved the JumpCloud identity record instead of using permanent deletion as the offboarding action.

### **9.5.3 JumpCloud Suspension**

After the account was disabled in Active Directory, the AD Import Agent processed the change.

The expected lifecycle outcome was:

| Platform         | Expected State                     |
| ---------------- | ---------------------------------- |
| Active Directory | Account disabled                   |
| JumpCloud        | Corresponding user suspended       |
| Identity record  | Retained for administrative review |

This demonstrated how an offboarding action in the authoritative directory could be reflected in the connected cloud identity platform.

### **9.5.4 Access Revocation**

Suspending the JumpCloud identity was intended to prevent the former employee from continuing to use JumpCloud-managed resources.

The lifecycle design connected this suspension to the existing group-based SAML access model.

The important distinction is that disabling an Active Directory account and suspending a JumpCloud user are separate platform actions. The ADI configuration provides the mechanism for translating the first action into the second.

The account was retained rather than deleted, supporting administrative traceability.

## **9.6 JML Test Results**

The three lifecycle exercises demonstrated the intended identity management workflow.

| Lifecycle Event | Test Identity    | Implemented Activity                                                                     | Outcome                                     |
| --------------- | ---------------- | ---------------------------------------------------------------------------------------- | ------------------------------------------- |
| Joiner          | `joel.test`      | Created a new Finance employee identity using the onboarding process                     | Employee identity provisioned               |
| Mover           | `abena.frimpong` | Transferred employee from Finance to IT and updated group membership                     | Department and group transition tested      |
| Leaver          | `joel.test`      | Disabled the Active Directory account and checked the corresponding JumpCloud suspension | Offboarding and suspension behaviour tested |

The lifecycle exercise demonstrated the relationship between Active Directory provisioning, ADI synchronization, JumpCloud dynamic groups, and account suspension.



## **9.7 Security and Governance Considerations**

The JML implementation demonstrates several important identity governance principles.

**1. Centralized identity authority**

Active Directory remained the authoritative source for employee identity information. Changes were initiated in the directory and reflected in JumpCloud through the AD Import Agent.

**2. Consistent access management**

Department changes affected dynamic group membership. This reduced the need to manage department-based cloud access through separate manual assignments.

**3. Controlled offboarding**

The ADI disable action was configured to suspend rather than delete the corresponding JumpCloud identity.

**4. Identity record retention**

Suspension preserved the identity record for administrative review instead of permanently removing it.

**5. Separation of identity and access**

The lab demonstrated that creating an employee identity, assigning department-based access, and disabling an employee are distinct lifecycle operations that must be managed consistently across connected platforms.

**6. Application access governance**

The Finance group's assignment to `DEMO - RSA` connected department membership to application authorization. A department transfer could therefore affect the employee's eligibility for that application.

## **9.8 Stage Outcome**

The JML stage demonstrated the employee identity lifecycle across Active Directory and JumpCloud.

The implementation covered:

- Creating a new employee through PowerShell-based onboarding.
- Importing the employee identity into JumpCloud.
- Assigning department-based dynamic group membership.
- Transferring an employee between departments.
- Updating Active Directory organizational unit and security group membership.
- Reflecting department changes in JumpCloud.
- Disabling an employee account in Active Directory.
- Configuring JumpCloud to suspend the corresponding identity.
- Retaining the suspended identity for administrative review.
