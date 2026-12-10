12. Testing and Results
12.1 Overview
This document consolidates the testing activities and results from the Enterprise IAM Lifecycle Management Lab.

The purpose of the testing phase was to verify that the implemented identity management components worked together as intended, rather than simply confirming that individual configurations existed.

Testing covered:
- Active Directory infrastructure and domain configuration.
- PowerShell identity provisioning.
- Service-account governance.
- Active Directory-to-JumpCloud integration.
- Dynamic group membership and department transitions.
- SAML 2.0 authentication and application authorization.
- Joiner, Mover, and Leaver (JML) lifecycle operations.
- PowerShell-based Active Directory auditing.
The implementation and testing exercises were completed, and the resulting screenshots and report files were retained as project evidence. The results below distinguish successful test outcomes from the one provisioning exception encountered during the initial employee onboarding run.
12.2 Test Environment
Component	Configuration
Virtualization platform	VMware Workstation
Domain controller	DC01
Server operating system	Windows Server 2022
Client operating system	Windows 10
Active Directory domain	asap.corp.com
Identity provider	JumpCloud
Directory integration	JumpCloud AD Import Agent
Integration service account	svc_jc_adsync
SAML application	DEMO - RSA
SAML Service Provider	RSA SAML Test Service
Automation language	PowerShell

The environment used synthetic employee identities and a hybrid identity architecture in which Active Directory remained the authoritative source for employee identity information.
12.3 Active Directory Infrastructure Testing
The first set of tests focused on verifying the on-premises directory environment.
Test ID	Test Description	Expected Result	Outcome
AD-01	Verify domain deployment	Active Directory domain is operational	Passed
AD-02	Verify DNS configuration	Domain name resolution works within the lab	Passed
AD-03	Verify organizational unit structure	Employee, security group, and service-account OUs exist	Passed
AD-04	Verify domain-joined workstation	Windows 10 client is joined to the domain	Passed
AD-05	Verify department security groups	IT, Finance, and HR groups are available	Passed
AD-06	Verify password policy	Configured password requirements are applied	Passed
AD-07	Verify account lockout policy	Configured lockout settings are present	Passed

The infrastructure established the foundation for subsequent provisioning, integration, authentication, and lifecycle testing.
12.4 PowerShell Identity Provisioning Testing
The onboarding automation was tested using a CSV containing 15 synthetic employee records.

The employees were distributed across three departments:
Department	Employee Records
IT	5
Finance	5
HR	5
Total	15

The onboarding script, Invoke-JMLOnboarding.ps1, was used to create the accounts, place them in the appropriate organizational units, assign department security groups, and record execution outcomes.
Test results
Test ID	Test Description	Result
PROV-01	Process employee records from CSV	Passed
PROV-02	Generate usernames from employee names	Passed
PROV-03	Validate required input fields	Passed
PROV-04	Check for duplicate usernames and email addresses	Passed
PROV-05	Validate department values	Passed
PROV-06	Place employees in department OUs	Passed
PROV-07	Assign department security groups	Passed
PROV-08	Securely request initial passwords	Passed
PROV-09	Require password change at first logon	Passed
PROV-10	Generate provisioning execution logs	Passed
PROV-11	Execute preview using -WhatIf	Passed

Actual provisioning result
14
Successfully provisioned

1
Failed record





14 of 15 employee records successfully provisioned (93.33%).

The account ama.mensah failed during provisioning because the initial password did not satisfy the domain password policy.

The other 14 employee accounts were successfully provisioned. The failed record was not included in the subsequent JumpCloud import.

This result demonstrates both successful automation and the script's ability to identify and record a provisioning failure rather than silently treating every input record as successful. 
Pasted text(7).txt
 Everything done 1.docx

12.5 Service-Account Governance Testing
Three dedicated service accounts were created and governed within Active Directory.
Test ID	Test Description	Result
SVC-01	Create dedicated JumpCloud integration account	Passed
SVC-02	Create application service account	Passed
SVC-03	Create backup service account	Passed
SVC-04	Place service identities in dedicated OU	Passed
SVC-05	Assign service-account classification group	Passed
SVC-06	Record account ownership and purpose	Passed
SVC-07	Apply interactive logon restrictions	Passed
SVC-08	Verify integration account is not a Domain Admin	Passed

The integration account's non-expiring password setting was an intentional exception required for the configured integration. It remains subject to manual review and rotation.
12.6 Active Directory and JumpCloud Integration Testing
The integration stage tested whether employee identities could be imported from Active Directory into JumpCloud through the AD Import Agent.
Integration validation
Test ID	Test Description	Result
JC-01	Install AD Import Agent on DC01	Passed
JC-02	Configure dedicated integration service account	Passed
JC-03	Configure AD-authoritative integration	Passed
JC-04	Configure directory import scope	Passed
JC-05	Verify integration service operation	Passed
JC-06	Import employee identities into JumpCloud	Passed
JC-07	Synchronize supported user attributes	Passed
JC-08	Configure disablement behavior to suspend	Passed
JC-09	Configure dissociation behavior to unbind	Passed

Actual import result
14 identities imported
Fourteen employee identities were successfully imported into JumpCloud. The failed ama.mensah onboarding record was excluded.

This confirmed that the directory integration was operational and that the successfully provisioned Active Directory identities could be brought into the cloud identity platform. 
Pasted text(7).txt

12.7 Dynamic Group and Access Governance Testing
Three dynamic user groups were configured in JumpCloud using the synchronized Department attribute.
Dynamic Group	Membership Rule
Role-IT	Department equals IT
Role-Finance	Department equals Finance
Role-HR	Department equals HR

Initial membership validation
The expected membership distribution for the 14 imported employees was:
Group	Expected Membership
Role-IT	4
Role-Finance	5
Role-HR	5
Total	14

The initial dynamic membership issue encountered during configuration was corrected. The group rules were tested and the resulting memberships were validated.
Department transition test
The test used abena.frimpong, whose original department was Finance.
Test Step	Expected Behavior	Result
Record original Finance department	User belongs to Finance	Passed
Change Department in AD to IT	Updated attribute synchronizes to JumpCloud	Passed
Evaluate dynamic group membership	User leaves Role-Finance	Passed
Evaluate IT membership	User joins Role-IT	Passed
Restore original department	User returns to Finance	Passed

The exercise demonstrated that changing an employee's department in the authoritative directory could update the corresponding dynamic group membership in JumpCloud.

The employee's original Finance department was restored after the test. 
Everything done 1.docx
 Everything done 1.docx

12.8 SAML 2.0 Authentication Testing
The SAML implementation used:
- JumpCloud as the Identity Provider.
- The built-in DEMO - RSA application.
- The RSA SAML Test Service as the Service Provider.
- Role-Finance as the authorized application group.
The testing covered the configuration, authentication, and authorization aspects of the SAML implementation.
SAML test results
Test ID	Test Description	Result
SAML-01	Download Service Provider metadata	Passed
SAML-02	Import SP metadata into JumpCloud	Passed
SAML-03	Configure the IdP Entity ID	Passed
SAML-04	Configure user attribute mappings	Passed
SAML-05	Activate the SAML connector	Passed
SAML-06	Export JumpCloud IdP metadata	Passed
SAML-07	Upload IdP metadata to the RSA test service	Passed
SAML-08	Assign Role-Finance to the application	Passed
SAML-09	Test IdP-initiated SSO	Passed
SAML-10	Test SP-initiated SSO	Passed
SAML-11	Inspect SAML identity attributes	Passed
SAML-12	Test unauthorized user access	Passed
SAML-13	Test access removal after group transition	Passed

Authentication and authorization results
The tests demonstrated the following:
1. A Finance user authorized through Role-Finance could authenticate through the configured SAML application.
2. Both IdP-initiated and SP-initiated authentication flows were tested.
3. The RSA test service displayed the identity attributes transmitted in the SAML assertion.
4. An unauthorized user was tested against the group-based application assignment.
5. Access removal was tested following the department-based group transition.
The attribute inspection covered the employee identity information configured for transmission, including first name, last name, email, department, and username.

An earlier staged-account issue was addressed by activating the test identity before authentication testing. The SAML tests were subsequently completed, and screenshots were retained. 
Everything done 1.docx
 Everything done 1.docx

12.9 Joiner, Mover, and Leaver Testing
The JML exercise validated identity lifecycle operations across Active Directory and JumpCloud.
Joiner test — joel.test
A new Finance employee identity was created using the existing PowerShell onboarding automation.
Test Step	Expected Result	Outcome
Add employee record to onboarding CSV	Record is available for processing	Passed
Execute onboarding automation	AD account is created	Passed
Place account in Finance OU	Correct OU assignment	Passed
Assign GRP_Finance_Users	Finance group membership established	Passed
Import into JumpCloud	User identity appears in JumpCloud	Passed
Evaluate dynamic group membership	User joins Role-Finance	Passed
Activate test account and authenticate	Finance SSO test can be performed	Passed

Mover test — abena.frimpong
The mover exercise simulated an employee transferring from Finance to IT.
Test Step	Expected Result	Outcome
Record original Finance identity state	Original department and group membership established	Passed
Update department in AD	Department changes to IT	Passed
Move account to IT OU	Correct OU assignment	Passed
Update AD security groups	Finance membership removed and IT membership added	Passed
Synchronize to JumpCloud	Updated department is reflected in cloud identity	Passed
Evaluate dynamic group membership	Role-Finance removed and Role-IT added	Passed
Restore original department	Employee returns to Finance	Passed

Leaver test — joel.test
The leaver exercise validated account disablement and cloud identity suspension.
Test Step	Expected Result	Outcome
Disable account in Active Directory	AD account becomes disabled	Passed
Process account change through AD Import Agent	Disablement is synchronized	Passed
Check JumpCloud account	Corresponding user becomes Suspended	Passed
Verify access revocation	Suspended identity cannot continue using assigned JumpCloud resources	Passed
Retain identity record	Account is suspended rather than permanently deleted	Passed

The leaver test demonstrated the configured relationship between Active Directory account disablement and JumpCloud suspension.

Together, the three exercises demonstrated the Joiner → Mover → Leaver lifecycle across the hybrid identity environment. 
Everything done 1.docx
 Everything done 1.docx
 Pasted text(7).txt

12.10 Active Directory Audit and Reporting Testing
The final technical test involved executing the PowerShell audit script:

Get-IAMAuditReport.ps1

The script queried the actual Active Directory environment and generated 13 CSV reports.
Audit results
13 reports generated
Test ID	Test Description	Outcome
AUD-01	Execute audit script against Active Directory	Passed
AUD-02	Generate user inventory	Passed
AUD-03	Generate service-account inventory	Passed
AUD-04	Generate group inventory	Passed
AUD-05	Generate group membership report	Passed
AUD-06	Generate privileged group membership report	Passed
AUD-07	Generate disabled-account report	Passed
AUD-08	Generate 90-day inactive-account report	Passed
AUD-09	Generate missing-attributes report	Passed
AUD-10	Generate OU inventory	Passed
AUD-11	Generate domain password-policy report	Passed
AUD-12	Generate fine-grained password-policy report	Passed
AUD-13	Generate GPO inventory and audit summary	Passed

The generated reports were retained as evidence of the audit exercise. The audit summary consolidates directory counts and selected configuration information.

The reports are based on Active Directory data. They should not be interpreted as a complete record of JumpCloud authentication events or SAML sessions. 
Everything done 1.docx
 Everything done 1.docx

12.11 Consolidated Testing Summary
The following table summarizes the major implementation and testing areas.
Testing Area	Main Result
Active Directory infrastructure	Domain and client environment operational
PowerShell provisioning	14 of 15 initial employee records successfully provisioned
Service-account governance	Three dedicated service accounts created and governed
JumpCloud integration	14 employee identities imported successfully
Dynamic groups	Three department-based groups configured and tested
Department transition	Finance-to-IT membership change tested and restored
SAML 2.0	IdP-initiated and SP-initiated authentication tested
SAML authorization	Authorized and unauthorized access tested
JML lifecycle	Joiner, Mover, and Leaver exercises completed
Leaver synchronization	AD disablement reflected as JumpCloud suspension
Audit automation	Thirteen CSV reports generated

12.12 Evidence Organization
The project evidence is organized by implementation stage.
evidence/
│
├── 01-active-directory/
│
├── 02-powershell-automation/
│
├── 03-service-account-governance/
│
├── 04-jumpcloud-integration/
│
├── 05-dynamic-groups/
│
├── 06-saml-sso/
│
├── 07-lifecycle-management/
│
└── 08-audit-reports/
    ├── audit-execution/
    ├── audit-summary/
    └── csv-reports/


The evidence package includes screenshots of the implemented configurations and test results, together with the generated audit reports.

For the public GitHub repository, sensitive information should be sanitized. The original reports should be retained privately as source evidence.
12.13 Known Limitations
Although the lab's implementation and planned tests were completed, the environment has boundaries that should be considered when interpreting the results.
- The environment uses a single Active Directory domain controller rather than a highly available domain-controller architecture.
- Employee identities and organizational records are synthetic.
- Employee provisioning uses CSV input rather than a live HR system.
- Active Directory-to-JumpCloud synchronization is one-way.
- The integration service account has a documented password-expiration exception requiring manual review and rotation.
- The lab does not implement a full enterprise access-request and approval workflow.
- Existing Service Provider sessions may require separate termination even after application authorization is removed.
- The audit reports do not replace centralized monitoring of cloud authentication events.
- LastLogonDate is an approximate replicated timestamp, not a complete authentication history.
These limitations define the scope of the lab and provide opportunities for future development.
12.14 Final Project Outcome
The Enterprise IAM Lifecycle Management Lab successfully brought together the major components of a hybrid identity management environment.

The completed work demonstrated the ability to:
1. Deploy and administer an Active Directory domain.
2. Organize identities using OUs and security groups.
3. Automate employee provisioning using PowerShell.
4. Govern non-human identities and service accounts.
5. Integrate Active Directory with JumpCloud.
6. Configure department-based dynamic groups.
7. Implement and test SAML 2.0 federated authentication.
8. Manage Joiner, Mover, and Leaver identity lifecycle events.
9. Synchronize account disablement to cloud identity suspension.
10. Generate structured Active Directory audit reports.
The initial onboarding run had one password-policy failure, while the other 14 employee records were successfully provisioned. The remaining implementation stages and their documented exercises were completed, with screenshots and generated reports retained as evidence.

Overall result: The lab demonstrates a functioning hybrid IAM workflow connecting employee provisioning, directory synchronization, access governance, federated authentication, lifecycle management, and audit reporting.

Technical documentation complete
The 12 technical documents now cover the project from its overview and architecture through implementation, security controls, and testing results.

The next phase is to bring these documents, scripts, architecture diagrams, screenshots, and sanitized reports together into a professional GitHub repository.
