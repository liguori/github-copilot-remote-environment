FROM mcr.microsoft.com/dotnet/sdk:10.0-noble

ARG COPILOT_VERSION=v1.0.130-6
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       build-essential ca-certificates curl git gnupg golang-go jq openjdk-21-jdk \
       python3 python3-pip python3-venv procps tar unzip \
    && mkdir -p /usr/share/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
       | gpg --dearmor -o /usr/share/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_24.x nodistro main" \
       > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    base="https://github.com/github/copilot-cli/releases/download/${COPILOT_VERSION}"; \
    curl -fsSL "$base/copilot-linux-x64.tar.gz" -o /tmp/copilot.tar.gz; \
    curl -fsSL "$base/SHA256SUMS.txt" -o /tmp/copilot-sums; \
    cd /tmp; \
    grep '  copilot-linux-x64.tar.gz$' copilot-sums | sed 's/copilot-linux-x64.tar.gz/copilot.tar.gz/' | sha256sum -c -; \
    tar -xzf copilot.tar.gz -C /usr/local/bin; \
    rm copilot.tar.gz copilot-sums

RUN set -eu; \
    curl -fsSL https://update.code.visualstudio.com/api/update/cli-linux-x64/stable/latest -o /tmp/vscode.json; \
    url="$(jq -er .url /tmp/vscode.json)"; \
    hash="$(jq -er .sha256hash /tmp/vscode.json)"; \
    curl -fsSL "$url" -o /tmp/vscode.tar.gz; \
    printf '%s  %s\n' "$hash" /tmp/vscode.tar.gz | sha256sum -c -; \
    tar -xzf /tmp/vscode.tar.gz -C /usr/local/bin code; \
    rm /tmp/vscode.json /tmp/vscode.tar.gz

RUN useradd --create-home --shell /bin/bash developer \
    && mkdir -p /workspace \
    && chown developer:developer /workspace
USER developer
WORKDIR /workspace
CMD ["sleep", "infinity"]
