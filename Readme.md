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

Build the container: `sudo docker-compose build`

Run the container interactively with `sudo docker-compose run --rm ovms-idf`, where `ovms-idf` is the service name in `docker-compose.yml`.

Run the container in the background `sudo docker-compose up -d`, and connect via ssh (Port defined in `docker-compose.yml`.





