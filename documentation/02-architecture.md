# **02. Architecture**

This document explains how the different components of the Enterprise IAM Lifecycle Management Lab are connected, how identity information moves between the systems and how authentication and access management are handled.

The architecture is based on a hybrid identity model. Microsoft Active Directory provides the on-premises identity infrastructure, while JumpCloud provides the cloud directory and federated authentication capabilities.

The design also separates employee identity management, service account management, identity provisioning automation, directory synchronization, application authentication and auditing.

## **2.1 Architecture Overview**

The lab consists of two main environments:

**1. On-premises identity infrastructure**

This environment is hosted in VMware Workstation and consists of:

- DC01 – Windows Server 2022 Domain Controller.
- CLIENT01 – Windows 10 domain-joined workstation.
- Active Directory Domain Services.
- Active Directory DNS.
- PowerShell automation scripts.
- Employee and service account objects.
- Organizational units and security groups.

**2. Cloud identity environment**

This environment is hosted in JumpCloud and consists of:

- JumpCloud cloud directory.
- Active Directory Import Agent integration.
- Imported employee identities.
- Department-based dynamic groups.
- SAML 2.0 application integration.
- DEMO - RSA application.
- RSA SAML Test Service Provider.

The two environments are connected through the JumpCloud Active Directory Import Agent. The integration is configured for one-way identity import from Active Directory into JumpCloud.

Active Directory remains the authoritative identity source. JumpCloud receives the selected identities and their relevant attributes from the on-premises directory.

## **2.2 Architecture Diagram**

The following diagram represents the logical architecture and the main identity flows implemented in the lab.

\#chatgpt-mermaid-\_r_pg\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(13, 13, 13);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_pg\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_pg\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_pg\_ .error-icon{fill:rgb(243, 243, 243);}#chatgpt-mermaid-\_r_pg\_ .error-text{fill:rgb(13, 13, 13);stroke:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_pg\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_pg\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_pg\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_pg\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_pg\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pg\_ .marker.cross{stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pg\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_pg\_ p{margin:0;}#chatgpt-mermaid-\_r_pg\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .cluster-label text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .cluster-label span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_pg\_ .label text,#chatgpt-mermaid-\_r_pg\_ span{fill:rgb(13, 13, 13);color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .node rect,#chatgpt-mermaid-\_r_pg\_ .node circle,#chatgpt-mermaid-\_r_pg\_ .node ellipse,#chatgpt-mermaid-\_r_pg\_ .node polygon,#chatgpt-mermaid-\_r_pg\_ .node path{fill:rgb(222, 234, 251);stroke:rgb(83, 154, 248);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .rough-node .label text,#chatgpt-mermaid-\_r_pg\_ .node .label text,#chatgpt-mermaid-\_r_pg\_ .image-shape .label,#chatgpt-mermaid-\_r_pg\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_pg\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .rough-node .label,#chatgpt-mermaid-\_r_pg\_ .node .label,#chatgpt-mermaid-\_r_pg\_ .image-shape .label,#chatgpt-mermaid-\_r_pg\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_pg\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_pg\_ .root .anchor path{fill:rgb(143, 143, 143)!important;stroke-width:0;stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pg\_ .arrowheadPath{fill:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pg\_ .edgePath .path{stroke:rgb(143, 143, 143);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .flowchart-link{stroke:rgb(143, 143, 143);fill:none;}#chatgpt-mermaid-\_r_pg\_ .edgeLabel{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_pg\_ .edgeLabel p{background-color:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pg\_ .edgeLabel rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pg\_ .labelBkg{background-color:rgba(252, 252, 252, 0.5);}#chatgpt-mermaid-\_r_pg\_ .cluster rect{fill:rgb(243, 243, 243);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .cluster text{fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ .cluster span{color:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(243, 243, 243);border:1px solid rgba(0, 0, 0, 0.1);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_pg\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(13, 13, 13);}#chatgpt-mermaid-\_r_pg\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_pg\_ .icon-shape,#chatgpt-mermaid-\_r_pg\_ .image-shape{background-color:rgb(252, 252, 252);text-align:center;}#chatgpt-mermaid-\_r_pg\_ .icon-shape p,#chatgpt-mermaid-\_r_pg\_ .image-shape p{background-color:rgb(252, 252, 252);padding:2px;}#chatgpt-mermaid-\_r_pg\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_pg\_ .image-shape .label rect{opacity:0.5;background-color:rgb(252, 252, 252);fill:rgb(252, 252, 252);}#chatgpt-mermaid-\_r_pg\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_pg\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_pg\_ .node .neo-node{stroke:rgb(83, 154, 248);}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_pg\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_pg\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node .neo-line path{stroke:rgb(83, 154, 248);filter:none;}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_pg\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_pg\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pg\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_pg\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_pg\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_pg\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(0, 79, 153);}#chatgpt-mermaid-\_r_pg\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_pg\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_pg\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .node rect,#chatgpt-mermaid-\_r_pg\_ .node circle,#chatgpt-mermaid-\_r_pg\_ .node ellipse,#chatgpt-mermaid-\_r_pg\_ .node polygon,#chatgpt-mermaid-\_r_pg\_ .node path{fill:rgb(229, 243, 255);stroke:rgba(0, 0, 0, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_pg\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_pg\_ .mermaid-decision .label-container{fill:rgb(245, 250, 255);stroke:rgb(206, 219, 229);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_pg\_ .edgePaths .flowchart-link{stroke:rgb(143, 143, 143);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_pg\_ .marker{fill:rgb(143, 143, 143);stroke:rgb(143, 143, 143);}#chatgpt-mermaid-\_r_pg\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}JumpCloud Cloud Identity EnvironmentVMware Workstation - NAT NetworkOn-Premises Active Directory EnvironmentJumpCloud AD Import AgentInstalled on DC01Import Scope GroupGG_JumpCloud_ADI_ImportJumpCloud DirectoryImported Employee IdentitiesDynamic GroupsRole-ITRole-FinanceRole-HRDEMO - RSASAML ApplicationHR / IT AdministratorEmployee Records CSVPowerShell AutomationInvoke-JMLOnboarding.ps1DC01 - Windows Server 2022Active Directory DomainServicesDNS - asap.corp.comActive Directory StructureEnterpriseUsers: IT, Finance, HRSecurityGroupsServiceAccountsDepartment Security GroupsGRP_IT_UsersGRP_Finance_UsersGRP_HR_StaffGRP_IT_AdminsService Accountssvc_jc_adsyncsvc_app01svc_backup01CLIENT01 - Windows 10Domain-Joined WorkstationPowerShell Audit ScriptGet-IAMAuditReport.ps113 Active DirectoryCSV Audit ReportsRSA SAML Test ServiceProviderDomain authentication and DNSIntegration identityOne-way AD identity importRole-Finance assignmentSAML 2.0 federation

The diagram shows the logical relationships between the systems. It does not represent physical network cabling or a separate server for every service. In this lab, the Active Directory Import Agent is installed on DC01.

## **2.3 On-Premises Infrastructure**

The on-premises environment is the foundation of the architecture. It provides the directory services used to create, organize, authenticate and manage employee identities.

### **2.3.1 Domain Controller – DC01**

**Hostname:** DC01

**Operating System:** Windows Server 2022

**Domain:** asap.corp.com

**NetBIOS Name:** ASAP

DC01 is the primary Domain Controller in the lab.

It hosts the following services and components:

- Active Directory Domain Services (AD DS).
- DNS Server.
- Active Directory user and computer management.
- Organizational units and security groups.
- Domain password and account lockout policies.
- JumpCloud Active Directory Import Agent.
- PowerShell IAM automation and audit scripts.

DC01 is the authoritative source for employee identity attributes and passwords in the lab.

The environment uses one writable Domain Controller. There is no second Domain Controller or separate Windows Server member machine in the current implementation.

### **2.3.2 Client Workstation – CLIENT01**

**Hostname:** CLIENT01

**Operating System:** Windows 10

**Domain:** asap.corp.com

CLIENT01 is the domain-joined workstation used to validate the on-premises Active Directory environment.

It communicates with DC01 for domain-related services, including:

- Domain authentication.
- DNS-based domain controller discovery.
- Application of domain Group Policy settings.
- Validation of domain membership.
- Testing of service account interactive logon restrictions.

The workstation is connected to the same VMware NAT network as DC01.

### **2.3.3 VMware Network Configuration**

The virtual environment uses VMware Workstation with NAT networking.

Both virtual machines are connected to the same NAT network so they can communicate with each other while retaining external network connectivity.

The network arrangement is:

| Component  | Network Role                                              |
| ---------- | --------------------------------------------------------- |
| DC01       | Domain Controller and DNS server                          |
| CLIENT01   | Domain-joined client                                      |
| VMware NAT | Virtual network connecting the two machines               |
| DC01 DNS   | Preferred DNS service for domain discovery and resolution |

DC01 uses a static IPv4 address within the VMware NAT subnet. CLIENT01 obtains its IP configuration automatically and uses DC01's static IP address as its preferred DNS server.

This DNS arrangement is important because Active Directory relies on DNS records to locate domain controllers and domain services.

## **2.4 Active Directory Architecture**

Active Directory is the central identity repository for the on-premises environment.

It stores employee accounts, service accounts, department information, group memberships and other directory attributes.

The domain is structured using organizational units to separate different identity categories.

### **2.4.1 Organizational Unit Structure**

The domain uses the following structure:

**asap.corp.com**

- EnterpriseUsers
  - IT
  - Finance
  - HR
- SecurityGroups
- ServiceAccounts

The organizational units serve the following purposes:

| Organizational Unit | Purpose                                   |
| ------------------- | ----------------------------------------- |
| EnterpriseUsers     | Contains ordinary employee identities     |
| IT                  | Contains IT department employees          |
| Finance             | Contains Finance department employees     |
| HR                  | Contains Human Resources employees        |
| SecurityGroups      | Contains Active Directory security groups |
| ServiceAccounts     | Contains non-human service identities     |

This structure allows employee identities to be organized according to department while keeping service accounts and security groups separate.

### **2.4.2 Active Directory Security Groups**

Access management is based on security group membership rather than assigning permissions individually to each employee.

The following groups were created:

| Security Group      | Purpose                                       |
| ------------------- | --------------------------------------------- |
| GRP_IT_Admins       | Represents authorized IT administrative users |
| GRP_IT_Users        | Represents ordinary IT department users       |
| GRP_Finance_Users   | Represents Finance department users           |
| GRP_HR_Staff        | Represents Human Resources users              |
| GRP_ServiceAccounts | Classifies designated service accounts        |

The `GRP_ServiceAccounts` group is used for service account classification and governance. Membership in this group does not automatically grant administrative privileges.

### **2.4.3 Service Account Architecture**

Three dedicated service accounts were created and stored in the `ServiceAccounts` OU.

| Service Account | Owner                          | Purpose                                |
| --------------- | ------------------------------ | -------------------------------------- |
| svc_jc_adsync   | IT Operations                  | JumpCloud Active Directory Integration |
| svc_app01       | Application Support            | Application service identity           |
| svc_backup01    | Infrastructure and Backup Team | Backup service identity                |

The accounts are separate from ordinary employee identities.

The `svc_jc_adsync` account is used by the JumpCloud integration. It has the specific directory permissions required for the integration and is not a Domain Admin.

The account has a password-expiration exception, with periodic manual rotation required.

Interactive logon restrictions were also configured for the service account group to prevent designated service identities from being used for ordinary local or Remote Desktop interactive logons.

## **2.5 Identity Provisioning Architecture**

Employee provisioning begins in the on-premises environment.

The lab uses a CSV file containing synthetic employee records as the input for the onboarding process.

The PowerShell script `Invoke-JMLOnboarding.ps1` reads the CSV file and processes each employee record.

The provisioning process follows this sequence:

1. Employee information is supplied through the HR sample CSV file.
2. PowerShell imports the employee records.
3. The script validates required employee attributes.
4. It checks for duplicate usernames and email addresses.
5. It identifies the correct department based on the employee's Department attribute.
6. It maps the employee to the appropriate Active Directory OU.
7. It creates the Active Directory user account.
8. It configures the initial password and password-change requirement.
9. It adds the employee to the corresponding department security group.
10. It records the provisioning result in the onboarding log.

The department mapping is:

| Department | Active Directory OU     | Security Group    |
| ---------- | ----------------------- | ----------------- |
| IT         | EnterpriseUsers/IT      | GRP_IT_Users      |
| Finance    | EnterpriseUsers/Finance | GRP_Finance_Users |
| HR         | EnterpriseUsers/HR      | GRP_HR_Staff      |

The onboarding script also supports validation and error handling. Invalid departments, missing information, duplicate usernames and duplicate email addresses are rejected rather than being provisioned incorrectly.

The documented onboarding run processed 15 synthetic employee records. Fourteen accounts were successfully created, while `ama.mensah` failed because the supplied initial password did not satisfy the domain password policy.

## **2.6 Active Directory and JumpCloud Integration Architecture**

The integration between Active Directory and JumpCloud is one of the central components of the project.

It connects the on-premises directory with the cloud identity platform while maintaining a clearly defined identity authority.

### **2.6.1 Integration Model**

The lab uses the JumpCloud Active Directory Import Agent (ADI).

The selected integration model is:

**Manage users, groups and passwords in Active Directory.**

This establishes Active Directory as the authoritative source and imports selected identities into JumpCloud.

The integration is one-way:

**Active Directory → JumpCloud**

There is no JumpCloud-to-Active Directory writeback in the implemented architecture.

The AD Import Agent is installed on DC01 because the lab has only one writable Domain Controller and no separate Windows Server member machine.

### **2.6.2 Import Scope**

The integration uses a dedicated Active Directory security group:

`GG_JumpCloud_ADI_Import`

This group controls which employee identities are selected for import into JumpCloud.

The selected Root User Container is:

`OU=EnterpriseUsers,DC=asap,DC=corp,DC=com`

The container includes the IT, Finance and HR employee OUs.

The integration scope group is separate from the department security groups and the service account classification group.

Its purpose is to identify approved employee identities for the JumpCloud import process.

Service accounts and privileged accounts are not included in the employee import population.

### **2.6.3 Integration Service Identity**

The integration uses the dedicated Active Directory service account:

`svc_jc_adsync`

The account is not a Domain Admin and is not granted broad administrative membership simply to make the integration work.

Its permissions include:

- Read access to employee information within the selected user container.
- Replicating Directory Changes.
- Replicating Directory Changes All.

The account's password is configured not to expire automatically as required for this integration setup. This is a specific exception for `svc_jc_adsync`, not a general setting for every service account.

Periodic manual password rotation and review remain necessary.

### **2.6.4 Identity Import Flow**

The identity import process follows this sequence:

1. An employee account is created or updated in Active Directory.
2. The employee is included in `GG_JumpCloud_ADI_Import` if the identity is approved for import.
3. The JumpCloud AD Import Agent reads the selected identities from Active Directory.
4. The agent transfers the relevant identity information to JumpCloud.
5. JumpCloud creates or updates the corresponding cloud directory identity.
6. The synchronized employee attributes become available for dynamic group evaluation.

Fourteen employee identities were successfully imported into JumpCloud during the documented implementation.

The failed `ama.mensah` onboarding record was not included in the imported employee population.

## **2.7 JumpCloud Directory and Dynamic Group Architecture**

JumpCloud acts as the cloud identity directory in the architecture.

It receives the selected employee identities from Active Directory through the AD Import Agent.

The synchronized Department attribute is used to organize employees into dynamic groups.

Three dynamic groups were configured:

| JumpCloud Dynamic Group | Membership Rule           |
| ----------------------- | ------------------------- |
| Role-IT                 | Department equals IT      |
| Role-Finance            | Department equals Finance |
| Role-HR                 | Department equals HR      |

These groups provide department-based identity organization and access assignment.

For example, an employee whose synchronized Department attribute is `Finance` is evaluated against the `Role-Finance` membership rule.

The dynamic group configuration was teste, and an initial membership issue was corrected by updating the dynamic group permissions.

The dynamic groups are managed in JumpCloud and are separate from the original Active Directory security groups.

## **2.8 SAML 2.0 Authentication Architecture**

The project uses SAML 2.0 to demonstrate federated authentication between JumpCloud and an external test service provider.

The two main components are:

**Identity Provider (IdP):** JumpCloud

**Service Provider (SP):** RSA SAML Test Service

The SAML application used in JumpCloud is the built-in `DEMO - RSA` application.

The `Role-Finance` dynamic group was assigned to the application.

### **2.8.1 SAML Federation Setup**

The federation was established through metadata exchange.

The implementation involved:

1. Obtaining the service provider metadata.
2. Importing the service provider metadata into the JumpCloud application configuration.
3. Exporting the JumpCloud identity provider metadata.
4. Using the identity provider metadata to configure the external SAML test service.
5. Assigning the `Role-Finance` group to the application.
6. Completing SAML testing and retaining screenshots as evidence.

### **2.8.2 Authentication Flow**

The logical authentication flow is:

1. An eligible employee attempts to access the RSA SAML Test Service.
2. The service provider initiates or redirects the authentication process to JumpCloud, depending on the login method.
3. JumpCloud authenticates the employee.
4. JumpCloud evaluates the employee's application assignment.
5. If the employee is assigned to the application, JumpCloud issues a SAML response.
6. The service provider validates the SAML response.
7. The employee is granted access according to the service provider's configuration.

The application assignment is based on the configured JumpCloud group.

The SAML implementation and its test evidence are documented separately in `08-saml-sso-implementation.md`.

## **2.9 Joiner, Mover and Leaver Architecture**

The Joiner, Mover and Leaver (JML) process demonstrates how identity changes in Active Directory are reflected in the connected JumpCloud environment.

Active Directory remains the authoritative identity source throughout the lifecycle.

### **2.9.1 Joiner Process**

The Joiner process represents the onboarding of a new employee.

The test identity was:

`joel.test`

The account was created as a Finance employee in Active Directory.

The identity was then included in the JumpCloud import process, where its department information could be used for dynamic group assignment.

### **2.9.2 Mover Process**

The Mover process represents an employee changing departments.

The test identity was:

`abena.frimpong`

The employee was transferred from Finance to IT.

The department information and corresponding Active Directory placement and group membership were updated to reflect the new department.

The synchronized Department attribute then provides the information used by JumpCloud's dynamic group rules.

### **2.9.3 Leaver Process**

The Leaver process represents an employee leaving the organization.

The test identity was:

`joel.test`

The Active Directory account was disabled.

The JumpCloud AD Import Agent was configured to use the `suspend` action when a corresponding Active Directory account is disabled.

This causes the corresponding JumpCloud identity to be suspended rather than unbound or deleted.

Suspension was selected to remove the user's access while retaining the identity record for administrative and audit purposes.

## **2.10 Active Directory Audit and Reporting Architecture**

The architecture includes a separate auditing and reporting component used to collect evidence from the on-premises Active Directory environment.

The PowerShell audit script is:

`Get-IAMAuditReport.ps1`

The script queries Active Directory and generates CSV reports containing identity and configuration information.

The audit process follows this sequence:

1. The audit script connects to the Active Directory environment.
2. It retrieves user and service account information.
3. It collects security group and group membership information.
4. It identifies privileged group membership.
5. It collects disabled and inactive account information.
6. It identifies accounts with missing attributes.
7. It retrieves organizational unit and Group Policy information.
8. It collects password policy information.
9. It generates the individual CSV reports and audit summary.

The completed implementation generated 13 reports:

- `01-AD-User-Inventory.csv`
- `02-AD-Service-Account-Inventory.csv`
- `03-AD-Group-Inventory.csv`
- `04-AD-Group-Membership.csv`
- `05-AD-Privileged-Group-Membership.csv`
- `06-AD-Disabled-Accounts.csv`
- `07-AD-Inactive-Accounts-90-Days.csv`
- `08-AD-Missing-Attributes.csv`
- `09-AD-OU-Inventory.csv`
- `10-AD-Domain-Password-Policy.csv`
- `11-AD-Fine-Grained-Password-Policies.csv`
- `12-AD-GPO-Inventory.csv`
- `13-AD-Audit-Summary.csv`

These reports provide evidence of the Active Directory environment at the time the audit was executed.

**Important distinction:** The audit script collects Active Directory information. It does not provide a complete record of JumpCloud authentication or SAML activity. Cloud authentication events was obtained separately through JumpCloud Directory Insights.

## **2.11 Communication and Integration Boundaries**

The architecture contains several communication boundaries between the on-premises environment and the cloud identity platform.

### **2.11.1 Internal Domain Communication**

DC01 and CLIENT01 communicate through the VMware NAT network.

DC01 provides Active Directory and DNS services to the domain environment.

CLIENT01 uses DC01 as its preferred DNS server so it can discover the domain controller and locate Active Directory services.

### **2.11.2 Active Directory and JumpCloud Communication**

The JumpCloud AD Import Agent runs on DC01 and communicates with the JumpCloud cloud platform.

The integration requires outbound HTTPS connectivity to the appropriate JumpCloud services.

The integration preparation also included checking LDAPS availability on port 636.

The architecture uses the dedicated service identity `svc_jc_adsync` and the import scope group `GG_JumpCloud_ADI_Import` to control the integration.

The integration is designed to avoid unnecessary administrative privileges and unnecessary exposure of employee and service identities.

### **2.11.3 JumpCloud and SAML Service Provider Communication**

JumpCloud acts as the identity provider for the configured SAML application.

The RSA SAML Test Service acts as the service provider.

The two systems exchange SAML authentication information using the federation configuration established through metadata exchange.

The SAML application assignment is controlled through the configured JumpCloud group.

## **2.12 Identity Authority and Data Ownership**

Active Directory remains authoritative for employee identity information and passwords.

JumpCloud receives the selected identities through the AD Import Agent and uses synchronized attributes to support cloud identity management.

The responsibilities are divided as follows:

| Component                        | Responsibility                                                  |
| -------------------------------- | --------------------------------------------------------------- |
| Active Directory                 | Authoritative employee identity source                          |
| Active Directory DNS             | Domain name resolution and domain controller discovery          |
| PowerShell onboarding script     | Automated employee provisioning                                 |
| Active Directory security groups | Department and administrative group classification              |
| ServiceAccounts OU               | Storage and organization of non-human identities                |
| `svc_jc_adsync`                  | Dedicated directory integration identity                        |
| `GG_JumpCloud_ADI_Import`        | Controls employee identities selected for import                |
| JumpCloud directory              | Stores imported employee identities                             |
| JumpCloud dynamic groups         | Organizes users according to synchronized department attributes |
| JumpCloud SAML application       | Provides the configured federated application assignment        |
| RSA SAML Test Service            | External SAML service provider                                  |
| PowerShell audit script          | Collects Active Directory identity and configuration evidence   |

The integration does not use bidirectional synchronization or JumpCloud-to-Active Directory writeback.

This separation helps prevent conflicting identity authorities and makes it clear where employee identity changes should originate.

## **2.13 Security Design Principles**

Several security principles influenced the architecture.

**1. Centralized identity authority**

Active Directory remains the authoritative identity source for the on-premises employee population.

**2. Least privilege**

The JumpCloud integration uses a dedicated service identity instead of Domain Admin membership.

**3. Separation of identities**

Employee accounts, security groups and service accounts are stored and managed separately.

**4. Group-based access management**

Access classification is performed through security group membership and JumpCloud dynamic groups rather than relying entirely on individual user assignments.

**5. Controlled identity synchronization**

The AD Import Agent uses a defined import scope to select the employee identities that should be imported into JumpCloud.

**6. Lifecycle-based access removal**

Disabling an employee account in Active Directory triggers the configured suspension behavior in JumpCloud.

**7. Auditability**

PowerShell-generated reports provide visibility into Active Directory users, groups, privileged membership, service accounts and security configuration.

**8. Protection of authentication secrets**

Passwords, password hashes, private keys, API keys, Connect Keys, and other authentication secrets are not included in public project documentation or repository evidence.

## **2.14 Architecture Limitations**

The architecture represents a controlled hybrid IAM lab rather than a complete production enterprise deployment.

The following limitations apply:

- The environment uses a single writable Domain Controller, DC01.
- CLIENT01 is the only domain-joined client workstation in the documented environment.
- The lab uses VMware NAT networking rather than a production enterprise network.
- Employee onboarding is driven by a CSV file rather than a live HR information system.
- The JumpCloud integration is one-way, without cloud-to-Active Directory writeback.
- The JumpCloud AD Import Agent is installed on the Domain Controller because the lab does not have a separate Windows Server member machine.
- The `svc_jc_adsync` account has a password-expiration exception requiring periodic manual rotation.
- The lab does not implement a full enterprise access request and approval workflow.
- The environment does not provide high availability or a second Domain Controller.
- Active Directory audit reports do not replace JumpCloud authentication event logs.

These limitations define the current implementation and provide opportunities for future improvements.

## **2.15 Architecture Summary**

The architecture connects on-premises identity management with cloud-based identity services through a controlled, one-way integration.

The complete identity management process begins with employee records supplied through a CSV file. PowerShell automates account creation in Active Directory, where employee identities are organized into department-specific OUs and security groups.

The JumpCloud AD Import Agent imports the selected employee identities into JumpCloud using a dedicated service account and a defined import scope.

JumpCloud evaluates synchronized department attributes to manage dynamic group membership. The configured `Role-Finance` group is assigned to the DEMO - RSA SAML application, allowing the project to demonstrate federated authentication with an external SAML service provider.

Employee lifecycle changes are initiated in Active Directory and reflected in JumpCloud through the integration. Separately, PowerShell audit automation collects Active Directory information into structured CSV reports.

Together, these components demonstrate a hybrid IAM architecture incorporating identity provisioning, directory integration, access governance, federated authentication, lifecycle management and auditing.
