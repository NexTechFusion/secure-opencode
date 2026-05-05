FROM node:22-bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends bash ca-certificates git ripgrep python3 \
  && rm -rf /var/lib/apt/lists/*

RUN npm install -g opencode

WORKDIR /workspace
CMD ["bash"]
