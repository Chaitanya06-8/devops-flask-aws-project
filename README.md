# Dockerized Flask App on AWS EC2 with S3 Backups



A beginner-to-intermediate DevOps project: a containerized Flask app deployed in a

custom AWS VPC, with data backed up to S3 through an IAM instance role (no access keys).


### Architecture

<img width="1890" height="1069" alt="image" src="https://github.com/user-attachments/assets/644fc721-9ef0-495f-b275-295a14cf4b96" />




## Tech stack

AWS (VPC, EC2, IAM, S3) · Ubuntu · Docker · Python/Flask + Gunicorn · Bash · Git



## What it does

\- Flask app with `/`, `/about`, `/health` and `/data` endpoints

\- Runs in Docker as a non-root user, with automatic restart

\- Bash scripts to start, stop, monitor the container and back up data to S3

\- A verification script that confirms each backup exists in S3



## Architecture

\- VPC `10.0.0.0/16` with a public subnet `10.0.1.0/24`

\- Internet Gateway, and a route table with `0.0.0.0/0 -> IGW`

\- Security Group: SSH (22) from my IP only, app port 5000

\- EC2 instance with an IAM role that can only list one bucket and get/put objects in it

\- App data is bind-mounted from the host and backed up to S3



## Security decisions

\- Least-privilege IAM policy (`iam/s3-backup-policy.json`): no delete, no other buckets

\- No AWS access keys on the server or in this repo

\- SSH restricted to a single IP (/32)

\- S3: public access blocked, versioning and encryption enabled

\- Container runs as a non-root user



## Setup

1\. Create the VPC, public subnet, Internet Gateway, route table and Security Group.

2\. Launch an Ubuntu EC2 instance and install Docker.

3\. Create an S3 bucket. Replace `YOUR-BUCKET-NAME` in `iam/s3-backup-policy.json`,

&#x20;  create the IAM policy and an EC2 role, and attach the role to the instance.

4\. Copy this repo to the server and set your bucket name in `scripts/config.sh`.

5\. Build and run:

&#x20;  ```bash

&#x20;  docker build -t devops-flask-app:1.0 .

&#x20;  chmod +x scripts/\*.sh

&#x20;  ./scripts/start.sh

&#x20;  ```

6\. Open `http://<EC2\_PUBLIC\_IP>:5000`



## Usage

```bash

./scripts/status.sh          # container status + health check

./scripts/logs.sh 50         # last 50 log lines

./scripts/backup.sh          # back up app data to S3

./scripts/verify\_backup.sh   # confirm the latest backup exists in S3

./scripts/stop.sh            # stop the container

```



## Testing and troubleshooting

See \[TROUBLESHOOTING.md](TROUBLESHOOTING.md) for the failures I reproduced and fixed

(Security Group, IAM, Docker, SSH).



## Screenshots

### Application running
![Homepage](docs/screenshots/app-homepage.png)

### Docker container and image
![docker ps](docs/screenshots/docker-ps-image.png)
![docker images](docs/screenshots/docker-ps-image.png.png)

### AWS infrastructure
![EC2 instance](docs/screenshots/ec2-instance.png)
![Security group](docs/screenshots/security-group.png)
![VPC resource map](docs/screenshots/vpc-resource-map.png)

### IAM role and S3 backup
![IAM role identity](docs/screenshots/iam-role-identity.png)
![Backup verified](docs/screenshots/backup-verified.png)

### Least privilege check (delete is denied)
![S3 access denied](docs/screenshots/s3-access-denied.png)



## Cost notes and cleanup

Uses free-tier eligible resources, but public IPv4 addresses and storage can incur charges.

To clean up: terminate EC2, empty and delete the S3 bucket, delete the IAM role and policy,

then delete the Security Group, Internet Gateway, subnet, route table and VPC.



## Lessons learned / future improvements

\- Cron-scheduled backups and an S3 lifecycle rule

\- CloudWatch alarms

\- CI/CD with GitHub Actions, then Infrastructure as Code with Terraform

