# syntax=docker/dockerfile:1.7

FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS security-builder

SHELL ["/bin/ash", "-eo", "pipefail", "-c"]

ARG TARGETOS
ARG TARGETARCH

RUN apk add --no-cache git=2.56.1-r0

WORKDIR /build/rcon-cli

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    git clone --filter=blob:none https://github.com/itzg/rcon-cli.git . \
    && git checkout --detach ffe5ac4eab6b0956f743683e4d7e8df380893006 \
    && go mod edit -require=golang.org/x/text@v0.41.0 \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" go build -trimpath -ldflags="-s -w" -o /out/rcon-cli .

WORKDIR /build/mc-monitor

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    git clone --filter=blob:none https://github.com/itzg/mc-monitor.git . \
    && git checkout --detach e4c239b12b6546166ce4a5eb08543c350dc63f4b \
    && go mod edit -require=google.golang.org/grpc@v1.83.2 -require=golang.org/x/net@v0.64.0 \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" go build -trimpath -ldflags="-s -w" -o /out/mc-monitor .

WORKDIR /build/mc-server-runner

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    git clone --filter=blob:none https://github.com/itzg/mc-server-runner.git . \
    && git checkout --detach 446f7983c7b0c089f634c77316f02430e220aa7c \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" go build -trimpath -ldflags="-s -w" -o /out/mc-server-runner .

WORKDIR /build/easy-add

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    git clone --filter=blob:none https://github.com/itzg/easy-add.git . \
    && git checkout --detach 54fea60304167fdc2590acf738c31d303f309922 \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" go build -trimpath -ldflags="-s -w" -o /out/easy-add .

RUN mkdir -p /out/jars \
    && fetch_jar() { \
         dest="$1"; path="$2"; \
         wget -q -U "Mozilla/5.0" -O "$dest" "https://repo.maven.apache.org/maven2/$path" \
         || { sleep 2; wget -q -U "Mozilla/5.0" -O "$dest" "https://maven-central.storage-download.googleapis.com/maven2/$path"; }; \
       } \
    && fetch_jar /out/jars/micrometer-core-1.16.5.jar io/micrometer/micrometer-core/1.16.6/micrometer-core-1.16.6.jar \
    && fetch_jar /out/jars/micrometer-observation-1.16.5.jar io/micrometer/micrometer-observation/1.16.6/micrometer-observation-1.16.6.jar \
    && fetch_jar /out/jars/micrometer-commons-1.16.5.jar io/micrometer/micrometer-commons/1.16.6/micrometer-commons-1.16.6.jar \
    && fetch_jar /out/jars/bcprov-jdk18on-1.84.jar org/bouncycastle/bcprov-jdk18on/1.85/bcprov-jdk18on-1.85.jar \
    && fetch_jar /out/jars/scala-library-2.13.1.jar org/scala-lang/scala-library/2.13.9/scala-library-2.13.9.jar \
    && fetch_jar /out/jars/jackson-core-3.1.3.jar tools/jackson/core/jackson-core/3.1.7/jackson-core-3.1.7.jar \
    && fetch_jar /out/jars/jackson-databind-3.1.3.jar tools/jackson/core/jackson-databind/3.1.7/jackson-databind-3.1.7.jar \
    && fetch_jar /out/jars/jackson-core-2.22.2.jar com/fasterxml/jackson/core/jackson-core/2.22.3/jackson-core-2.22.3.jar \
    && fetch_jar /out/jars/jackson-databind-2.22.2.jar com/fasterxml/jackson/core/jackson-databind/2.22.3/jackson-databind-2.22.3.jar \
    && echo "1957ef2deaffbc1fb98cebfd0f5b3109ecf19c994d7e5378598c20747ba8d68b  /out/jars/micrometer-core-1.16.5.jar" | sha256sum -c - \
    && echo "4c0826d5e7c8522a8e111470b4e77f77b0a10f520eb5502ddd143fdbcedb2340  /out/jars/micrometer-observation-1.16.5.jar" | sha256sum -c - \
    && echo "45aff76226830db257f4bc39a5bcff83d633e572fee9dc4e45cfa12af9a0a49a  /out/jars/micrometer-commons-1.16.5.jar" | sha256sum -c - \
    && echo "20af26bf6060bb8005cc2389916812c1e0e998dc48d2ced7131b89461b54cff7  /out/jars/bcprov-jdk18on-1.84.jar" | sha256sum -c - \
    && echo "317e0cd80aa8b0ce9e98d154053d9a0f5acc63854b68ca5522d3e017c68dc8e5  /out/jars/scala-library-2.13.1.jar" | sha256sum -c - \
    && echo "7608c367fd8a92666d28711519599543c180298259963184ce04d2947a8f71e7  /out/jars/jackson-core-3.1.3.jar" | sha256sum -c - \
    && echo "48c781de87e2016e1f0d973748a27130f11643e7ac080173f40e2d9669d84be3  /out/jars/jackson-databind-3.1.3.jar" | sha256sum -c - \
    && echo "8a501126a385b25841915d839508f8a66e2a0dbc8a6709d055ef3b3e852b094c  /out/jars/jackson-core-2.22.2.jar" | sha256sum -c - \
    && echo "556db5439e206114346043f68d200497dc96a0bca62a360a81784092ebd0e0a9  /out/jars/jackson-databind-2.22.2.jar" | sha256sum -c -

FROM itzg/minecraft-server:java25@sha256:83c076bb24c87e5a5cf5d884d180c7be8896a4c1d5963d74a39a4325401cc2ba

ARG BASE_IMAGE=itzg/minecraft-server:java25@sha256:83c076bb24c87e5a5cf5d884d180c7be8896a4c1d5963d74a39a4325401cc2ba
ARG BUILD_DATE=unknown
ARG VCS_REF=local
ARG IMAGE_VERSION=0.1.0

LABEL org.opencontainers.image.title="Servidor Minecraft Core"
LABEL org.opencontainers.image.description="Servidor Minecraft Forge 26.3 sem mods com Clean Architecture"
LABEL org.opencontainers.image.version="${IMAGE_VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.revision="${VCS_REF}"
LABEL org.opencontainers.image.vendor="minecraft-server"
LABEL org.opencontainers.image.base.name="${BASE_IMAGE}"
LABEL org.opencontainers.image.source="https://github.com/victorh-silveira/minecraft-core-server"

USER 0

RUN apt-get update \
    && apt-get install -y --no-install-recommends --only-upgrade \
        apt=2.8.4ubuntu0.1 \
        dbus=1.14.10-4ubuntu4.2 \
        libapt-pkg6.0t64=2.8.4ubuntu0.1 \
        libbrotli1=1.1.0-2ubuntu0.1 \
        libc-bin=2.39-0ubuntu8.13 \
        libc6=2.39-0ubuntu8.13 \
        libdbus-1-3=1.14.10-4ubuntu4.2 \
        libssl3t64=3.0.13-0ubuntu3.18 \
        locales=2.39-0ubuntu8.13 \
        login=1:4.13+dfsg1-4ubuntu3.4 \
        openssl=3.0.13-0ubuntu3.18 \
        passwd=1:4.13+dfsg1-4ubuntu3.4 \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /usr/local/bin/gosu /usr/local/bin/restify

COPY --from=security-builder --chmod=0755 /out/rcon-cli /usr/local/bin/rcon-cli
COPY --from=security-builder --chmod=0755 /out/mc-monitor /usr/local/bin/mc-monitor
COPY --from=security-builder --chmod=0755 /out/mc-server-runner /usr/local/bin/mc-server-runner
COPY --from=security-builder --chmod=0755 /out/easy-add /usr/bin/easy-add
COPY --from=security-builder --chmod=0644 /out/jars/ /usr/share/mc-image-helper-1.70.1/lib/

USER 1000

COPY --chown=minecraft:minecraft app/runtime/configs/server.properties /templates/server.properties
COPY --chown=minecraft:minecraft app/runtime/configs/server-icon.png /templates/server-icon.png
COPY --chown=minecraft:minecraft app/runtime/mods/mods-manifest.json /templates/mods-manifest.json

WORKDIR /data

STOPSIGNAL SIGTERM

EXPOSE 25565/tcp
EXPOSE 25575/tcp

ENV UID=1000 \
    GID=1000 \
    ENABLE_RCON=true \
    USE_AIKAR_FLAGS=true \
    SYNC_CHUNK_WRITES=true

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
    CMD ["mc-health"]

VOLUME ["/data"]
