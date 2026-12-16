FROM debian:bookworm

# The language and time zone are chosen at start-up (same as Home Assistant): see run.sh
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 LC_ALL=C.UTF-8

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server sudo jq git curl wget ca-certificates gnupg \
      nano vim less htop procps psmisc iproute2 iputils-ping dnsutils \
      unzip zip tar rsync cron screen bash-completion locales tzdata \
      man-db manpages manpages-fr manpages-dev \
      python3 python3-pip python3-venv build-essential xz-utils nginx \
      qemu-utils genisoimage openssh-client \
 && sed -i -E 's/^# *((en_US|fr_FR)\.UTF-8 UTF-8)/\1/' /etc/locale.gen \
 && locale-gen \
 && echo 'deb http://deb.debian.org/debian bookworm-backports main' > /etc/apt/sources.list.d/backports.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends -t bookworm-backports tmux \
 && case "$(dpkg --print-architecture)" in \
      arm64) apt-get install -y --no-install-recommends qemu-system-arm qemu-efi-aarch64 ;; \
      amd64) apt-get install -y --no-install-recommends qemu-system-x86 ovmf ;; \
    esac \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd \
 && apt-mark showmanual | sort > /etc/paquets-de-base.txt \
 && printf 'DPkg::Post-Invoke { "apt-mark showmanual 2>/dev/null | sort > /data/paquets-installes.txt || true"; };\n' > /etc/apt/apt.conf.d/99-memoriser-paquets

# Web terminal: ttyd (official release, SHA-256 checksum verified)
ARG TTYD_VERSION=1.7.7
RUN case "$(dpkg --print-architecture)" in \
      arm64) A=aarch64 ;; amd64) A=x86_64 ;; *) echo "unsupported architecture" ; exit 1 ;; \
    esac \
 && cd /tmp \
 && curl -fsSLO "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.$A" \
 && curl -fsSL "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/SHA256SUMS" -o SHA256SUMS \
 && grep -E "[ *]ttyd\.$A\$" SHA256SUMS | sed 's/\*/ /' | sha256sum -c - \
 && install -m 755 "ttyd.$A" /usr/bin/ttyd \
 && rm -f "ttyd.$A" SHA256SUMS \
 && ttyd --version

# Development tools (official releases, SHA-256 checksums verified):
# VS Code in the browser (code-server), Node.js LTS, uv (Python), gh (GitHub).
# GitHub files are checked against the digest published by GitHub, Node.js against SHASUMS256.txt.
ARG CODE_SERVER_VERSION=4.131.0
ARG NODE_VERSION=26.15.0
ARG UV_VERSION=0.13.15
ARG GH_VERSION=2.107.0
RUN set -e; \
    case "$(dpkg --print-architecture)" in \
      arm64) CS=arm64; GHA=arm64; UVA=aarch64; NDA=arm64 ;; \
      amd64) CS=amd64; GHA=amd64; UVA=x86_64; NDA=x64 ;; \
      *) echo "unsupported architecture"; exit 1 ;; \
    esac; \
    cd /tmp; \
    github() { \
      attendu=$(curl -fsSL "https://api.github.com/repos/$1/releases/tags/$2" \
        | jq -r --arg n "$3" '.assets[] | select(.name == $n) | .digest' | sed 's/^sha256://'); \
      [ -n "$attendu" ] && [ "$attendu" != "null" ] || { echo "No checksum found for $3"; exit 1; }; \
      curl -fsSL -o "$3" "https://github.com/$1/releases/download/$2/$3"; \
      echo "$attendu  $3" | sha256sum -c -; \
    }; \
    github coder/code-server "v$CODE_SERVER_VERSION" "code-server-$CODE_SERVER_VERSION-linux-$CS.tar.gz"; \
    mkdir -p /usr/lib/code-server; \
    tar -xzf "code-server-$CODE_SERVER_VERSION-linux-$CS.tar.gz" -C /usr/lib/code-server --strip-components=1; \
    ln -s /usr/lib/code-server/bin/code-server /usr/bin/code-server; \
    github astral-sh/uv "$UV_VERSION" "uv-$UVA-unknown-linux-gnu.tar.gz"; \
    tar -xzf "uv-$UVA-unknown-linux-gnu.tar.gz"; \
    install -m 755 "uv-$UVA-unknown-linux-gnu/uv" "uv-$UVA-unknown-linux-gnu/uvx" /usr/bin/; \
    github cli/cli "v$GH_VERSION" "gh_${GH_VERSION}_linux_$GHA.tar.gz"; \
    tar -xzf "gh_${GH_VERSION}_linux_$GHA.tar.gz"; \
    install -m 755 "gh_${GH_VERSION}_linux_$GHA/bin/gh" /usr/bin/gh; \
    curl -fsSLO "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION-linux-$NDA.tar.xz"; \
    curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/SHASUMS256.txt" | grep " node-v$NODE_VERSION-linux-$NDA.tar.xz\$" | sha256sum -c -; \
    mkdir -p /usr/lib/nodejs; \
    tar -xJf "node-v$NODE_VERSION-linux-$NDA.tar.xz" -C /usr/lib/nodejs --strip-components=1; \
    for b in node npm npx; do ln -s "/usr/lib/nodejs/bin/$b" "/usr/bin/$b"; done; \
    rm -rf /tmp/*; \
    code-server --version; node --version; npm --version; uv --version; gh --version | head -1

# Docker client (official Docker repository, signing key fingerprint checked).
# The Docker engine itself runs in the isolated virtual machine (see docker-vm).
RUN install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/debian/gpg -o /tmp/docker.asc \
 && gpg --show-keys --with-colons /tmp/docker.asc | grep -q '^fpr:::::::::9DC858229FC7DD38854AE2D88D81803C0EBFCD88:' \
 && gpg --dearmor -o /etc/apt/keyrings/docker.gpg /tmp/docker.asc && rm /tmp/docker.asc \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian bookworm stable" > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin docker-compose-plugin \
 && rm -rf /var/lib/apt/lists/*

COPY rootfs/ /
RUN chmod 755 /usr/bin/project /usr/bin/onglets /usr/bin/config-github /usr/bin/docker-vm \
 && rm -f /etc/nginx/sites-enabled/default

COPY run.sh /run.sh
RUN chmod +x /run.sh

CMD ["/run.sh"]
