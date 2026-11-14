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