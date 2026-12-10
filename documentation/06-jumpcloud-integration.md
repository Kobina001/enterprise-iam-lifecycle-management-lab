# **06. JumpCloud Integration**

## **1. Overview**

This stage of the Enterprise IAM Lifecycle Management Lab focused on integrating the on-premises Active Directory environment with JumpCloud to establish a hybrid identity management architecture.

The objective was to connect the existing Windows Server 2022 Active Directory domain to a cloud-based directory service, allowing selected employee identities and their attributes to be imported into JumpCloud.

The integration was designed around a clear identity authority model:

- Active Directory remains the authoritative identity source.
- JumpCloud receives selected identities and attributes from Active Directory.
- A dedicated service account is used for the integration.
- A security group controls which employee identities are imported.
- No directory writeback from JumpCloud to Active Directory is configured.

The integration was implemented using JumpCloud's Active Directory Import Agent.

At the end of this stage, **14 employee identities were successfully imported into JumpCloud**.

## **2. Integration Architecture**

The integration connects the existing Active Directory environment to JumpCloud through the AD Import Agent.

The architecture consists of three main components:

1. **Active Directory (DC01):** Maintains employee identities, attributes, passwords and group memberships.
2. **JumpCloud AD Import Agent:** Connects the on-premises directory to JumpCloud and imports the selected identities.
3. **JumpCloud Cloud Directory:** Receives the imported employee identities and their supported attributes.

The integration flow is:

**On-Premises Active Directory**

## **DC01**

Windows Server 2022 · asap.corp.com

Employee identities, attributes and groups

Scoped identity import

**JumpCloud AD Import Agent**

## **JCADImportAgent**

Installed on DC01

Dedicated service identity and import scope

One-way import

**JumpCloud Cloud Directory**

## **Imported Identities**

Employee profiles and supported attributes

Active Directory is authoritative. No JumpCloud-to-AD writeback is configured.

This design provides a controlled connection between the on-premises and cloud identity environments without making JumpCloud the authoritative source for employee identity information.

## **3. Identity Authority Model**

Before installing the integration agent, the identity authority model was established.

The selected configuration was:

**Manage users, groups and passwords in Active Directory.**

This configuration uses the AD Import Agent to import identities from Active Directory into JumpCloud.

The authority responsibilities were defined as follows:

| Identity Component               | Authoritative System |
| -------------------------------- | -------------------- |
| Employee identity records        | Active Directory     |
| Employee attributes              | Active Directory     |
| Employee passwords               | Active Directory     |
| Employee group memberships in AD | Active Directory     |
| Cloud identity representation    | JumpCloud            |
| Department-based dynamic groups  | JumpCloud            |

This arrangement means that changes to employee identity information are made in Active Directory and subsequently reflected in JumpCloud through the integration.

The lab did not implement bidirectional synchronization or cloud-to-AD writeback.

## **4. Integration Service Account**

The integration reused the dedicated service account created during the Service Account Governance stage.

**Service account:** `svc_jc_adsync`

This account was created specifically for the JumpCloud Active Directory integration and was not intended to operate as an ordinary employee identity.

Before installing the agent, the account was verified and configured for the integration.

### **4.1 Password-Expiration Configuration**

The account was configured with:

`PasswordNeverExpires = True`

This was a specific exception for the JumpCloud integration account. It was not applied to the other service accounts.

The exception requires periodic manual password rotation and review.

### **4.2 Delegated Permissions**

Rather than granting Domain Admin privileges, the integration account received specific delegated permissions.

Two permission areas were configured:

**Read access to employee information**

- Read all user information.
- Delegated over the `EnterpriseUsers` OU.

**Directory replication permissions**

- Replicating Directory Changes.
- Replicating Directory Changes All.

These permissions were configured to support the integration without granting the service account Full Control over the domain.

The account was also kept separate from the AD Import Agent's employee import-scope group.

## **5. Active Directory Import Scope**

A dedicated security group was created to control which employee identities were selected for import into JumpCloud.

The group was named:

`GG_JumpCloud_ADI_Import`

This group served as the integration's employee import scope.

It was separate from `GRP_ServiceAccounts`, which was created for service-account classification.

### **5.1 Root User Container**

The selected Root User Container was:

```
OU=EnterpriseUsers,DC=asap,DC=corp,DC=com
```

This OU contains the employee department containers:

- IT
- Finance
- HR

The integration scope was designed to include selected employee identities from these departments rather than importing every identity in the Active Directory domain.

### **5.2 Import Group Distinguished Name**

The configured integration group distinguished name was:

```
CN=GG_JumpCloud_ADI_Import;OU=EnterpriseUsers;DC=asap;DC=corp;DC=com
```

The intended employee accounts were added to this group.

The integration account itself was not added to the import-scope group.

This separation is important because the service account performs the integration, while the security group identifies the employee accounts that should be imported.

## **6. JumpCloud Tenant and Active Directory Integration Configuration**

A JumpCloud tenant was created for the lab using the available trial.

After accessing the JumpCloud Admin Portal, the Active Directory integration was configured.

The configuration process involved:

1. Opening **Identity Management → Active Directories**.
2. Selecting **Add ADI Domain**.
3. Choosing the AD-authoritative configuration.
4. Providing the Active Directory domain information.
5. Saving the integration configuration.
6. Downloading the AD Import Agent installer.
7. Generating and securely handling the one-time Connect Key.

The domain was entered using the following format:

```
DC=asap;DC=corp;DC=com
```

The password authority was also configured to use Active Directory.

The Connect Key was treated as a sensitive installation credential and was not intended for publication in the project repository.

## **7. AD Import Agent Installation**

The JumpCloud AD Import Agent was installed on `DC01`, the Windows Server 2022 Domain Controller.

The lab contained:

| Machine  | Operating System    | Role                      |
| -------- | ------------------- | ------------------------- |
| DC01     | Windows Server 2022 | Domain Controller and DNS |
| CLIENT01 | Windows 10          | Domain-joined workstation |

Because DC01 was the available writable Domain Controller, it was selected as the agent installation host.

### **7.1 Installation Configuration**

During installation, the following configuration was used:

| Configuration               | Value                                       |
| --------------------------- | ------------------------------------------- |
| Server type                 | Domain Controller                           |
| Integration service account | `ASAP\svc_jc_adsync`                        |
| Deployment configuration    | AD-authoritative                            |
| Integration security group  | `GG_JumpCloud_ADI_Import`                   |
| Root User Container         | `EnterpriseUsers`                           |
| User attribute selection    | Full User Record (`AllSupportedAttributes`) |

The full user record option was selected so that supported employee attributes, including Department, could be imported.

Department was particularly important because it would later be used to configure JumpCloud dynamic groups.

The installation was completed and DC01 was rebooted when prompted.

## **8. Import Agent Service Verification**

After installation, the agent service was checked on DC01.

The Windows service name was:

`JCADImportAgent`

The following PowerShell command was used to inspect its status:

```
Get-Service JCADImportAgent
```

The expected service state was:

```
Status      Name
------      ----
Running     JCADImportAgent
```

The agent log location was also identified:

```
C:\Program Files\JumpCloud\AD Integration\JumpCloud_AD_Import.log
```

The corresponding agent status could be inspected in the JumpCloud Admin Portal under:

**Identity Management → Active Directories → ADI Instance → Domain Agents**

These checks provided a way to verify the local Windows service and its connection to the JumpCloud integration.


## **9. Imported Employee Identities**

After the integration was configured, selected employee identities were successfully imported from Active Directory into JumpCloud.

14 identities imported

The original onboarding exercise used 15 synthetic employee records. However, one account, `ama.mensah`, failed during provisioning because its initial password did not satisfy the Active Directory domain password policy.

As a result:

- 14 employee accounts were successfully created in Active Directory.
- 14 employee identities were successfully imported into JumpCloud.
- `ama.mensah` was not included in the imported population.

The integration therefore demonstrated successful identity import while retaining the provisioning failure as a documented exception.

### **9.1 Attribute Synchronization**

The integration was configured to import supported employee attributes from Active Directory.

The selected full user record included information such as:

- First name.
- Last name.
- Username.
- Email address.
- Department.
- Other supported user attributes.

Department was especially important for the next stage of the project, where JumpCloud dynamic groups were configured using department-based membership rules.

### **9.2 Password Authority**

Active Directory remained the password authority.

Although the agent was installed on a Domain Controller and the integration configuration supported password synchronization capabilities, the project retained Active Directory as the authoritative password system.

The integration was not intended to make JumpCloud the source of truth for employee passwords.

## **10. Account Disable and Dissociation Behaviour**

The integration configuration also included behaviour for handling changes to imported identities.

Two settings were configured in the AD Import Agent configuration:

| Setting                | Configured Value | Behaviour                                                                                                            |
| ---------------------- | ---------------- | -------------------------------------------------------------------------------------------------------------------- |
| `UserDisableAction`    | `suspend`        | Disabling an AD account suspends its corresponding JumpCloud user.                                                   |
| `UserDissociateAction` | `unbind`         | Removing an account from the import scope disconnects it from the integration rather than automatically deleting it. |

This distinction is important for identity lifecycle management.

Suspending a user allows access to be withdrawn while retaining the identity record and its associated history. Unbinding an identity from the integration is a different operation from deleting the JumpCloud user.

These settings were used later during the Joiner-Mover-Leaver exercises.

## **11. Security Controls Implemented**

The integration incorporated several security decisions to limit unnecessary access and preserve the intended authority model.

| Security Control                     | Implementation                            |
| ------------------------------------ | ----------------------------------------- |
| Dedicated integration identity       | `svc_jc_adsync`                           |
| Least privilege                      | Specific delegated AD permissions         |
| Administrative privilege restriction | No Domain Admin membership                |
| Import scope                         | `GG_JumpCloud_ADI_Import`                 |
| Root User Container                  | `EnterpriseUsers`                         |
| Identity authority                   | Active Directory                          |
| Password authority                   | Active Directory                          |
| Synchronization direction            | AD to JumpCloud                           |
| Directory writeback                  | Not configured                            |
| Agent credential handling            | One-time Connect Key treated as sensitive |
| Disable behaviour                    | Suspend                                   |
| Dissociation behaviour               | Unbind                                    |

These controls demonstrate how a hybrid identity integration can be established without giving the integration service account unnecessary administrative privileges or importing every identity in the domain.

## **12. Evidence and Repository Structure**
Repository location:

```
evidence/
└── 04-jumpcloud-integration/
    ├── jumpcloud-adi-configuration.png
    ├── ad-import-agent-installation.png
    ├── import-agent-service-status.png
    ├── jumpcloud-agent-status.png
    ├── ad-import-scope-group.png
    ├── imported-users.png
    ├── imported-user-attributes.png
    ├── password-authority.png
    └── agent-configuration-sanitized.png
```

The evidence demonstrate:

- The configured ADI integration.
- The service account used by the agent, without exposing its password.
- The integration scope.
- The running AD Import Agent service.
- The imported employee population.
- Imported employee attributes, including Department.
- Active Directory as the password authority.
- The relevant disable and dissociation settings.

## **13. Implementation Results**

The JumpCloud integration stage established a working connection between the on-premises Active Directory domain and the JumpCloud cloud directory.

The principal results were:

| Area                         | Result                    |
| ---------------------------- | ------------------------- |
| JumpCloud tenant             | Created                   |
| AD-authoritative integration | Configured                |
| AD Import Agent              | Installed on DC01         |
| Integration service account  | `svc_jc_adsync`           |
| Employee import scope        | `GG_JumpCloud_ADI_Import` |
| Root User Container          | `EnterpriseUsers`         |
| Delegated AD permissions     | Configured                |
| Imported employee identities | 14                        |
| Failed onboarding exception  | `ama.mensah`              |
| Password authority           | Active Directory          |
| Directory writeback          | Not configured            |

The integration provided the foundation for subsequent identity governance activities in JumpCloud, including dynamic group membership, SAML application assignment, and cross-directory lifecycle management.

## **14. Conclusion**

The JumpCloud Integration stage successfully connected the lab's on-premises Active Directory environment to a cloud identity platform.

The implementation used a dedicated service identity, a defined employee import scope, delegated Active Directory permissions, and an AD-authoritative configuration.

Fourteen employee identities were successfully imported into JumpCloud, with supported attributes such as Department available for cloud-side identity organization and access governance.

The integration also established the behaviour needed for subsequent lifecycle management, particularly the suspension of JumpCloud identities when their corresponding Active Directory accounts are disabled.
