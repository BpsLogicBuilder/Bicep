param location string = resourceGroup().location
param sqlServerName string = 'sqlserver-${uniqueString(resourceGroup().id)}'
param databaseName string = 'sqldb-${uniqueString(resourceGroup().id)}'
param administratorLogin string = 'sqladmin'
@secure()
param administratorLoginPassword string
param entraAdminLoginName string // Display name of the GitHub Actions Managed Identity
param entraAdminObjectId string  // Object ID (Principal ID) of the GitHub Actions Managed Identity

resource sqlServer 'Microsoft.Sql/servers@2023-08-01-preview' = {
  name: sqlServerName
  location: location
  properties: {
    administratorLogin: administratorLogin
    administratorLoginPassword: administratorLoginPassword
    version: '12.0'
    publicNetworkAccess: 'Enabled'
    administrators: {
      administratorType: 'ActiveDirectory'
      principalType: 'Application' // Use 'Application' for Managed Identities & Service Principals
      login: entraAdminLoginName
      sid: entraAdminObjectId
      tenantId: subscription().tenantId
      azureADOnlyAuthentication: false // Set to true if you want to disable SQL password auth completely
    }
  }
}

resource sqlDatabase 'Microsoft.Sql/servers/databases@2023-08-01-preview' = {
  parent: sqlServer
  name: databaseName
  location: location
  sku: {
    name: 'GP_S_Gen5_1'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 1
  }
}

resource allowAllAzureIPs 'Microsoft.Sql/servers/firewallRules@2023-08-01-preview' = {
  parent: sqlServer
  name: 'AllowAllWindowsAzureIps'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

output sqlServerName string = sqlServer.name
output sqlDatabaseName string = sqlDatabase.name