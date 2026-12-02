# Troubleshooting

## `make connect`: "TargetNotConnected"
The instance isn't running or the SSM agent hasn't registered yet.
`make status` should show `running` then `Online`. After first boot or `make start`,
wait 1-2 minutes. The instance needs outbound internet (public IP + IGW) to reach SSM;
with `create_vpc = false`, confirm your default VPC subnets are public.

## `SessionManagerPlugin is not found`
Install the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html).

## Connected to the port, but ORA-12541 / ORA-12514 / connection reset
The database is probably still starting. On the instance:
```bash
sudo docker ps
sudo docker logs --tail 50 oracle-free      # look for "DATABASE IS READY TO USE!"
sudo tail -50 /var/log/oracle-bootstrap.log # user-data log
```
Use the service name `FREEPDB1` (not `FREE`, which is the CDB).

## ORA-01017 invalid username/password
Use `make password`. The password is set on **first** database creation only. If you
change the SSM value later, the existing DB keeps the old one. Reset inside
the container: `sudo docker exec oracle-free ./setPassword.sh '<new>'`.

## Image pull fails
Check `/var/log/oracle-bootstrap.log`. Oracle's registry occasionally rate-limits or
is slow; re-run by hand: `sudo docker pull container-registry.oracle.com/database/free:latest`,
then re-run the `docker run` from `scripts/user-data.sh.tftpl` (password from `make password`).
Confirm the current tag on the [registry page](https://container-registry.oracle.com/ords/ocr/ba/database/free).

## Out of disk
The image is large. If you grow data, raise `root_volume_size_gb` and apply (EBS
grows online; run `sudo growpart /dev/nvme0n1 1 && sudo xfs_growfs /`).

## Container missing after stop/start
`sudo systemctl status docker` and `sudo docker ps -a`. The container uses
`--restart unless-stopped` and Docker is enabled at boot. Start manually with
`sudo docker start oracle-free`.

## user-data edits don't apply
By design: user-data only runs on first boot and changes are ignored to protect
your data. Edit on the box, or `terraform taint aws_instance.oracle` (destroys the DB).

## Terraform: backend errors
`make up` needs `terraform/backend.hcl`. The profile in it must be able to read/write the
bucket. If a lock is stuck, delete the `.tflock` object next to the state in S3.
