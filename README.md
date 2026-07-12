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
