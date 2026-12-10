# **07. Dynamic Groups and Access Governance**

## **7.1 Overview**

This stage implemented department-based dynamic group membership in JumpCloud using employee Department attributes synchronized from Active Directory.

The objective was to ensure that employee identities are automatically organized into the appropriate groups based on their department, rather than requiring administrators to maintain every cloud group membership manually.

Active Directory remained the authoritative identity source. JumpCloud consumed the synchronized Department attribute and used it to determine dynamic group membership.

## **7.2 Dynamic Group Design**

Three dynamic user groups were configured in JumpCloud to represent the organization's departments.

| JumpCloud Group | Membership Attribute | Condition | Value     |
| --------------- | -------------------- | --------- | --------- |
| `Role-IT`       | Department           | Equals    | `IT`      |
| `Role-Finance`  | Department           | Equals    | `Finance` |
| `Role-HR`       | Department           | Equals    | `HR`      |

The membership conditions were based on the Department attribute imported from Active Directory. This meant that the group assignment logic depended on the employee's synchronized department value, not on manually maintained individual membership lists.

## **7.3 Department Attribute Synchronization**

Before configuring the dynamic groups, the Department attribute was checked on imported JumpCloud user profiles.

The expected values were:

- IT employees: `IT`
- Finance employees: `Finance`
- HR employees: `HR`

The values needed to match the dynamic group conditions exactly. This was important because the rules relied on matching the department attribute against the configured value.

The attribute originated in Active Directory and was synchronized into JumpCloud through the Active Directory Import Agent.

## **7.4 Dynamic Group Configuration**

The three groups were configured in JumpCloud under **Identity Management → User Groups**.

For each group, the membership controls were set to **Dynamic**, with the membership condition configured to match the relevant Department value.

The resulting configuration was:

**Role-IT**

- Membership type: Dynamic
- Attribute: Department
- Operator: Equals
- Value: `IT`

**Role-Finance**

- Membership type: Dynamic
- Attribute: Department
- Operator: Equals
- Value: `Finance`

**Role-HR**

- Membership type: Dynamic
- Attribute: Department
- Operator: Equals
- Value: `HR`

The configuration was intended to keep department-based group membership aligned with the employee attributes synchronized from Active Directory.

## **7.5 Membership Validation and Troubleshooting**

After configuring the groups, the initial membership behavior was checked. An initial membership issue was encountered and subsequently corrected by updating the dynamic group configuration.

The dynamic group configuration was tested, and the membership issue was resolved. The final implementation retained the three department-based groups and their corresponding Department matching rules.
The original test plan expected the 14 successfully imported employee identities to be distributed as follows:

| Dynamic Group  | Expected Members |
| -------------- | ---------------- |
| `Role-IT`      | 4                |
| `Role-Finance` | 5                |
| `Role-HR`      | 5                |
| **Total**      | **14**           |

These figures represent the expected initial distribution documented for the lab, not a separately verified final membership count. The `ama.mensah` account was excluded because it had not been successfully imported into JumpCloud.

## **7.6 Access Governance**

The dynamic groups provided a centralized way to organize users according to their departments and use group membership as the basis for application access assignments.

Instead of assigning the SAML application separately to individual employees, the lab used the `Role-Finance` group as the authorized group for the `DEMO - RSA` application in JumpCloud.

This established the following access relationship:

| Group          | Department | SAML Application Assignment |
| -------------- | ---------- | --------------------------- |
| `Role-IT`      | IT         | Not assigned                |
| `Role-Finance` | Finance    | Assigned                    |
| `Role-HR`      | HR         | Not assigned                |

The application assignment was configured during the subsequent SAML implementation stage. The dynamic groups established the department-based membership structure used by that access policy.
This approach demonstrates group-based access governance: application access is assigned to a group, while membership in that group is determined by the user's synchronized department attribute.

## **7.7 Relationship with Identity Lifecycle Management**

Dynamic group membership also supports identity lifecycle management.

When an employee changes departments in Active Directory, the Department attribute can be synchronized to JumpCloud. The updated attribute can then affect the employee's membership in the corresponding dynamic groups.

For example, an employee transferring from Finance to IT should transition from `Role-Finance` to `Role-IT` after synchronization and dynamic membership evaluation.

This relationship was particularly relevant to the mover exercise involving `abena.frimpong`, which was documented as part of the subsequent Joiner-Mover-Leaver implementation.

## **7.8 Security and Governance Considerations**

The implementation demonstrates several identity governance principles:

- **Attribute-driven membership:** Department attributes determine dynamic group membership.
- **Centralized access assignment:** Application access is assigned through groups rather than individually to every user.
- **Consistent identity authority:** Active Directory remains the authoritative source for employee department information.
- **Reduced manual administration:** Dynamic membership reduces the need for administrators to manually maintain department-based group membership.
- **Lifecycle alignment:** Department changes can be reflected in cloud group membership after synchronization.

Dynamic group membership alone does not guarantee that every downstream application session is immediately terminated when access is revoked. Existing application sessions need to expire or be separately terminated.

## **7.9 Stage Outcome**

The dynamic group and access governance stage established three department-based JumpCloud groups:

- `Role-IT`
- `Role-Finance`
- `Role-HR`

Each group uses the synchronized Department attribute from Active Directory to determine membership. The initial membership issue encountered during configuration was corrected, and the dynamic group configuration was tested.

The groups subsequently provided the foundation for assigning the `DEMO - RSA` SAML application to the Finance department group.
