FROM nwodtuhs/exegol:free

# --- CAIRN worker layer ---
# reset exegol's wrapper entrypoint: the cairn dispatcher runs ["sleep", "infinity"]
ENTRYPOINT []

# dedicated Node 22 for the pi coding agent
# (image ships node 18 which lacks the regex /v flag that pi 0.73 requires;
#  a side-by-side install keeps exegol's own node untouched for its tools)
RUN cd /opt && \
    curl -fsSL https://nodejs.org/dist/v22.14.0/node-v22.14.0-linux-x64.tar.xz -o node22.tar.xz && \
    tar -xJf node22.tar.xz && \
    mv node-v22.14.0-linux-x64 node22 && \
    rm node22.tar.xz && \
    /opt/node22/bin/npm install -g --prefix /opt/node22 @mariozechner/pi-coding-agent@0.73.0 && \
    rm -f /usr/bin/pi /usr/local/bin/pi && \
    printf 'export PATH=/opt/node22/bin:$PATH\n' > /etc/profile.d/00-node22.sh

ENV PATH=/opt/node22/bin:$PATH

# task workspace: pi's cwd; notes/artifacts are shared between parallel workers here
RUN mkdir -p /root/workspace && \
    cd /root/workspace && git init

COPY ./AGENTS.md /root/workspace/AGENTS.md
COPY ./.agents /root/workspace/.agents

# tool index injected into every worker session's system prompt (agent-dir APPEND_SYSTEM.md;
# read by pi regardless of --no-context-files)
COPY ./APPEND_SYSTEM.md /opt/cairn/APPEND_SYSTEM.md
COPY ./cairn-agent-dir.sh /etc/profile.d/cairn-agent-dir.sh
COPY ./exegol-tools-path.sh /etc/profile.d/10-exegol-tools.sh
RUN mkdir -p /tmp/cairn-pi/pi-deepseek-v4.1-flash && \
    cp /opt/cairn/APPEND_SYSTEM.md /tmp/cairn-pi/pi-deepseek-v4.1-flash/APPEND_SYSTEM.md && \
    sed -i 's/\r$//' /etc/profile.d/cairn-agent-dir.sh /etc/profile.d/10-exegol-tools.sh && \
    chmod +x /etc/profile.d/cairn-agent-dir.sh /etc/profile.d/10-exegol-tools.sh

ENV TZ=Asia/Seoul
ENV PYTHONUNBUFFERED=1

WORKDIR /root/workspace
