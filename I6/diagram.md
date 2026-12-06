# Task I6 Diagram — Delegated Workload Role Admin with Ceiling (ap-south-1)

- [DevOps Contractor: contractor-i6]
  - Allowed: Create/update workload roles ONLY with PermissionsBoundary = bootcamp-i6-workload-ceiling
  - Allowed: iam:PassRole on roles tagged/prefixed for workloads + ec2:AssociateIamInstanceProfile / ecs:* pass
  - Denied: iam:CreatePolicy, iam:DeleteRolePermissionsBoundary, modifying/escalating own user/group, creating/editing roles without boundary or beyond ceiling

- [Permissions Boundary Ceiling: bootcamp-i6-workload-ceiling]
  - Caps maximum permissions any contractor-managed workload role can ever exercise
