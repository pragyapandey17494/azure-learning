1. Sign in from the terminal

az login
az account show -o table
Confirm it shows your subscription.

2. Portal tour (15 min): at portal.azure.com, find these four places and just look around: Subscriptions, Resource groups, Cost Management (check your remaining credit and that your $10 budget exists), and the search bar at the top.

3. Create a resource group in the portal: name it rg-learn-portal, region Central India.

4. Create one with the CLI

az group create --name rg-learn-cli --location centralindia
az group list -o table
az group show --name rg-learn-cli

5. Add tags

az group update --name rg-learn-cli --tags env=learning owner=yourname

Then find the tags in the portal and see how they appear there.

6. Clean up (always the last step)

az group delete --name rg-learn-cli --yes
az group delete --name rg-learn-portal --yes
az group list -o table

The list should come back empty.


1. Create a resource group and a VNet with one subnet

az group create --name rg-learn-net --location centralindia
az network vnet create --resource-group rg-learn-net --name vnet-learn --address-prefixes 10.0.0.0/16 --subnet-name snet-web --subnet-prefixes 10.0.1.0/24

2. Add a second subnet and list them

az network vnet subnet create --resource-group rg-learn-net --vnet-name vnet-learn --name snet-app --address-prefixes 10.0.2.0/24
az network vnet subnet list --resource-group rg-learn-net --vnet-name vnet-learn -o table

3. Look at it in the portal: open vnet-learn and find the address space and both subnets.

4. Break it on purpose (these should fail, and the errors are the learning):

az network vnet subnet create --resource-group rg-learn-net --vnet-name vnet-learn --name snet-bad --address-prefixes 10.0.1.128/25
az network vnet subnet create --resource-group rg-learn-net --vnet-name vnet-learn --name snet-bad2 --address-prefixes 10.1.0.0/24

The first overlaps snet-web, and the second sits outside the VNet’s range. Read each error and write down in one line why it failed.

5. Clean up

az group delete --name rg-learn-net --yes --no-wait