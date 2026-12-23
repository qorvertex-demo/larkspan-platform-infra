> **Part of the [QorVertex live demo](https://qorvertex.com).** A small sample application that shows one part of Larkspan Outfitters, a fictional retailer whose repositories span two generations of technology, coupled through shared databases, message queues and API contracts. It is intentionally minimal and not production code.

# platform-infra

> **Larkspan Outfitters is a fictional company.** This repository is sample code
> written for the QorVertex demo; the business, its people and its data are invented.

The AWS infrastructure the 2023 platform's services use, in Terraform. Owned by the
platform team; no service repository holds infrastructure. It is the top layer:
the VPC, subnets and security groups come from `network`, the EKS cluster from
`platform` (both read through `terraform_remote_state`, `layers.tf`), and the
accounts from `landing-zone`.

| directory | what | applied by |
|---|---|---|
| `bootstrap/` | the state bucket, GitHub's OIDC provider, and the role this repository's pipeline assumes | once, by hand |
| `envs/production/` | the commerce database (RDS PostgreSQL), the catalog cache (ElastiCache Redis), the reviews cluster (MongoDB Atlas), one ECR repository per service image, each service's Secrets Manager secret and its IAM role (assumed through its Kubernetes ServiceAccount) | the `terraform` workflow: plan on a pull request, apply on main |
| `modules/postgres/` | the RDS PostgreSQL instance the commerce database runs on | used by `envs/production` |

How services reach these: `platform-deploy` points the in-cluster names at them
(`commerce-db` and `redis` are ExternalName Services for the RDS and ElastiCache
endpoints), review-service is given the Atlas cluster's address, and every
service image is pushed by its pipeline to the ECR repository named after it.

## Not applied

`terraform validate` passes in each directory (`scripts/validate.sh`); nothing
has ever been applied. The account id 111111111111 is a placeholder.

## License

MIT
