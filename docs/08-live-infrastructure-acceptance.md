# Phase 03 Infrastructure Acceptance

Captured: 2026-12-16 04:58:49 UTC

## AKS status

```
Name                      Power    State      Version    Tier
------------------------  -------  ---------  ---------  ------
aks-roguespyder-platform  Running  Succeeded  1.36.6     Free
```

## Node pool

```
Name    VM                Count    State
------  ----------------  -------  ---------
system  Standard_D4as_v7  1        Succeeded
```

## Kubernetes nodes

```
NAME                             STATUS   ROLES    AGE   VERSION
aks-system-27723168-vmss000000   Ready    <none>   21m   v1.36.6
```

## Namespaces

```
NAME              STATUS   AGE
default           Active   24m
kube-node-lease   Active   24m
kube-public       Active   24m
kube-system       Active   24m
```

## System deployments

```
NAME                                  READY   UP-TO-DATE   AVAILABLE   AGE
azure-wi-webhook-controller-manager   2/2     2            2           23m
coredns                               2/2     2            2           24m
coredns-autoscaler                    1/1     1            1           24m
konnectivity-agent                    2/2     2            2           22m
konnectivity-agent-autoscaler         1/1     1            1           22m
metrics-server                        2/2     2            2           22m
```

## Supporting Azure resources

```
Name                                  Type                                              Location
------------------------------------  ------------------------------------------------  ----------
4548d027-e5a2-4f65-ba5e-d1f907fb5058  Microsoft.Network/publicIPAddresses               centralus
kubernetes                            Microsoft.Network/loadBalancers                   centralus
aks-roguespyder-platform-agentpool    Microsoft.ManagedIdentity/userAssignedIdentities  centralus
aks-agentpool-28040109-nsg            Microsoft.Network/networkSecurityGroups           centralus
aks-vnet-28040109                     Microsoft.Network/virtualNetworks                 centralus
aks-system-27723168-vmss              Microsoft.Compute/virtualMachineScaleSets         centralus
```
