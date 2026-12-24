# Certificate rotation

TFE reads its certificate from the Secrets Manager secret in `sm_tfe_tls_crn`. The node checks for a renewed certificate daily, verifies that its public key matches the private key, installs the certificate and restarts its local `tfe.service` when it changes. Each node staggers the check by up to 45 minutes.

TFE reads its certificate when it starts, so the instance's TFE is unavailable while it restarts; with more than one instance the load balancer uses the others. To apply a certificate immediately, update the secret and run `sudo systemctl start tfe-tls-refresh.service` on each node.
