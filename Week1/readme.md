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




1. Rebuild the base

az group create --name rg-learn-net --location centralindia
az network vnet create --resource-group rg-learn-net --name vnet-learning --address-prefixes 10.0.0.0/16 --subnet-name snet-web --subnet-prefixes 10.0.1.0/24

2. Create the NSG

az network nsg create --resource-group rg-learn-net --name nsg-web

3. Allow SSH from only your IP, and HTTP from anywhere

$myip = (Invoke-RestMethod https://api.ipify.org)
az network nsg rule create --resource-group rg-learn-net --nsg-name nsg-web --name allow-ssh --priority 100 --direction Inbound --access Allow --protocol Tcp --destination-port-ranges 22 --source-address-prefixes $myip
az network nsg rule create --resource-group rg-learn-net --nsg-name nsg-web --name allow-http --priority 110 --direction Inbound --access Allow --protocol Tcp --destination-port-ranges 80 --source-address-prefixes "*"

4. View all rules, including the defaults

az network nsg rule list --resource-group rg-learn-net --nsg-name nsg-web --include-default -o table

5. Attach the NSG to the subnet

az network vnet subnet update --resource-group rg-learn-net --vnet-name vnet-learning --name snet-web --network-security-group nsg-web

6. Create a public IP

az network public-ip create --resource-group rg-learn-net --name pip-learn --sku Standard --allocation-method Static
az network public-ip show --resource-group rg-learn-net --name pip-learn --query ipAddress -o tsv

7. Break it on purpose: create a rule with the same priority as an existing one. It should fail. Write one line on why.

az network nsg rule create --resource-group rg-learn-net --nsg-name nsg-web --name deny-test --priority 100 --direction Inbound --access Deny --protocol Tcp --destination-port-ranges 443 --source-address-prefixes "*"

8. Look in the portal: open nsg-web, check the inbound rules, and find the subnet it’s attached to.

9. Clean up (don’t skip it)

az group delete --name rg-learn-net --yes

A Standard public IP is billed by the hour, so deleting it matters more than usual.

10. Notes and commit: add the commands and your error explanation to Week1/readme.md, then:

git add -A
git commit -m "Wednesday: NSG and public IP"
git push