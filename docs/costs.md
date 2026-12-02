# Costs

Approximate **us-east-1 on-demand** prices. Check the
[EC2](https://aws.amazon.com/ec2/pricing/on-demand/) and
[EBS](https://aws.amazon.com/ebs/pricing/) pricing pages; other regions differ.

| Item | Rate | Notes |
|---|---|---|
| t3.medium compute | ~$0.0416/hr | Only while running |
| Public IPv4 address | ~$0.005/hr | Only while running (auto-assigned IPs are released on stop) |
| 30 GB gp3 volume | ~$0.08/GB-month = **~$2.40/month** | **Charged 24/7, including while the instance is stopped** |
| S3 state bucket | cents | A few KB of state + versions |
| SSM Parameter (standard), SSM Session Manager, Budgets (first 2) | free | |
| NAT gateway / VPC endpoints | not used | Would be ~$32+/month each, which is why they're avoided |

## Scenarios

| Usage | Compute + IP | Disk | Total / month |
|---|---|---|---|
| 8 h/week (~35 h) | ~$1.60 | $2.40 | **~$4** |
| 20 h/week (~87 h) | ~$4.00 | $2.40 | **~$6.50** |
| ~150 h/month | ~$7.00 | $2.40 | ~$9.40 (the ceiling for this budget) |
| 24/7 (730 h) | ~$34 | $2.40 | **~$36: don't** |

## Stopped-instance disk charge

`make stop` ends compute and public-IP charges but the encrypted EBS volume
keeps billing (~$2.40/month for 30 GB). To pay nothing, `make down`,
which destroys the data.

## Budget alerts

`aws_budgets_budget` is set to `budget_limit_usd` (default $8) with emails to
`budget_email` at 50% and 80% actual, and 100% forecast. Budgets **alert**; they
don't stop anything. AWS billing data lags by hours, so an instance left running
can overshoot before you're notified. Run `make status` before you close the laptop.
