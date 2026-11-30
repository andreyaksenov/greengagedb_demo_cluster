FROM ubuntu:22.04

ARG GREENGAGE_VERSION=6.32.0
ARG PXF_VERSION=6.18.0
ARG GPBACKUP_VERSION=1.32.0

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

# Install base tools, OpenSSH, JDK 17 required by PXF, and pip used in PL/Python examples.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl gnupg locales sudo vim python3-pip \
        openssh-server openssh-client openjdk-17-jdk-headless \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

# Add the Greengage DB APT repository and install Greengage DB, PXF, and gpbackup.
# The gpbackup package links its utilities to the bin directory of the installed Greengage DB.
RUN mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://greengagedb.org/repositories/gpg \
        | gpg --dearmor -o /etc/apt/keyrings/greengagedb.gpg \
    && echo 'deb [signed-by=/etc/apt/keyrings/greengagedb.gpg] https://greengagedb.org/repositories/ubuntu/22.04/x86_64 greengagedb main' \
        > /etc/apt/sources.list.d/greengagedb.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        greengage6=${GREENGAGE_VERSION} \
        pxf-server=${PXF_VERSION} \
        pxf-cli=${PXF_VERSION} \
        greengage6-pxf-fdw=${PXF_VERSION} \
        gpbackup=${GPBACKUP_VERSION} \
    && rm -rf /var/lib/apt/lists/*

# Create a symlink to Python 2, which Greengage DB 6 requires on Ubuntu 22.04.
# Install the future package, which provides the builtins module imported by gpssh and other management utilities.
# Ubuntu 22.04 has no Python 2 package for it, so it is installed with pip for Python 2.7.
RUN ln -s python2 /usr/bin/python \
    && curl -fsSL https://bootstrap.pypa.io/pip/2.7/get-pip.py -o /tmp/get-pip.py \
    && python2 /tmp/get-pip.py --no-warn-script-location \
    && python2 -m pip install --no-cache-dir future==0.16 \
    && rm -f /tmp/get-pip.py

# Create the gpadmin administrative user.
RUN groupadd gpadmin \
    && useradd -r -m -g gpadmin -s /bin/bash gpadmin \
    && echo 'gpadmin:password' | chpasswd \
    && echo 'gpadmin ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/gpadmin \
    && chmod 0440 /etc/sudoers.d/gpadmin \
    && printf '%s\n' \
        'gpadmin soft nofile 524288' \
        'gpadmin hard nofile 524288' \
        'gpadmin soft nproc 150000' \
        'gpadmin hard nproc 150000' \
        > /etc/security/limits.d/gpadmin.conf

# Configure sshd and generate an SSH key pair for gpadmin.
# All hosts are built from the same image and share the gpadmin key pair,
# so authorizing the key enables passwordless SSH between the hosts.
# Host key checking is disabled because host keys change on every image rebuild,
# while known_hosts files persist in the home directory volumes.
RUN ssh-keygen -A \
    && mkdir -p /run/sshd \
    && sed -ri 's/^#?UsePAM .*/UsePAM no/' /etc/ssh/sshd_config \
    && sed -ri 's/^#?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -ri 's/^#?MaxStartups .*/MaxStartups 100/' /etc/ssh/sshd_config \
    && printf '%s\n' \
        'Host *' \
        '    StrictHostKeyChecking no' \
        '    UserKnownHostsFile /dev/null' \
        '    LogLevel ERROR' \
        > /etc/ssh/ssh_config.d/demo_cluster.conf \
    && sudo -u gpadmin ssh-keygen -t rsa -b 4096 -N '' -f /home/gpadmin/.ssh/id_rsa \
    && sudo -u gpadmin cp /home/gpadmin/.ssh/id_rsa.pub /home/gpadmin/.ssh/authorized_keys \
    && chmod 0600 /home/gpadmin/.ssh/authorized_keys
