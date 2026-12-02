# Setup

## Prerequisites

- Terraform >= 1.10
- AWS CLI v2 and a working profile (`aws sts get-caller-identity --profile <name>`)
- [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) (`session-manager-plugin --version`)
- A SQL client: SQLcl, SQL Developer, or DBeaver
- Optional: `pre-commit`, `tflint`, `gitleaks` for contributing

## 1. Bootstrap the state bucket

```bash
cp bootstrap/terraform.tfvars.example bootstrap/terraform.tfvars
$EDITOR bootstrap/terraform.tfvars        # aws_profile, aws_region
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
terraform -chdir=bootstrap output -raw bucket
```

The bucket is versioned, encrypted (SSE-S3), blocks public access and denies
non-TLS requests. The bootstrap config uses **local** state (gitignored); it
contains no secrets, but keep the file if you want to manage the bucket later.

## 2. Configure the main stack

```bash
cp terraform/backend.hcl.example terraform/backend.hcl          # bucket from step 1
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Set `budget_email` to receive alerts. Use the same region as the bucket.

## 3. Deploy

```bash
make up         # terraform init -backend-config=backend.hcl && terraform apply
```

Review the plan before typing `yes`. Optional variables: `create_vpc`
(minimal new VPC instead of the default VPC), `oracle_image` (pin a tag),
`instance_type`, `root_volume_size_gb`.

## 4. Wait for the database

First boot installs Docker, pulls the image, and creates the DB (~5-10 min).
Watch progress:

```bash
aws ssm start-session --target "$(terraform -chdir=terraform output -raw instance_id)" \
  --profile <profile> --region <region>
sudo docker logs -f oracle-free      # wait for "DATABASE IS READY TO USE!"
```

## 5. Connect

```bash
make connect                          # terminal 1: port-forward, leave open
make password                         # prints the password
sql system@localhost:1521/FREEPDB1    # terminal 2
```

Then run the labs in `sql/` in order. Create a non-SYSTEM user first
(commented block at the end of `01_connect_check.sql`).

If port 1521 is taken locally: `make connect LOCAL_PORT=15210`.

## 6. Stop / start / destroy

```bash
make stop      # compute billing stops; data persists on the EBS volume
make start     # container restarts automatically; wait ~1-2 min
make down      # destroys everything, including database data
```

The instance gets a new public IP on each start; this doesn't matter since
you connect via SSM.

## Backups

Data lives on the root EBS volume. `make down` deletes it. To keep data,
export with Data Pump or take an EBS snapshot first (snapshots cost ~$0.05/GB-month).
