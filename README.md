# AWS Cross-Region VPC Peering with Apache Web Servers

A Terraform configuration demonstrating a multi-region, multi-provider network architecture on AWS. This project provisions two completely isolated VPCs in separate regions (us-east-1 and your designated secondary region), establishes a secure cross-region VPC Peering Connection, and deploys an EC2 instance running an automated Apache Web Server in each network.

---

## Architecture Topology

![Infrastructure Architecture Design](./architecture-diagram.svg)

---

## Architecture Overview

* Primary Infrastructure (us-east-1):
    * Custom VPC (10.0.0.0/16) and Primary Public Subnet (10.0.0.0/16)
    * Internet Gateway and Route Tables pointing public traffic to the internet
    * EC2 Instance running Ubuntu with an automated Apache bootstrap script
    * Security Group allowing public HTTP (Port 80) and private cross-region ICMP traffic

* Secondary Infrastructure (Secondary Region):
    * Custom VPC (10.1.0.0/16) and Secondary Public Subnet (10.1.0.0/16)
    * Independent Internet Gateway and Route Tables
    * EC2 Instance running Ubuntu with Apache
    * Security Group mirroring the primary region's rule set

* Cross-Region Connectivity:
    * An explicit VPC Peering Connection Request initiated from the primary region
    * An Accepter Connection explicitly acknowledging the link within the secondary region
    * Bidirectional route entry mapping cross-VPC private IP traffic across the peering link

---

## Repository Structure

* main.tf - Core infrastructure logic (VPCs, Subnets, Peering, SG, EC2)
* provider.tf - Multi-region provider declarations (aws.primary / aws.secondary)
* variable.tf - Input variables for region names and CIDR configuration
* output.tf - Public and Private IP output mappings
* README.md - Project documentation

---

## Prerequisites

Before deploying, ensure you have completed the following steps:

1. Install the Terraform CLI on your local machine.
2. Configure your AWS CLI credentials locally using the aws configure command.
3. Ensure your IAM user has the necessary permissions to create VPCs, EC2 instances, Security Groups, and VPC Peering Connections.

---

## Deployment Steps

Execute the following commands in your terminal to provision the live architecture on AWS:

1. Initialize the backend workspace and download the official AWS provider plugins:
   terraform init

2. Generate and review the execution plan to verify cross-region dependencies and resource counts:
   terraform plan

3. Build the architecture on AWS (type yes when prompted to confirm the execution):
   terraform apply

---

## Verification & Connection Testing

Once the deployment completes successfully, Terraform will output the public and private IP addresses for both EC2 instances. You can test the setup using the following methods:

1. Verify Public Access: Open a web browser and navigate to the Public IP of either instance. You should see the custom Apache landing page indicating that the web server bootstrapped successfully.
2. Verify Cross-Region Peering: Connect to the Primary EC2 instance via SSH and attempt to reach the Secondary EC2 instance over the private network using its private IP address (10.1.0.4). A standard ping or curl request will confirm that the peering connection is actively routing private traffic across regions.

---

## Key Configurations Learned

* peer_region attribute: Standard region values assume single-region scopes. To resolve cross-region dependencies smoothly, the peer_region flag must point to the secondary region variable.
* Resource Isolation: Multi-provider hooks must be explicitly declared on structural edge elements like Internet Gateways, Route Mappings, and Security Groups to avoid NotFound errors during execution.
* Direct ID Referencing: Security groups must be attached to EC2 instances using the vpc_security_group_ids attribute and referenced via the resource ID rather than the resource name to prevent multi-region lookup errors.

Diagram for the project
<img width="1100" height="600" alt="photo_2026-05-30_23-18-56" src="https://github.com/user-attachments/assets/03af7869-eaae-4daa-87d7-ea9f24b0b3e1" />

