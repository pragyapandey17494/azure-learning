#!/bin/bash
RG_name="rg-project1"
location="centralindia"
vm_name="vm-project1"
vnet_name="vnet-project1"
myip=$(curl -s https://api.ipify.org)

az group create --resource-group $RG_name --location $location
az network vnet create --resource-group $RG_name --name $vnet_name --address-prefix 10.0.0.0/16 --subnet-name snet-web --subnet-prefix 10.0.1.0/24
az network nsg create -g $RG_name --name nsg-project1 --location $location
az network nsg rule create --resource-group $RG_name --nsg-name nsg-project1 --name allow-ssh --access allow --protocol tcp --destination-port-ranges 22 --priority 100 --source-address-prefixes $myip --direction inbound
az network nsg rule create -g $RG_name --name allow-http --nsg-name nsg-project1  --access allow --protocol tcp --priority 110 --destination-port-ranges 80 --source-address-prefixes '*' --direction inbound 
az network vnet subnet update -g $RG_name --name snet-web --vnet-name $vnet_name --network-security-group nsg-project1
az vm create -g rg-project1 -n vm-web --image Ubuntu2204 --size Standard_B2ts_v2 --admin-username azureuser --generate-ssh-keys --vnet-name vnet-project1 --subnet snet-web --nsg "" --public-ip-sku Standard
IP=$(az vm show -d -g $RG_name --name vm-web --query publicIps -o tsv)
printf "[web]\n%s ansible_user=pragya\n" "$IP" > inventory.ini
echo "VM IP: $IP"