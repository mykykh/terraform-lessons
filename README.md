# Terraform lessons
## How to run
1. Create bucket in s3 for terraform backend
2. Add ssh key to aws
3. Add all the information into terraform.tfvars and backend.conf
4. Init terraform:
```sh
terraform init --backend-conf=backend.conf
```

5. Import domain from cloudflare:
```sh
terraform import cloudflare_zone.domain <ZONE_ID>
```

6. Run command:
```sh
terraform apply
```
