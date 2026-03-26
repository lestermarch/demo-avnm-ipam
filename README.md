# Azure Virtual Network Manager — IPAM Demo

Demonstrates Azure Virtual Network Manager's **IP Address Management (IPAM)** feature: hierarchical pool creation, auto-allocated VNet address space, utilisation tracking, and overlap prevention.

## What gets deployed

| Resource | Purpose |
|---|---|
| Azure Virtual Network Manager | Central network governance instance |
| Root IPAM pool (`10.0.0.0/8`) | Organisation-wide address reservation |
| Dev child pool (`10.10.0.0/16`) | Delegated to the Dev environment |
| Test child pool (`10.20.0.0/16`) | Delegated to the Test environment |
| Prod child pool (`10.30.0.0/16`) | Delegated to the Prod environment |

During the demo, VNets are created in the Dev and Prod pools with **auto-allocated** address space — no manual CIDR entry required.

## Prerequisites

- An Azure subscription with **Owner** or **Network Contributor** role
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (`az`) installed
- [Azure Developer CLI](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd) (`azd`) installed
- [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install) (ships with Azure CLI)
- PowerShell 7+ recommended

> **Region note:** IPAM is generally available in most regions where AVNM is available. Exceptions include Chile Central, Jio India West, Malaysia West, Qatar Central, South Africa West, and West India. See [Azure Virtual Network Manager regions](https://azure.microsoft.com/explore/global-infrastructure/products-by-region/table).

---

## Pre-Demo Setup

### 1. Sign in

```powershell
az login
azd auth login
```

### 2. Initialise the environment

```powershell
azd init -e ipam-demo
# When prompted, select the subscription and location (e.g. uksouth)
```

### 3. Deploy base infrastructure

```powershell
.\scripts\01-deploy-base.ps1
```

This runs `azd provision` which deploys the AVNM instance, root pool, and three child pools.

### 4. Prepare browser tabs

Open the following in your browser before starting the demo:

1. **AVNM blade** — Portal > Azure Virtual Network Manager > your instance
2. **IP address pools** — AVNM > IP address management > IP address pools
3. **Azure Monitor network insights** — Monitor > Networks (optional)
4. **Target subscription** — Subscriptions blade

---

## Demo Runthrough

### Section 1 — The Problem (2 min)

**No script needed — talking points only.**

- Show a mock spreadsheet or blank screen: *"This is how most teams track IP space today."*
- Highlight risks:
  - Overlapping CIDRs cause deployment failures
  - No visibility across subscriptions
  - Manual tracking doesn't scale
- Frame the ask: *"What if Azure just managed this for you?"*

---

### Section 2 — AVNM Instance & IPAM Pool Creation (5 min)

The base infrastructure is already deployed. Walk through it in the portal:

1. Navigate to **Azure Virtual Network Manager** in the portal
2. Open the **IP address pools** blade under **IP address management**
3. Show the **root pool** (`10.0.0.0/8`) — this is the org-wide address reservation
4. Drill into the three **child pools**:
   - **Dev** — `10.10.0.0/16`
   - **Test** — `10.20.0.0/16`
   - **Prod** — `10.30.0.0/16`
5. Point out: pools are **hierarchical**, CIDRs are **validated** — overlaps are blocked by the platform

**Optional — create a pool live in the portal:**

1. Click **+ Create** on the IP address pools blade
2. Show the parent pool selector and CIDR validation
3. Attempt to enter an overlapping CIDR to show the validation error

**Or via CLI:**

```powershell
# Example: create an additional child pool
az rest --method PUT `
    --url "/subscriptions/{sub}/resourceGroups/rg-ipam-demo/providers/Microsoft.Network/networkManagers/avnm-ipam-demo/ipamPools/ipam-staging?api-version=2024-05-01" `
    --body '{
        "location": "uksouth",
        "properties": {
            "displayName": "Staging Pool",
            "description": "Address space for the Staging environment.",
            "parentPoolName": "ipam-root",
            "addressPrefixes": ["10.40.0.0/16"]
        }
    }'
```

---

### Section 3 — VNet Creation with Auto-Allocation (5 min)

#### 3a. Create a VNet in the Dev pool

```powershell
.\scripts\02-create-dev-vnet.ps1
```

**In the portal:**
1. Open **vnet-dev-001** > **Address space**
2. Show that the CIDR was **auto-assigned** from the Dev pool — no manual entry
3. The VNet's address space falls within `10.10.0.0/16`

#### 3b. Create a VNet in the Prod pool

```powershell
.\scripts\03-create-prod-vnet.ps1
```

**In the portal:**
1. Open **vnet-prod-001** > **Address space**
2. Different CIDR, auto-assigned from the Prod pool (`10.30.x.x`)
3. **Zero overlap** with the Dev VNet — guaranteed by the platform

**Key message:** *"You never touch a spreadsheet again. The platform guarantees uniqueness."*

**Optional — create a VNet via the portal:**
1. Go to **Virtual networks** > **+ Create**
2. Under Address space, select **Allocate using IP address pools**
3. Choose the Test pool — address space is auto-assigned

---

### Section 4 — Utilisation Dashboard (3 min)

```powershell
.\scripts\04-show-utilisation.ps1
```

This queries the AVNM REST API and displays pool usage for Dev, Test, and Prod.

**In the portal:**
1. Return to **AVNM** > **IP address management** > **IP address pools**
2. Select any pool and open the **Allocations** view
3. Show pool usage percentages across Dev / Test / Prod
4. Highlight: remaining space is **calculated automatically** — no manual tracking
5. A platform team can see **org-wide IP usage in a single pane**

---

### Section 5 — Conflict Prevention in Action (3 min)

```powershell
.\scripts\05-test-overlap.ps1
```

This attempts to deploy a VNet with a manually specified CIDR (`10.10.0.0/24`) that conflicts with an existing allocation in the Dev pool. The deployment **should fail** with a validation error.

**In the portal:**
1. Try to create a VNet or pool with a CIDR that overlaps an existing allocation
2. Show the **validation error** returned by AVNM before any resource is deployed

**Key message:** *"Without this, the failure only shows up at deployment time — hours later. With IPAM, the conflict is caught before any resource is deployed."*

---

### Section 6 — Integration & Governance (3 min)

**Talking points — no script needed:**

- IPAM pools can be tied to **Network Groups** for topology and security rules
- **IaC support**: Bicep and Terraform modules can reference pool allocations programmatically (show `infra/modules/ipam-vnet.bicep` as an example)
- **Azure Policy** can enforce that all VNets must be allocated from a managed pool
- Multi-subscription support: AVNM scopes can span subscriptions and management groups

**Show the Bicep module:**

```powershell
# Open the VNet module to show IaC integration
code .\infra\modules\ipam-vnet.bicep
```

Highlight the `ipamPoolPrefixAllocations` property — this is how IaC references pool allocations with no hardcoded CIDRs.

---

### Wrap-Up (2 min)

Recap the three takeaways:

1. **Visibility** — single pane across all subscriptions
2. **Control** — hierarchical delegation by team/environment
3. **Automation** — no manual CIDR management, conflicts blocked at source

**Resources:**
- [Azure Virtual Network Manager documentation](https://learn.microsoft.com/azure/virtual-network-manager/)
- [IPAM overview](https://learn.microsoft.com/azure/virtual-network-manager/concept-ip-address-management)
- [Deploy IPAM pools with Bicep](https://learn.microsoft.com/azure/virtual-network-manager/deploy-ip-address-management-pools-bicep)

---

## Cleanup

```powershell
.\scripts\99-cleanup.ps1
```

This runs `azd down --force --purge` to remove all deployed resources and the resource group.

---

## Project Structure

```
anvm-ipam/
├── infra/
│   ├── main.bicep              # AVNM + root pool + child pools
│   ├── main.bicepparam         # AZD parameters
│   ├── overlap-test.bicep      # Intentionally conflicting VNet (Section 5)
│   └── modules/
│       └── ipam-vnet.bicep     # VNet with IPAM pool auto-allocation
├── scripts/
│   ├── 00-resolve-env.ps1      # Shared env var resolution
│   ├── 01-deploy-base.ps1      # Deploy base infra (Section 2)
│   ├── 02-create-dev-vnet.ps1  # Create Dev VNet (Section 3a)
│   ├── 03-create-prod-vnet.ps1 # Create Prod VNet (Section 3b)
│   ├── 04-show-utilisation.ps1 # Show pool usage (Section 4)
│   ├── 05-test-overlap.ps1     # Overlap prevention demo (Section 5)
│   └── 99-cleanup.ps1          # Tear down
├── azure.yaml                  # Azure Developer CLI config
├── .gitignore
└── README.md
```
