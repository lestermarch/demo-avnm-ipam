@description('Name of the virtual network.')
param vnetName string

@description('Azure region for the virtual network.')
param location string = resourceGroup().location

@description('Resource ID of the IPAM pool to allocate from.')
param ipamPoolId string

@description('Number of IP addresses for the VNet address space.')
param vnetAddressCount string = '256'

@description('Name of the default subnet.')
param subnetName string = 'default'

@description('Number of IP addresses for the default subnet.')
param subnetAddressCount string = '128'

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      ipamPoolPrefixAllocations: [
        {
          numberOfIpAddresses: vnetAddressCount
          pool: {
            id: ipamPoolId
          }
        }
      ]
    }
    subnets: [
      {
        name: subnetName
        properties: {
          ipamPoolPrefixAllocations: [
            {
              numberOfIpAddresses: subnetAddressCount
              pool: {
                id: ipamPoolId
              }
            }
          ]
        }
      }
    ]
  }
}

output vnetId string = vnet.id
output vnetName string = vnet.name
