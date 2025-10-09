Build and run the OVMS built environment in a docker container
==============================================================
Configure the built environment by editing the `.env` file:
- `CNAME`: name of the container and the hostname
- `USERID`: the `UID` of the user/group of the OVMS git repository. The same user is created inside the container to avoid any permission issues.
- `USERNAME`: name of the user corresponding to the `USERID` 
- `PROJECT_FOLDER`: path to the OVMS repositories. Mapped to `/project` inside the container.
- `GIT_USER`: name of GIT author (stored in global config).
- `GIT_EMAIL`: email address of GIT author (stored in global config).

Build the container: `sudo docker-compose build`

Run the container interactively with `sudo docker-compose run --rm ovms-idf`, where `ovms-idf` is the service name in `docker-compose.yml`.





