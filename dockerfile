#
# Create Open Vehicle Monitoring System Build environment
# =======================================================
#
# Complete OVS development environment available
# Project path /project defined in docker-compose.yml
# 
# Either access shell: sudo docker exec -it ovms-idf /bin/bash
# Or connect via ssh with private key (authorized_keys file defined in docker-compose.yml)
# The ssh access allows to work remotely via VSCode as well

FROM ubuntu:24.04

USER root

# default values overwritten by docker-compose file
ARG MYUID=1001
ARG UNAME=developer
ARG GIT_USER=
ARG GIT_EMAIL=

ARG DEBIAN_FRONTEND=noninteractive

# Setup the OVMS version of the ESP-IDF

ARG IDF_OVMS_URL=https://github.com/openvehicles/esp-idf.git
ARG IDF_OVMS_BRANCH=master
ARG IDF_CLONE_SHALLOW=1
ARG IDF_CLONE_SHALLOW_DEPTH=1

ARG IDF_XTENSA_TAR_FILE=https://dl.espressif.com/dl/xtensa-esp32-elf-linux64-1.22.0-97-gc752ad5-5.2.0.tar.gz

ENV IDF_PATH=/opt/esp/idf
ENV IDF_TOOLS_PATH=/opt/esp

RUN : \
  && apt-get update \
  && apt-get install -y \
    apt-utils \
    bison \
    build-essential \
    bzip2 \
    ca-certificates \
    ccache \
    check \
    curl \
    dos2unix \
    flex \
    git \
    git-lfs \
    gperf \
    lcov \
    libbsd-dev \
    libffi-dev \
    libglib2.0-0 \
    libncurses-dev \
    libpixman-1-0 \
    libsdl2-2.0-0 \
    libslirp0 \
    libusb-1.0-0-dev \
    make \
    nano \
    ninja-build \
    python3 \
    python3-venv \
    python3-pip \
    ruby \
    unzip \
    wget \
    xz-utils \
    zip \
  && apt-get autoremove -y \
  && rm -rf /var/lib/apt/lists/* \
  && update-alternatives --install /usr/bin/python python /usr/bin/python3 10 \
  && :

RUN echo Clone $IDF_OVMS_URL Branch $IDF_OVMS_BRANCH && \
    git clone --recursive \
      ${IDF_CLONE_SHALLOW:+--depth=${IDF_CLONE_SHALLOW_DEPTH} --shallow-submodules} \
      ${IDF_OVMS_BRANCH:+-b $IDF_OVMS_BRANCH} \
      $IDF_OVMS_URL $IDF_PATH && \
    git config --system --add safe.directory $IDF_PATH

RUN cd $IDF_TOOLS_PATH && \
    wget $IDF_XTENSA_TAR_FILE -O xtensa.tar.gz && \
    tar -xzf xtensa.tar.gz && \
    rm xtensa.tar.gz
    
# install the required OVMS python tools
RUN python -m pip install --break-system-packages -r $IDF_PATH/requirements.txt

# ESP-IDF 3.3 for OVMS
RUN echo "export IDF_PATH=$IDF_PATH" >> /root/.bashrc
RUN echo "export IDF_TOOLS_PATH=$IDF_TOOLS_PATH" >> /root/.bashrc
RUN echo "export PATH=\"$IDF_TOOLS_PATH/xtensa-esp32-elf/bin:\$PATH\" " >> /root/.bashrc
RUN echo ". $IDF_PATH/export.sh > /dev/null 2>&1 || true" >> /root/.bashrc
RUN sed -i -E "s/^#?force_color_prompt.*/force_color_prompt=yes/" /root/.bashrc

# The constraint file has been downloaded and the right Python package versions installed. No need to check and
# download this at every invocation of the container.
ENV IDF_PYTHON_CHECK_CONSTRAINTS=no

# Ccache is installed, enable it by default
ENV IDF_CCACHE_ENABLE=1

# create user with require UID/GID
RUN if grep $MYUID /etc/passwd; then \
      unam=$(grep $MYUID /etc/passwd | grep -oE '^[^:]+') && \
      echo "Delete user/group $unam"  &&\
      deluser --remove-home $unam; \
    fi && \
    echo "Create User $UNAME" && \
    groupadd -g $MYUID $UNAME  && \
    useradd $UNAME -u $MYUID -g $MYUID -m && \
    usermod --shell /bin/bash $UNAME

RUN cp /root/.bashrc /home/$UNAME && \
    echo "cd /project" >> /home/$UNAME/.bashrc && \
    chown $MYUID:$MYUID /home/$UNAME/.bashrc

RUN chown -R $MYUID:$MYUID /opt

# set git author/email 
USER $MYUID
RUN echo "Set git author to $GIT_USER and email to $GIT_EMAIL" && \
    if test -n $GIT_USER; then \
       git config --global user.name "$GIT_USER"; \
    fi && \
    if test -n $GIT_EMAIL; then \
       git config --global user.email "$GIT_EMAIL"; \
    fi

USER root
# Setup SSH Server
RUN apt-get update && apt-get install -y openssh-server net-tools
RUN ssh-keygen -A

RUN mkdir /home/$UNAME/.ssh
RUN touch /home/$UNAME/.ssh/authorized_keys
RUN chown -R $MYUID:$MYUID /home/$UNAME/.ssh
RUN chmod 700 /home/$UNAME/.ssh/authorized_keys
RUN sed -i "s/^HostKey(.*)/# /g" /etc/ssh/sshd_config
RUN sed -i -E "s/^#?PasswordAuthentication.*/PasswordAuthentication no/" /etc/ssh/sshd_config
RUN sed -i -E "s/^#?PermitRootLogin.*/PermitRootLogin no/" /etc/ssh/sshd_config

# Enable HostKey
RUN chmod 744 /etc/ssh/ssh_host_*
RUN echo "HostKey /etc/ssh/ssh_host_ed25519_key" >> /etc/ssh/sshd_config

# Expose the SSH port
EXPOSE 22

# access via ssh
CMD ["/usr/sbin/sshd", "-D"] 
