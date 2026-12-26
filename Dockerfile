FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS build-stage
ARG AUBE_VERSION=1.40.0
RUN apt-get update \
  && apt-get install -y curl ca-certificates \
  && curl -fsSL "https://github.com/jdx/aube/releases/download/v${AUBE_VERSION}/aube-v${AUBE_VERSION}-x86_64-unknown-linux-gnu.tar.gz" \
  | tar -xz -C /usr/local/bin \
  && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json aube-lock.yaml aube-workspace.yaml ./
COPY . .
ENV PUPPETEER_SKIP_DOWNLOAD=true
RUN aube ci
RUN aube run build

FROM build-stage AS run-stage
CMD ["aube", "run", "start"]

FROM scratch AS export-stage
COPY --from=build-stage /app/dist .
