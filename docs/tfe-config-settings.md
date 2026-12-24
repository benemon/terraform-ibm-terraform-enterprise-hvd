# TFE configuration settings

The startup script, [tfe_custom_data.sh.tpl](../templates/tfe_custom_data.sh.tpl), writes TFE's settings when an instance first boots: `/etc/tfe/tfe.env`, and from it a Docker Compose file or a Podman pod manifest. Some values come from this module's inputs, some from resources the module creates, and some are read from Secrets Manager on the instance.

TFE's data is in the database and the bucket. Change a setting by changing the input and replacing each instance in turn, not by editing the files on a running instance.

```shell
terraform apply -replace='module.tfe.ibm_is_instance.tfe[0]'
```

## Settings reference

The [TFE configuration reference](https://developer.hashicorp.com/terraform/enterprise/deploy/reference/configuration) lists every setting, its description and its default. To change one, look for an input for it in [variables.tf](../variables.tf).

## Where to look in the code

In [compute.tf](../compute.tf), the `user_data_args` map holds the values passed to the startup script. In the script, the `write_config` function writes the settings and the container definition.
