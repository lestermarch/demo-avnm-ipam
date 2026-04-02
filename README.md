# Azure Virtual Network Manager — IPAM Demo

Demonstrates Azure Virtual Network Manager's **IP Address Management (IPAM)** feature using Bicep and the Azure Developer CLI (`azd`). Deploy a hierarchical pool structure, create VNets with auto-allocated address space, check utilisation, and prove that the platform blocks overlapping CIDRs — all without touching a spreadsheet.

## What gets deployed

| Resource | Purpose |
|---|---|
| Azure Virtual Network Manager | Central network governance instance |
| Root IPAM pool (`10.0.0.0/8`) | Organisation-wide address reservation |
| Dev child pool (`10.10.0.0/16`) | Delegated to the Dev environment |
| Test child pool (`10.20.0.0/16`) | Delegated to the Test environment |
| Prod child pool (`10.30.0.0/16`) | Delegated to the Prod environment |

VNets created during the walkthrough are auto-allocated from the Dev and Prod pools — no manual CIDR entry required.

## Prerequisites

- An Azure subscription with **Owner** or **Network Contributor** role
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (`az`)
- [Azure Developer CLI](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd) (`azd`)
- [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install) (ships with Azure CLI)
- PowerShell 7+

> **Region note:** IPAM is available in most regions where AVNM is supported. See [Azure Virtual Network Manager — products by region](https://azure.microsoft.com/explore/global-infrastructure/products-by-region/table) for the latest availability.

## Getting started

### 1. Sign in

```powershell
az login
azd auth login
```

### 2. Initialise the environment

```powershell
azd init -e ipam-demo
# When prompted, select the subscription and location
```

### 3. Deploy base infrastructure

```powershell
.\scripts\01-deploy-base.ps1
```

This runs `azd provision` to deploy the AVNM instance, root pool, and three child pools.

## Walkthrough

### Create a VNet in the Dev pool

```powershell
.\scripts\02-create-dev-vnet.ps1
```

Open **vnet-dev-001** in the portal and check its **Address space** — the CIDR was auto-assigned from the Dev pool (`10.10.0.0/16`) with no manual entry.

### Create a VNet in the Prod pool

```powershell
.\scripts\03-create-prod-vnet.ps1
```

**vnet-prod-001** receives a different CIDR from the Prod pool (`10.30.0.0/16`). Zero overlap is guaranteed by the platform.

### Check pool utilisation

```powershell
.\scripts\04-show-utilisation.ps1
```

Queries the AVNM REST API and prints allocated vs. available addresses for each child pool. The same data is visible in the portal under **AVNM > IP address management > IP address pools**.

### Test overlap prevention

```powershell
.\scripts\05-test-overlap.ps1
```

Attempts to deploy a VNet with a manually specified CIDR (`10.10.0.0/24`) that conflicts with an existing Dev pool allocation. The deployment **fails** with a validation error — conflicts are caught before any resource is created.

### IaC integration

The reusable Bicep module at `infra/modules/ipam-vnet.bicep` uses the `ipamPoolPrefixAllocations` property to request address space from a pool at deployment time. No hardcoded CIDRs required.

## Cleanup

```powershell
.\scripts\99-cleanup.ps1
```

Runs `azd down --force --purge` to remove all deployed resources.

## Project structure

```
├── infra/
│   ├── main.bicep              # AVNM instance + root pool + child pools
│   ├── main.bicepparam         # AZD parameter file
│   ├── overlap-test.bicep      # Intentionally conflicting VNet for overlap demo
│   └── modules/
│       └── ipam-vnet.bicep     # Reusable VNet module with IPAM auto-allocation
├── scripts/
│   ├── 00-resolve-env.ps1      # Shared environment variable resolution
│   ├── 01-deploy-base.ps1      # Deploy base infrastructure
│   ├── 02-create-dev-vnet.ps1  # Create Dev VNet
│   ├── 03-create-prod-vnet.ps1 # Create Prod VNet
│   ├── 04-show-utilisation.ps1 # Display pool utilisation
│   ├── 05-test-overlap.ps1     # Overlap prevention demo
│   └── 99-cleanup.ps1          # Tear down all resources
├── azure.yaml                  # Azure Developer CLI configuration
├── .gitignore
├── LICENSE
└── README.md
```

## Resources

- [Azure Virtual Network Manager documentation](https://learn.microsoft.com/azure/virtual-network-manager/)
- [IPAM overview](https://learn.microsoft.com/azure/virtual-network-manager/concept-ip-address-management)
- [Deploy IPAM pools with Bicep](https://learn.microsoft.com/azure/virtual-network-manager/deploy-ip-address-management-pools-bicep)

## License

This project is licensed under the [MIT License](LICENSE).
