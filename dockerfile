#
# Create Open Vehicle Monitoring System Build environment
# =======================================================

FROM ubuntu:24.04

# default values overwritten by docker-compose file
ARG MYUID=1001
ARG UNAME=developer

ARG DEBIAN_FRONTEND=noninteractive

ARG IDF_OVMS_URL=https://github.com/openvehicles/esp-idf.git
ARG IDF_OVMS_BRANCH=master
ARG IDF_CLONE_SHALLOW=1
ARG IDF_CLONE_SHALLOW_DEPTH=1

ARG IDF_XTENSA_TAR_FILE=https://dl.espressif.com/dl/xtensa-esp32-elf-linux64-1.22.0-80-g6c4433a-5.2.0.tar.gz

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

# Add get_idf as alias
RUN echo 'alias get_idf=". /opt/esp/idf/export.sh"' >> /root/.bashrc

# Add xtensa to .bash_rc
RUN echo "alias get_esp32='export PATH=\"$PATH:/opt/esp/xtensa-esp32-elf/bin\"' " >> /root/.bashrc
RUN echo "export PATH=\"$PATH:/opt/esp/xtensa-esp32-elf/bin\" " >> /root/.bashrc
RUN echo "alias ll='ls -alF'" >> /root/.bashrc
RUN echo "alias la='ls -A'" >> /root/.bashrc
RUN echo "alias l='ls -CF'" >> /root/.bashrc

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
    useradd $UNAME -u $MYUID -g $MYUID -m

RUN cp /root/.bashrc /home/$UNAME && \
    chown $MYUID:$MYUID /home/$UNAME/.bashrc

RUN chown -R $MYUID:$MYUID /opt

WORKDIR /project
COPY entrypoint.sh /opt/esp/entrypoint.sh
RUN chmod +x /opt/esp/entrypoint.sh
ENTRYPOINT [ "/opt/esp/entrypoint.sh" ]
CMD [ "/bin/bash" ]
