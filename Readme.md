Build and run the OVMS built environment in a docker container
==============================================================
The container contains all components for the OVMS compilation and linking of the firmware.
Access either interactively, or via ssh.
Only key access via ssh (file `authorized_keys` needed)

Configure the built environment by editing the `.env` file:
- `CNAME`: name of the container and the hostname
- `USERID`: the `UID` of the user/group of the OVMS git repository. The same user is created inside the container to avoid any permission issues.
- `USERNAME`: name of the user corresponding to the `USERID` 
- `PROJECT_FOLDER`: path to the OVMS repositories. Mapped to `/project` inside the container.
- `SSH_AUTH_KEYS`: path to the file with the public keys for the ssh access (e.g. `/home/username/.ssh/authorized_keys`).
- `GIT_USER`: name of GIT author (stored in global config).
- `GIT_EMAIL`: email address of GIT author (stored in global config).


### Build and Run
- Build the container: `sudo docker-compose build`
- Run the container: `sudo docker-compose up -d`
- Stop the container: `sudo docker-compose down`

## Connect to the container
Interactive connection is possible either from the command line of the server via docker `sudo docker exec -it ovms-idf /bin/bash` or via SSH from any destination.
The SSH port is defined in `docker-compose.yml`. The SSH access is only possible with the private key corresponding to the key defined in `authorized_keys` passed to the container. 
