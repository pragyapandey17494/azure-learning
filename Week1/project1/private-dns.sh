RG=rg-w2-peering
VMB_IP=10.2.1.4   # replace with vm-b's actual private IP

# az network private-dns zone create -g $RG -n learn.internal
# az network private-dns link vnet create -g $RG -z learn.internal -n link-a -v vnet-a -e false
# az network private-dns record-set a add-record -g $RG -z learn.internal -n vmb -a $VMB_IP
# az network private-dns record-set a list -g $RG -z learn.internal -o table
az network private-dns link vnet create -g $RG -z learn.internal -n link-b -v vnet-b -e false