# Terraform-managed AKS sample

This repository is a learning example for creating an Azure Kubernetes Service (AKS) cluster with Terraform and Azure Pipelines. It is not a production landing zone. The checked-in configuration now defaults to a private API server, Azure CNI Overlay with Cilium, Microsoft Entra administrator access, and an internal Kubernetes Service.

## Version baseline

The checked-in versions were reviewed against official release documentation on 2026-12-06:

| Component | Pinned version | Source |
| --- | --- | --- |
| Terraform CLI | 1.17.3 | [HashiCorp releases](https://releases.hashicorp.com/terraform/) |
| AzureRM provider | 5.16.x constraint; exact selection in the lock file | [Terraform Registry](https://registry.terraform.io/providers/hashicorp/azurerm/latest) |
| AzureAD provider | 3.10.x constraint; exact selection in the lock file | [Terraform Registry](https://registry.terraform.io/providers/hashicorp/azuread/latest) |
| Random provider | 3.9.x constraint; exact selection in the lock file | [Terraform Registry](https://registry.terraform.io/providers/hashicorp/random/latest) |
| AKS Kubernetes | 1.37 minor | [Microsoft supported versions](https://learn.microsoft.com/en-us/azure/aks/supported-kubernetes-versions) |
| NGINX demo image | 1.30.8 stable, pinned by multi-platform digest | [NGINX stable releases](https://nginx.org/en/download.html), [NGINX unprivileged image](https://hub.docker.com/r/nginx/nginx-unprivileged/) |

AKS releases can take time to reach every region. Confirm that Kubernetes 1.37 is available in the selected region before the first deployment. Review the supported-version calendar before each upgrade. The provider lock file records the exact provider builds/checksums used by Terraform.

## Important access and infrastructure requirements

Before running an Azure deployment, configure these items in Azure DevOps:

1. Replace the clearly nonfunctional service-connection placeholders in the pipeline with separate Azure Resource Manager service connections for state storage, Dev, and QA. Prefer workload identity federation. Grant the state identity only the required Blob data access; grant deployment identities only the Azure and Entra permissions they need.
2. Replace the backend resource-group and storage-account placeholders with the existing state-storage resources. Enable storage networking restrictions, blob versioning and soft delete, and restrict pipeline artifact/state access. Do not commit state, saved plans, secrets, or credentials.
3. Upload separate Linux SSH public-key files to Azure DevOps Secure Files using the names referenced in the Dev and QA plan jobs. These are public keys; do not upload private keys.
4. Create a protected pipeline variable named AKS_ADMINISTRATOR_MEMBER_OBJECT_IDS containing a JSON list of valid Microsoft Entra user/group object IDs, for example a list with one UUID. The plan will fail safely if this value is missing or invalid. Limit membership to the small operator group that should administer the cluster.
5. Configure the Dev and QA Azure DevOps Environments with approval/check policies and limit who can queue or approve this pipeline. The YAML also pauses for ManualValidation before each apply; set its approver group and notification recipients to the organization’s actual reviewer group before enabling deployments.
6. If the repository is in Azure Repos, add a branch policy requiring the validation pipeline to pass before merging to main. YAML PR triggers alone do not replace Azure Repos branch policies.

The YAML sets both CI and YAML PR triggers to `none`, so pushes and pull requests do not start this pipeline automatically. An Azure Repos branch policy can still queue it automatically; remove or disable any such policy if all runs must be manual.

The service connection, backend, Secure Files, and approver names in the YAML are intentionally nonfunctional placeholders. The pipeline should not be expected to deploy until an administrator replaces them with environment-specific values.

## Local, non-cloud validation

Install the pinned Terraform CLI version and run these commands from terraform-code. They do not configure or contact the Azure backend:

    terraform fmt -check -recursive
    terraform init -backend=false -input=false -lockfile=readonly
    terraform validate -no-color

The actual plan/apply path uses the Azure DevOps service connections and remote state. Do not run local apply. Review the generated plan and receive the pipeline approval before any apply.

Changing an existing AKS cluster to a private API endpoint or changing its network data plane can require cluster replacement or node reimaging. This repository has no access to your live state, so inspect every plan for replacement, upgrade, or data-loss actions before approving it. The checks in a static review do not prove that a particular region, subscription quota, VM SKU, service connection, or private network path is available.

## Pipeline flow

Queue the pipeline manually to run validation. Deployment stages proceed only when the manually queued run uses `main`:

1. Plan Dev and publish a run-scoped Terraform plan artifact.
2. Pause for a manual plan review, then apply that exact plan to the protected Dev environment.
3. Plan QA from QA state, pause for another manual review, then apply that exact plan to the protected QA environment.

Plan artifacts can contain sensitive values. Restrict access and retention to the deployment team. Apply stages reinitialize the same environment-specific backend and consume the artifact from the same pipeline run; they do not generate a fresh plan.

## AKS and workload notes

- The cluster API server is private and uses the AKS-managed private DNS zone. Administrative clients need network connectivity and DNS resolution to the cluster VNet; the pipeline provisions Azure resources but does not run kubectl commands.
- Azure CNI Overlay with Cilium is configured for network-policy support. Use explicit Kubernetes NetworkPolicy resources when workloads need pod-level isolation.
- Local accounts are disabled. Entra membership is supplied to the plan through the protected pipeline variable.
- The NGINX Deployment runs as a non-root user with a read-only root filesystem, resource limits, probes, and two replicas. The Service is ClusterIP and is not internet-facing. Use a reviewed private ingress/Gateway and TLS configuration if external access is required.
- Apply the Kubernetes manifests only after connecting through an authorized private network:

      kubectl apply -f kubernetes-files/
      kubectl port-forward -n demo service/myapp1-systemnode 8080:80

- The system pool has a minimum of two nodes, and the Log Analytics workspace ingests data. Estimate costs for the chosen region and lab duration, set budget alerts, and remove lab resources when finished.

## Credential handling and repository history

No usable Windows administrator password or private key is checked in. The inactive Windows node-pool example remains commented and explains that its profile password must come from a protected secret input if Windows nodes are added later.

The old default password was committed in earlier Git history. Removing it from the current files does not remove it from clones, forks, cached artifacts, or previous commits. Rotate it anywhere it may have been used; do not reuse it. If policy requires removing it from history, coordinate a repository-wide history rewrite (for example, with git filter-repo), force-update the remote only after approval, and have collaborators re-clone or clean their clones. This change does not rotate external credentials or rewrite Git history.

## Teardown

No automatic destroy stage is enabled. Use a separately reviewed destroy plan with the same environment-specific backend and approvals. Confirm the target environment and inspect the complete destroy plan before approving it; never delete the shared Terraform state storage as part of an AKS lab teardown.
