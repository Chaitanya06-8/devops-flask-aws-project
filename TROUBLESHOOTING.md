\# Troubleshooting Log



Real problems I hit while building and testing this project, how I diagnosed them,

and how I fixed them. Format: symptom, diagnosis, root cause, fix, lesson.



\## 1. SSH connection timed out

\- \*\*Symptom:\*\* PuTTY showed "Connection timed out".

\- \*\*Diagnosis:\*\* Key, username and instance were fine, so I suspected the network layer. Opening SSH to `0.0.0.0/0` made it work, which isolated the Security Group source rule.

\- \*\*Root cause:\*\* The SSH rule's source IP no longer matched my current public IP (home/mobile ISPs change it).

\- \*\*Fix:\*\* Checked my IP at checkip.amazonaws.com and set the rule to `<my-ip>/32`.

\- \*\*Lesson:\*\* Timeout = network layer; "Access denied" = credentials. Never leave SSH open to the world.



\## 2. Docker build: "the Dockerfile cannot be empty"

\- \*\*Symptom:\*\* `docker build` failed; `wc -c Dockerfile` returned 0 bytes.

\- \*\*Root cause:\*\* A multi-line heredoc paste into the terminal was cut off, leaving an empty file.

\- \*\*Fix:\*\* Recreated the file with `nano` and verified with `cat` and `wc -c` before rebuilding.

\- \*\*Lesson:\*\* Always verify a file's contents after creating it over SSH.



\## 3. App unreachable from the browser (Security Group)

\- \*\*Symptom:\*\* Browser showed "This site can't be reached", while `./status.sh` on the server reported healthy.

\- \*\*Diagnosis:\*\* Server-side curl worked, so the app was fine. A timeout with a healthy app points to the network layer.

\- \*\*Root cause:\*\* I removed the inbound rule for TCP 5000 from the Security Group.

\- \*\*Fix:\*\* Re-added Custom TCP 5000 inbound.

\- \*\*Lesson:\*\* Security Groups drop traffic silently (timeout). "Connection refused" would mean nothing is listening.



\## 4. Container does not restart after `docker kill`

\- \*\*Symptom:\*\* After `docker kill flask-app`, status stayed `Exited (137)` despite `--restart unless-stopped`.

\- \*\*Diagnosis:\*\* `docker inspect` showed exit code 137 and `OOMKilled=false`.

\- \*\*Root cause:\*\* Docker treats a manual stop/kill as intentional, so the restart policy does not apply.

\- \*\*Fix:\*\* `./start.sh`.

\- \*\*Lesson:\*\* When PID 1 exits from inside the container (`kill 1`), Docker restarted it and `RestartCount` increased. The policy protects against crashes, not manual stops.



\## 5. Wrong port mapping

\- \*\*Symptom:\*\* App worked on `localhost:8080` but not on `:5000`.

\- \*\*Diagnosis:\*\* `docker ps` showed `0.0.0.0:8080->5000/tcp`.

\- \*\*Root cause:\*\* Container started with `-p 8080:5000`; the Security Group also only allowed 5000.

\- \*\*Fix:\*\* Removed the container and recreated it with `./start.sh` (`-p 5000:5000`).

\- \*\*Lesson:\*\* The mapping is `HOST:CONTAINER`. Changing the host port also means updating the Security Group.



\## 6. Health check failed right after starting the container

\- \*\*Symptom:\*\* `./status.sh` showed `Connection reset by peer` immediately after `./start.sh`.

\- \*\*Root cause:\*\* Gunicorn had not finished booting yet (race condition).

\- \*\*Fix:\*\* Added a retry loop (5 attempts, 2 seconds apart) to `status.sh`.

\- \*\*Lesson:\*\* Health checks need retries after a start.



\## 7. S3 upload: NoSuchBucket

\- \*\*Symptom:\*\* `NoSuchBucket` on upload and delete.

\- \*\*Root cause:\*\* I used the example placeholder bucket name instead of my real bucket name.

\- \*\*Fix:\*\* Set the variable to the real bucket name.

\- \*\*Lesson:\*\* Replace placeholders; a failed test against a wrong target proves nothing.



\## 8. S3 upload: Unable to locate credentials

\- \*\*Symptom:\*\* `backup.sh` exited with code 1 and a long traceback ending in `Unable to locate credentials`.

\- \*\*Diagnosis:\*\* The IAM role had been detached from the instance (deliberate test).

\- \*\*Fix:\*\* Re-attached `devops-flask-ec2-role` (Actions > Security > Modify IAM role).

\- \*\*Lesson:\*\* No credentials means no identity. The real error is the last line of the traceback.



\## 9. S3 upload: AccessDenied (missing s3:PutObject)

\- \*\*Symptom:\*\* `backup.sh` exited with code 1: "not authorized to perform: s3:PutObject".

\- \*\*Diagnosis:\*\* `aws sts get-caller-identity` still showed the assumed role, so identity was fine; the error named the missing action and resource.

\- \*\*Root cause:\*\* The IAM policy did not include `s3:PutObject`.

\- \*\*Fix:\*\* Added it back; the backup succeeded and `verify\_backup.sh` reported VERIFIED.

\- \*\*Lesson:\*\* "Unable to locate credentials" = no identity. "AccessDenied" = identity exists but the policy lacks the action.



\## 10. Least privilege confirmed (expected failures)

\- `aws s3 ls` returned AccessDenied (no `s3:ListAllMyBuckets`).

\- `aws s3 rm` returned AccessDenied (no `s3:DeleteObject`).

\- These failures are intended: the role can only list one bucket and get/put objects in it.



\## 11. Backup verification and restore

\- Downloaded a backup from S3, listed it with `tar -tzf` (`notes.json`, `visits.json`) and extracted it.

\- The restored `visits.json` contained the real visit counter, proving the backup is restorable.

