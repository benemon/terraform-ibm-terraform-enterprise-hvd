# Default example

Run the prerequisites module first and use the generated `tfe.auto.tfvars` in this directory. The file carries the shared service IDs, TFE security group IDs, secret CRNs and secret group ID. Add `region` and the public or private DNS options if those were not included by your prerequisites configuration.

```shell
terraform init
terraform apply
```
