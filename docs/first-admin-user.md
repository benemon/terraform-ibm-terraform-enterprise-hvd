# First admin user

A new TFE has no users. TFE issues an initial admin creation token to anyone who can run a command on an instance. Set `tfe_iact_subnets` to let clients in those ranges retrieve it from the API instead, for `tfe_iact_time_limit` minutes after TFE starts.

1. On any instance, read the token.

   ```shell
   sudo podman exec tfe-terraform-enterprise tfectl admin token
   ```

   On Ubuntu, with Docker, the container is `tfe-tfe-1` and the command is `docker`.

1. Open the `tfe_create_initial_admin_user_url` output in a browser, with the token in place of `<IACT_TOKEN>`, and create the user.

The token stops working once the first user exists.
