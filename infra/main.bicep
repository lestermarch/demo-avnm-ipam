@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('Environment name used for resource naming.')
param environmentName string

@description('Root IPAM pool address prefix (organisation-wide).')
param rootPoolPrefix string = '10.0.0.0/8'

@description('Dev child pool address prefix.')
param devPoolPrefix string = '10.10.0.0/16'

@description('Test child pool address prefix.')
param testPoolPrefix string = '10.20.0.0/16'

@description('Prod child pool address prefix.')
param prodPoolPrefix string = '10.30.0.0/16'

// ── Naming ──────────────────────────────────────────────────────────────────────
var networkManagerName = 'avnm-${environmentName}'
var rootPoolName = 'ipam-root'
var devPoolName = 'ipam-dev'
var testPoolName = 'ipam-test'
var prodPoolName = 'ipam-prod'

// ── Azure Virtual Network Manager ───────────────────────────────────────────────
resource networkManager 'Microsoft.Network/networkManagers@2024-05-01' = {
  name: networkManagerName
  location: location
  properties: {
    networkManagerScopes: {
      managementGroups: []
      subscriptions: [
        subscription().id
      ]
    }
    networkManagerScopeAccesses: [
      'Connectivity'
    ]
  }
}

// ── Root IPAM Pool (10.0.0.0/8) ────────────────────────────────────────────────
resource rootPool 'Microsoft.Network/networkManagers/ipamPools@2024-05-01' = {
  parent: networkManager
  name: rootPoolName
  location: location
  properties: {
    displayName: 'Organisation Root Pool'
    description: 'Top-level address space for the organisation -- covers the entire 10.x.x.x range.'
    addressPrefixes: [
      rootPoolPrefix
    ]
  }
}

// Child pools are chained sequentially to avoid PreconditionFailed errors
// when multiple pools attempt to register against the same parent concurrently.

// ── Dev Child Pool (10.10.0.0/16) ──────────────────────────────────────────────
resource devPool 'Microsoft.Network/networkManagers/ipamPools@2024-05-01' = {
  parent: networkManager
  name: devPoolName
  location: location
  properties: {
    displayName: 'Dev Pool'
    description: 'Address space delegated to the Dev environment.'
    parentPoolName: rootPoolName
    addressPrefixes: [
      devPoolPrefix
    ]
  }
  dependsOn: [rootPool]
}

// ── Test Child Pool (10.20.0.0/16) ─────────────────────────────────────────────
resource testPool 'Microsoft.Network/networkManagers/ipamPools@2024-05-01' = {
  parent: networkManager
  name: testPoolName
  location: location
  properties: {
    displayName: 'Test Pool'
    description: 'Address space delegated to the Test environment.'
    parentPoolName: rootPoolName
    addressPrefixes: [
      testPoolPrefix
    ]
  }
  dependsOn: [devPool]
}

// ── Prod Child Pool (10.30.0.0/16) ─────────────────────────────────────────────
resource prodPool 'Microsoft.Network/networkManagers/ipamPools@2024-05-01' = {
  parent: networkManager
  name: prodPoolName
  location: location
  properties: {
    displayName: 'Prod Pool'
    description: 'Address space delegated to the Prod environment.'
    parentPoolName: rootPoolName
    addressPrefixes: [
      prodPoolPrefix
    ]
  }
  dependsOn: [testPool]
}

// ── Outputs ─────────────────────────────────────────────────────────────────────
output NETWORK_MANAGER_NAME string = networkManager.name
output NETWORK_MANAGER_ID string = networkManager.id
output ROOT_POOL_ID string = rootPool.id
output DEV_POOL_ID string = devPool.id
output TEST_POOL_ID string = testPool.id
output PROD_POOL_ID string = prodPool.id
