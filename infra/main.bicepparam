using './main.bicep'

param environmentName = readEnvironmentVariable('AZURE_ENV_NAME', 'ipam-demo')
param location = readEnvironmentVariable('AZURE_LOCATION', 'uksouth')
