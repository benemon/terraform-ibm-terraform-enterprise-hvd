# Certificate rotation

TFE reads its certificate from the Secrets Manager secret in `sm_tfe_tls_crn`. The node checks for a renewed certificate daily, verifies that its public key matches the private key, installs the certificate and restarts its local `tfe.service` when it changes. Each node staggers the check by up to 45 minutes.

The service restart is an implementation choice pending confirmation on a live node. To apply a certificate immediately, update the secret and run `sudo systemctl start tfe-tls-refresh.service` on each node.
