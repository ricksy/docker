FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# Base tools + AOSP build deps (Ubuntu 24.04 equivalents)
# RUN dpkg --add-architecture i386 || true && \
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates curl wget git gnupg \
      flex bison build-essential zip unzip rsync \
 #     zlib1g-dev libc6-dev-i386 libncurses5-dev \
 #     xorg-dev libx11-dev lib32z1 libgl1-mesa-dev \
      libxml2-utils xsltproc bc python3 python3-venv \
      openjdk-17-jdk file sudo locales vim \
      e2fsprogs util-linux lsof && \
    locale-gen en_US.UTF-8 && update-locale LANG=en_US.UTF-8 && \
    rm -rf /var/lib/apt/lists/*

# Install the 'repo' tool
RUN curl -fsSL -o /usr/local/bin/repo https://storage.googleapis.com/git-repo-downloads/repo && \
    chmod +x /usr/local/bin/repo

# Non-root user (matched to your host UID/GID if provided)
ARG UID=1000
ARG GID=1000

# Create group/user safely (reuse if exists)
RUN getent group ${GID} >/dev/null || groupadd -g ${GID} builder && \
    id -u ${UID} >/dev/null 2>&1 || useradd -m -u ${UID} -g ${GID} -s /bin/bash builder && \
    echo "builder ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/builder

# Entry script to create + mount a 200G ext4 image via loopback at /aosp
COPY entrypoint.sh /usr/local/sbin/entrypoint.sh
RUN chmod +x /usr/local/sbin/entrypoint.sh

ENTRYPOINT ["/usr/local/sbin/entrypoint.sh"]
CMD ["/bin/bash"]
