# Terraform Assignment

This project uses Terraform to deploy AWS infrastructure in `us-east-1`, including a VPC with two public and two private subnets across two availability zones, two EC2 web servers, an Application Load Balancer, and a private RDS MySQL database.

## Deployment

I ran the following commands from Git Bash to initialize, validate, plan, and deploy the infrastructure:

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

Deployment output:

```text
Apply complete! Resources: 24 added, 0 changed, 0 destroyed.

Outputs:
instance1_public_ip = "18.213.218.63"
instance2_public_ip = "44.202.11.193"
load_balancer_endpoint = "terraform-assignment-alb-75372455.us-east-1.elb.amazonaws.com"
rds_endpoint = "terraform-assignment-db.cwtosi2iwjby.us-east-1.rds.amazonaws.com:3306"
```

## Verification

The following tests were performed using HTTP requests and the AWS CLI. CLI results are condensed to show the relevant fields.

### VPC, subnets, and routing

```bash
VPC_ID=$(aws ec2 describe-vpcs --region us-east-1 \
  --filters "Name=tag:Name,Values=TerraformAssignment-VPC" \
  --query "Vpcs[0].VpcId" --output text)

aws ec2 describe-vpcs --region us-east-1 --vpc-ids "$VPC_ID"
aws ec2 describe-subnets --region us-east-1 --filters "Name=vpc-id,Values=$VPC_ID"
aws ec2 describe-route-tables --region us-east-1 --filters "Name=vpc-id,Values=$VPC_ID"
```

The VPC `vpc-0f45bdaaa11357124` was available with CIDR `10.0.0.0/16`.

| Subnet (Name tag suffix) | CIDR | Availability zone | MapPublicIpOnLaunch |
|---|---|---|---|
| PublicSubnet1 | 10.0.1.0/24 | us-east-1a | True |
| PublicSubnet2 | 10.0.2.0/24 | us-east-1b | True |
| PrivateSubnet1 | 10.0.3.0/24 | us-east-1a | False |
| PrivateSubnet2 | 10.0.4.0/24 | us-east-1b | False |

The route table output confirmed the following associations and routes:

| Route table | Associated subnets | Destination | Gateway |
|---|---|---|---|
| Public | PublicSubnet1, PublicSubnet2 | 10.0.0.0/16 | local |
| Public | PublicSubnet1, PublicSubnet2 | 0.0.0.0/0 | igw-08cba48f87b33c674 |
| Private | PrivateSubnet1, PrivateSubnet2 | 10.0.0.0/16 | local |

### EC2 web servers

```bash
aws ec2 describe-instances --region us-east-1 --filters "Name=vpc-id,Values=$VPC_ID"
curl http://18.213.218.63
curl http://44.202.11.193
```

| Instance name | Availability zone | Public IP | Private IP | State |
|---|---|---|---|---|
| TerraformAssignment-WebServer1 | us-east-1a | 18.213.218.63 | 10.0.1.200 | running |
| TerraformAssignment-WebServer2 | us-east-1b | 44.202.11.193 | 10.0.2.41 | running |

Both instances were located in their respective public subnets. Their names matched the default values of the `instance1_name` and `instance2_name` input variables.

Both HTTP requests returned the expected HTML page. Relevant output from each server:

```html
<h2>Hello from ip-10-0-1-200.ec2.internal</h2>
<h2>Hello from ip-10-0-2-41.ec2.internal</h2>
```

### Application Load Balancer

I sent a request to the load balancer endpoint and received the expected web page. I then sent ten requests to confirm that traffic reached both servers.

```bash
for i in {1..10}; do
  curl -s http://terraform-assignment-alb-75372455.us-east-1.elb.amazonaws.com | grep "Hello from"
done
```

Results:

| Web server hostname | Responses |
|---|---:|
| ip-10-0-1-200.ec2.internal | 4 |
| ip-10-0-2-41.ec2.internal | 6 |

I also verified the target group health:

```bash
TG_ARN=$(aws elbv2 describe-target-groups --region us-east-1 \
  --names terraform-assignment-tg --query "TargetGroups[0].TargetGroupArn" --output text)

aws elbv2 describe-target-health --region us-east-1 --target-group-arn "$TG_ARN"
```

| Instance ID | Port | Health |
|---|---:|---|
| i-0e20205dc00af6825 | 80 | healthy |
| i-0e8192fb5d1fe6bf5 | 80 | healthy |

Both servers were healthy and received requests through the load balancer.

### Security groups

```bash
aws ec2 describe-security-groups --region us-east-1 --filters "Name=vpc-id,Values=$VPC_ID"
```

The inbound rules returned by the CLI were:

| Security group (Name suffix) | Port | Protocol | Source |
|---|---:|---|---|
| WebSG | 80 | TCP | 0.0.0.0/0 |
| DatabaseSG | 3306 | TCP | sg-08ee1c1790db19f14 (WebSG) |
| ALBSG | 80 | TCP | 0.0.0.0/0 |

The database security group allowed MySQL traffic only from the web server security group, not from any public IP range.

### RDS database

```bash
aws rds describe-db-instances --region us-east-1 --db-instance-identifier terraform-assignment-db
```

| Property | CLI result |
|---|---|
| Engine | mysql |
| Engine version | 8.4.11 |
| Instance class | db.t3.micro |
| Status | available |
| Publicly accessible | false |
| Port | 3306 |
| Subnet group | terraform-assignment-db-subnet-group |
| Subnets | subnet-003204537e7043b74 (PrivateSubnet1), subnet-05fec5e3bd64a63c9 (PrivateSubnet2) |
| Security group | sg-02d31c6dd50f9d4fa (DatabaseSG) |

The CLI output confirmed that the MySQL instance was available and configured with both private subnets and the intended security group. No SQL query was performed.

## Resource cleanup

After verification, I destroyed the infrastructure:

```bash
terraform destroy
terraform state list
```

```text
Destroy complete! Resources: 24 destroyed.
```

`terraform state list` returned no output. I also repeated AWS CLI checks for the EC2 instances, RDS database, load balancer, and VPC.

| Cleanup check | Result |
|---|---|
| EC2 instances in assignment VPC | No results |
| RDS database | DBInstanceNotFound |
| Application Load Balancer | LoadBalancerNotFound |
| VPC | `{"Vpcs": []}` |

All 24 Terraform-managed resources were destroyed, and the major infrastructure components were confirmed deleted.
