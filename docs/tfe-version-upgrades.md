# Version upgrades

Set `tfe_image_tag` to the desired image tag. The instance lifecycle ignores changes to user data and image ID so a regular apply does not replace nodes. Back up the database and follow the release-specific upgrade instructions, then replace one node at a time with the new setting:

```shell
terraform apply -replace='module.tfe.ibm_is_instance.tfe[0]'
```

Wait for `/api/v1/health/readiness` through the load balancer before replacing the next node. Continue with each remaining index. For an external deployment, replace its single node during a maintenance window.
