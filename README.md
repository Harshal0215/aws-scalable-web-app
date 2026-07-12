# Scalable Web App on AWS — EC2 Auto Scaling + Application Load Balancer (Terraform)

A minimal, production-pattern reference architecture: an Application Load Balancer
distributes HTTP traffic across an Auto Scaling Group of EC2 instances spread
across two Availability Zones. Fully provisioned with Terraform.

## Architecture

```
                         Internet
                            |
                    [ Application Load
                      Balancer (public) ]
                       /            \
              [Public Subnet AZ-1]  [Public Subnet AZ-2]
                    |                      |
              [EC2 Instance]         [EC2 Instance]
              (Auto Scaling Group, target-tracking on CPU 50%)
```

- **VPC** with 2 public subnets across 2 AZs 
- **ALB** in both public subnets, only resource exposed to the internet.
- **Auto Scaling Group** launches EC2 instances from a Launch Template,
  registers them with the ALB target group automatically.
- **Security Groups**: ALB SG allows inbound 80 from anywhere; EC2 SG allows
  inbound 80 *only from the ALB's security group* — instances are never
  directly reachable from the internet except optionally over SSH from your IP.
- **Target tracking scaling policy**: keeps average CPU around 50% by adding/
  removing instances automatically — no manual CloudWatch alarms needed.

## Why this is a good resume project

It demonstrates: VPC networking, security group layering (defense in depth),
load balancing, health checks, auto scaling, and infrastructure-as-code — all
in ~250 lines of readable Terraform. Talk through the ALB→ASG→EC2 request path
and the security group design in an interview; that's the part that shows
real understanding, not just "I ran terraform apply."

## Before you start: free-tier cost reality check

- **EC2**: 750 free hours/month of t2.micro/t3.micro, for 12 months on a *new*
  AWS account. That's shared across ALL running instances — 2 instances running
  24/7 for a month is 1,440 hours, which exceeds the cap.
- **ALB**: 750 free hours/month + 15 LCUs, also only for new accounts within
  12 months of sign-up. On an older account, an ALB costs roughly $16-20/month
  just for existing, running or not.
- This project defaults to `min=1, max=2, desired=1` specifically to keep your
  instance-hours low. **Don't leave this running for weeks** — deploy it,
  take your screenshots/demo video, then `terraform destroy` (steps below).
- Set up an AWS Budget alert ($1 threshold) before you start, just in case.

## Prerequisites

1. An AWS account with an IAM user that has programmatic access (access key +
   secret key) and reasonable permissions (EC2, VPC, ELB — or just use
   `AdministratorAccess` for a learning account).
2. AWS CLI installed and configured: `aws configure`
3. Terraform installed (>= 1.6): https://developer.hashicorp.com/terraform/install
4. (Optional) An EC2 key pair created in your target region, if you want SSH access.

## Step-by-step

### 1. Enter the project folder
```bash
cd aws-scalable-webapp
```

### 2. Set your variables
```bash
cp terraform.tfvars.example terraform.tfvars
```
Edit `terraform.tfvars`:
- Set `allowed_ssh_cidr` to your actual IP (`curl https://checkip.amazonaws.com`) + `/32`.
  Never leave this as `0.0.0.0/0` — that's an open SSH port to the entire internet.
- Set `key_name` if you want SSH access, or leave blank to skip SSH entirely.

### 3. Initialize Terraform
```bash
terraform init
```
This downloads the AWS provider plugin.

### 4. Review the plan
```bash
terraform plan
```
Read through what it intends to create — VPC, subnets, IGW, route table,
2 security groups, ALB, target group, listener, launch template, ASG, scaling
policy. Understanding this output is exactly what an interviewer will probe on.

### 5. Apply
```bash
terraform apply
```
Type `yes` when prompted. Takes about 2-3 minutes — EC2 instances need time to
boot and pass ALB health checks.

### 6. Test it
```bash
terraform output alb_dns_name
```
Paste that DNS name into your browser. Refresh a few times — since there's
only 1 instance by default (`desired_capacity=1`), you'll see the same
instance ID every time. Bump `asg_desired_capacity` to 2 in `terraform.tfvars`
and run `terraform apply` again, then refresh repeatedly — now you should see
the instance ID / AZ alternate, proving the load balancer is actually
distributing traffic. This is the moment to screen-record for your portfolio.

### 7. (Optional) Trigger auto scaling for a demo
SSH into an instance and stress the CPU to watch the ASG scale out:
```bash
ssh -i your-key.pem ec2-user@<instance-public-ip>
sudo dnf install -y stress
stress --cpu 2 --timeout 300
```
Watch the ASG in the EC2 console — it should launch a second instance once
average CPU crosses 50% for a few minutes (target tracking isn't instant).

### 8. Tear it down — do this as soon as you're done
```bash
terraform destroy
```
Type `yes`. Confirm in the AWS console that the ALB, ASG, and EC2 instances
are gone. This is the single most important step for staying inside free tier.

## Project structure
```
.
├── providers.tf          # Terraform + AWS provider config
├── variables.tf          # All configurable inputs
├── vpc.tf                # VPC, subnets, IGW, routing
├── security_groups.tf    # ALB and EC2 security groups
├── alb.tf                # Load balancer, target group, listener
├── asg.tf                # Launch template, ASG, scaling policy
├── user_data.sh          # Boot script — installs nginx, shows instance ID
├── outputs.tf             # ALB DNS name, ASG name, VPC ID
├── terraform.tfvars.example
└── README.md
```

## Possible extensions (mention these in interviews even if you don't build them)
- Move instances to **private subnets** + add a NAT Gateway for a more
  production-realistic setup (costs money, so optional for a free-tier demo).
- Add **HTTPS** via ACM certificate + Route 53 domain.
- Swap the static nginx page for a real app in a **Docker container** (you
  already know Docker) — build an AMI with Packer or use user-data to pull
  and run a container on boot.
- Wire this into a **GitHub Actions** pipeline with OIDC (the same pattern
  from your existing Terraform CI/CD setup) so `terraform apply` runs on
  merge to main.
- Add **CloudWatch dashboards/alarms** for a monitoring story (ties into
  Prometheus/Grafana — you could mention how you'd approach it differently
  with CloudWatch vs. self-hosted Prometheus).
