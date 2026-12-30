# Troubleshooting Log

Real problems I hit while building and testing this project, how I diagnosed them, and how I fixed them.
Each entry follows the same format: **symptom, diagnosis, root cause, fix, lesson**.

## Quick reference

| # | Problem | Layer | Key lesson |
|---|---------|-------|------------|
| 1 | SSH connection timed out | Network (Security Group) | Timeout = network layer; "Access denied" = credentials |
| 2 | Docker build: Dockerfile cannot be empty | Linux / file handling | Verify files after creating them over SSH |
| 3 | App unreachable from the browser | Network (Security Group) | Server-side curl OK + browser timeout = network layer |
| 4 | Container not restarted after `docker kill` | Docker | Restart policy ignores manual stops |
| 5 | Wrong port mapping | Docker | Mapping is `HOST:CONTAINER` |
| 6 | Health check fails right after start | Application | Health checks need retries |
| 7 | S3 `NoSuchBucket` | S3 / config | Replace placeholders with real values |
| 8 | S3 `Unable to locate credentials` | IAM role | No credentials = no identity |
| 9 | S3 `AccessDenied` on PutObject | IAM policy | Identity exists, permission missing |
| 10 | Least privilege confirmed | IAM policy | Some failures are the goal |
| 11 | Backup verified and restored | Backup | A backup is proven only after a restore |

---

## 1. SSH connection timed out

- **Symptom:** PuTTY showed "Connection timed out".
- **Diagnosis:** The key, username and instance were fine, so I suspected the network layer. Temporarily opening SSH to `0.0.0.0/0` made it work, which isolated the Security Group source rule.
- **Root cause:** The SSH rule's source IP no longer matched my current public IP (home and mobile ISPs change it).
- **Fix:** Checked my IP at checkip.amazonaws.com and set the rule to `<my-ip>/32`.
- **Lesson:** A timeout points to the network layer; "Access denied" points to credentials. Never leave SSH open to the world.

## 2. Docker build: "the Dockerfile cannot be empty"

- **Symptom:** `docker build` failed, and `wc -c Dockerfile` returned 0 bytes.
- **Root cause:** A multi-line heredoc paste into the terminal was cut off, leaving an empty file.
- **Fix:** Recreated the file with `nano` and verified it with `cat` and `wc -c` before rebuilding.
- **Lesson:** Always verify a file's contents after creating it over SSH.

## 3. App unreachable from the browser (Security Group)

- **Symptom:** The browser showed "This site can't be reached", while `./status.sh` on the server reported healthy.
- **Diagnosis:** Server-side curl worked, so the app was fine. A timeout with a healthy app points to the network layer.
- **Root cause:** I removed the inbound rule for TCP 5000 from the Security Group (deliberate test).
- **Fix:** Re-added the Custom TCP 5000 inbound rule.
- **Lesson:** Security Groups drop traffic silently, which shows up as a timeout. "Connection refused" would mean nothing is listening.

## 4. Container does not restart after `docker kill`

- **Symptom:** After `docker kill flask-app`, the status stayed `Exited (137)` despite `--restart unless-stopped`.
- **Diagnosis:** `docker inspect` showed exit code 137 and `OOMKilled=false`.
- **Root cause:** Docker treats a manual stop or kill as intentional, so the restart policy does not apply.
- **Fix:** `./start.sh`.
- **Lesson:** When the main process exits from inside the container (`kill 1`), Docker restarted it and `RestartCount` increased. The policy protects against crashes, not manual stops.

## 5. Wrong port mapping

- **Symptom:** The app worked on `localhost:8080` but not on port 5000.
- **Diagnosis:** `docker ps` showed `0.0.0.0:8080->5000/tcp`.
- **Root cause:** The container was started with `-p 8080:5000` (deliberate test).
- **Fix:** Removed the container and recreated it with `./start.sh` (`-p 5000:5000`).
- **Lesson:** The mapping is `HOST:CONTAINER`. Changing the host port also means updating the Security Group.

## 6. Health check failed right after starting the container

- **Symptom:** `./status.sh` showed `Connection reset by peer` immediately after `./start.sh`.
- **Root cause:** Gunicorn had not finished booting yet (a race condition).
- **Fix:** Added a retry loop to `status.sh` (5 attempts, 2 seconds apart).
- **Lesson:** Health checks need retries after a start.

## 7. S3 upload: NoSuchBucket

- **Symptom:** `NoSuchBucket` on upload and delete.
- **Root cause:** I used the example placeholder bucket name instead of my real bucket name.
- **Fix:** Set the variable to the real bucket name.
- **Lesson:** Replace placeholders with real values. A test against the wrong target proves nothing.

## 8. S3 upload: Unable to locate credentials

- **Symptom:** `backup.sh` exited with code 1 and a long traceback ending in `Unable to locate credentials`.
- **Diagnosis:** The IAM role had been detached from the instance (deliberate test).
- **Fix:** Re-attached `devops-flask-ec2-role` (Actions > Security > Modify IAM role).
- **Lesson:** No credentials means no identity. The real error is the last line of the traceback.

## 9. S3 upload: AccessDenied (missing s3:PutObject)

- **Symptom:** `backup.sh` exited with code 1: "not authorized to perform: s3:PutObject".
- **Diagnosis:** `aws sts get-caller-identity` still showed the assumed role, so identity was fine. The error named the missing action and the resource.
- **Root cause:** The IAM policy did not include `s3:PutObject` (deliberate test).
- **Fix:** Added it back. The backup succeeded and `verify_backup.sh` reported VERIFIED.
- **Lesson:** "Unable to locate credentials" means no identity. "AccessDenied" means the identity exists but the policy lacks the action.

## 10. Least privilege confirmed (expected failures)

- `aws s3 ls` returned AccessDenied (no `s3:ListAllMyBuckets`).
- `aws s3 rm` returned AccessDenied (no `s3:DeleteObject`).
- These failures are intended: the role can only list one bucket and get or put objects in it.

## 11. Backup verification and restore

- Downloaded a backup from S3, listed it with `tar -tzf` (`notes.json`, `visits.json`) and extracted it.
- The restored `visits.json` contained the real visit counter, proving the backup can be restored.
- **Lesson:** A backup is only proven once it has been restored.
