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






Create VM 
az vm list-skus --location centralindia --size Standard_B --all --output table 
az vm create -g rg-learn-net -n vm-learn --image Ubuntu2204 --size Standard_B2ats_v2 --location centralindia --vnet-name vnet-learning --subnet snet-web --nsg nsg-learn --admin-username azureuser --generate-ssh-keys
cd C:\Users\flltd\.ssh   
ssh  azureuser@20.219.18.140  

Inside VM install Jenkins

    2  sudo apt install openjdk-17-jre
    3  java --version
    4  curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2023.key | sudo tee   /usr/share/keyrings/jenkins-keyring.asc > /dev/null
    5  echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc]   https://pkg.jenkins.io/debian binary/ | sudo tee   /etc/apt/sources.list.d/jenkins.list > /dev/null
    6  sudo apt-get update
    7  sudo apt-get install jenkins
    8  sudo apt update
    9  sudo apt install -y fontconfig openjdk-21-jre
   10  java -version
   11  sudo mkdir -p /etc/apt/keyrings
   12  sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc   https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
   13  echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee   /etc/apt/sources.list.d/jenkins.list > /dev/null
   14  sudo apt update
   15  sudo apt install -y jenkins
   16  ps -ef
   17  ps -ef | grep jenkins
   18  systemctl jenkins status
   19  sudo systemctl status jenkins 
   20  sudo ss -tlnp | grep 8080
   21  curl -I http://localhost:8080
   22  az network nsg rule list -g rg-learn-net --nsg-name nsg-learn -o table
   23  history



   Break it on purpose -

   Networking / NSG

Deny beats allow by priority. Add a Deny rule for 8080 at priority 100, above your allow rule at 1010. Jenkins stops loading. Then move the deny to priority 2000 and it works again. Lesson: the lowest priority number wins, and evaluation stops at the first match.

az network nsg rule create -g rg-learn-net --nsg-name nsg-learn -n deny-8080 --priority 100 --access Deny --protocol Tcp --destination-port-ranges 8080 --direction Inbound

OS firewall on top of the NSG. Run sudo ufw enable (allow 22 first: sudo ufw allow 22). Jenkins breaks even though the NSG allows it. Lesson: there are two independent firewalls, Azure's and the VM's own.

   29  sudo ufw enable
   Command may disrupt existing ssh connections. Proceed with operation (y|n)? yes
Firewall is active and enabled on system startup
   30  exit
ssh  azureuser@20.219.18.140
ssh: connect to host 20.219.18.140 port 22: Connection timed out
PS C:\Users\flltd\.ssh> az vm run-command invoke -g rg-learn-net -n vm-learn --command-id RunShellScript --scripts "ufw allow 22/tcp; ufw allow 8080/tcp; ufw status verbose"
{
  "value": [
    {
      "code": "ProvisioningState/succeeded",
      "displayStatus": "Provisioning succeeded",
      "level": "Info",
      "message": "Enable succeeded: \n[stdout]\nRule added\nRule added (v6)\nRule added\nRule added (v6)\nStatus: active\nLogging: on (low)\nDefault: deny (incoming), allow (outgoing), disabled (routed)\nNew profiles: skip\n\nTo                         Action      From\n--                         ------      ----\n22/tcp                     ALLOW IN    Anywhere                  \n8080/tcp                   ALLOW IN    Anywhere                  \n22/tcp (v6)                ALLOW IN    Anywhere (v6)             \n8080/tcp (v6)              ALLOW IN    Anywhere (v6)             \n\n\n[stderr]\n"
    }
  ]
}

   31  sudo ufw disable





   1. Start the base build (5 min), then read while it runs
cd /mnt/c/Users/flltd/pragya/azure-learning/Week2
bash peering-base.sh

It takes about 5 minutes and prints a table of IPs at the end. Note the private IPs of vm-a and vm-b (probably 10.1.1.4 and 10.2.1.4) and vm-a's public IP.

2. Concepts (35 min)
System routes: Azure gives every subnet default routes automatically: to its own VNet, to peered VNets (once peering is connected), and to the internet.
UDR (user-defined route): a route table you attach to a subnet. If its address prefix is more specific than or equal to a system route, it overrides it. The next hop can be a VM or firewall (VirtualAppliance), a gateway, or None (drops the traffic).
Why companies use UDRs: to force traffic through a firewall in the hub, which you'll see in Friday's hub-and-spoke lab.
Private DNS zone: gives VMs names like vmb.learn.internal inside your VNets. A zone does nothing until you link a VNet to it. Only linked VNets can resolve its names.
Goal: explain in 2 minutes how a UDR overrides a system route, and why a private DNS zone needs a VNet link.
3. Lab part 1: read the effective routes (25 min)
az network nic show-effective-route-table -g rg-w2-peering -n vm-aVMNic -o table

Find these rows and note the Source and Next Hop Type column for each:

10.1.0.0/16 → VnetLocal (its own VNet)
10.2.0.0/16 → VNetPeering (the peered VNet)
0.0.0.0/0 → Internet

Also open the same view in the portal: VM → Networking → network interface → Effective routes. Take a screenshot for your README.

Confirm the baseline works before breaking anything. SSH into vm-a and run:

ping -c 3 10.2.1.4

(Use vm-b's real private IP.)

4. Lab part 2: private DNS (45 min)
RG=rg-w2-peering
VMB_IP=10.2.1.4   # replace with vm-b's actual private IP

az network private-dns zone create -g $RG -n learn.internal
az network private-dns link vnet create -g $RG -z learn.internal -n link-a -v vnet-a -e false
az network private-dns record-set a add-record -g $RG -z learn.internal -n vmb -a $VMB_IP
az network private-dns record-set a list -g $RG -z learn.internal -o table

Test from vm-a (SSH in with its public IP):

getent hosts vmb.learn.internal
ping -c 3 vmb.learn.internal

Both should work. getent avoids having to install nslookup. Allow up to a minute after creating the link before the name resolves.

Then test from vm-b. The same command fails, because vnet-b isn't linked:

getent hosts vmb.learn.internal

Back in your terminal, add the link and retry from vm-b:

az network private-dns link vnet create -g $RG -z learn.internal -n link-b -v vnet-b -e false

Wait a minute, then rerun getent hosts vmb.learn.internal on vm-b. It now resolves.

5. Break it on purpose: a bad UDR (20 min)
az network route-table create -g $RG -n rt-a
az network route-table route create -g $RG --route-table-name rt-a -n to-b --address-prefix 10.2.0.0/16 --next-hop-type VirtualAppliance --next-hop-ip-address 10.1.1.100
az network vnet subnet update -g $RG --vnet-name vnet-a -n snet-a --route-table rt-a

There is no device at 10.1.1.100, so traffic to the peered VNet now goes into a black hole.

SSH into vm-a (it still works, because SSH comes in over the internet and your route only covers 10.2.0.0/16).
Run ping -c 3 10.2.1.4. It now fails.
Look at the effective routes again. Your to-b route has overridden the peering route, which now shows as Invalid.
az network nic show-effective-route-table -g $RG -n vm-aVMNic -o table
Undo it, and ping again to confirm it works:
az network vnet subnet update -g $RG --vnet-name vnet-a -n snet-a --remove routeTable

Write one line in your notes on why the UDR won. (It's more specific than the default route for the same prefix, so Azure prefers it. In practice, the longest prefix match wins, and a user route wins a tie.)