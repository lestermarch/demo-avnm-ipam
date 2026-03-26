@description('Resource ID of the Dev IPAM pool.')
param ipamPoolId string

@description('Azure region.')
param location string = resourceGroup().location

// This VNet intentionally specifies BOTH a manual address prefix AND an IPAM
// pool allocation.  The manual prefix (10.10.0.0/24) falls inside the Dev
// pool range, which should trigger a conflict error from AVNM.
resource overlappingVnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-overlap-test'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.10.0.0/24'
      ]
      ipamPoolPrefixAllocations: [
        {
          numberOfIpAddresses: '256'
          pool: {
            id: ipamPoolId
          }
        }
      ]
    }
  }
}
