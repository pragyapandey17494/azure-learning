#!/bin/bash
set -euo pipefail
RG=rg-w2-peering
LOC=centralindia
SIZE=Standard_B2ts_v2

az group create -n $RG -l $LOC -o none
az network vnet create -g $RG -n vnet-a --address-prefixes 10.1.0.0/16 --subnet-name snet-a --subnet-prefixes 10.1.1.0/24 -o none
az network vnet create -g $RG -n vnet-b --address-prefixes 10.2.0.0/16 --subnet-name snet-b --subnet-prefixes 10.2.1.0/24 -o none
az vm create -g $RG -n vm-a --image Ubuntu2204 --size $SIZE --vnet-name vnet-a --subnet snet-a --admin-username azureuser --generate-ssh-keys -o none
az vm create -g $RG -n vm-b --image Ubuntu2204 --size $SIZE --vnet-name vnet-b --subnet snet-b --admin-username azureuser --generate-ssh-keys -o none
az network vnet peering create -g $RG -n a-to-b --vnet-name vnet-a --remote-vnet vnet-b --allow-vnet-access -o none
az network vnet peering create -g $RG -n b-to-a --vnet-name vnet-b --remote-vnet vnet-a --allow-vnet-access -o none
az vm list-ip-addresses -g $RG -o table