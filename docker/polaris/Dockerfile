# syntax=docker/dockerfile:1

# Polaris-Emulator has no Docker distribution of its own, so the stack keeps
# the Dockerfile and supplies the repository as the named build context
# "polaris" (see compose.dev.yaml).
FROM --platform=$BUILDPLATFORM eclipse-temurin:25-jdk-noble AS build
WORKDIR /build/Emulator
# Without unzip, mvnw downloads a tarball but still checks the pinned ZIP hash.
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*
COPY --from=polaris Emulator/pom.xml Emulator/mvnw Emulator/mvnw.cmd ./
COPY --from=polaris Emulator/.mvn ./.mvn
COPY --from=polaris Emulator/src ./src
COPY --from=polaris Emulator/config ./config
COPY --from=polaris Emulator/abi-baseline ./abi-baseline
RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -ntp package -DskipTests \
    && cp target/Polaris-*-jar-with-dependencies.jar /build/polaris.jar

FROM eclipse-temurin:25-jre-noble
ARG POLARIS_REPO=https://github.com/habbinho-hotel/Polaris-Emulator
ARG POLARIS_REVISION=unknown
ARG HOTEL_REPO=https://github.com/habbinho-hotel/hotel
ARG HOTEL_REVISION=unknown
ARG IMAGE_VERSION=dev
LABEL org.opencontainers.image.title="Polaris Emulator" \
      org.opencontainers.image.description="Polaris game server for the Habbinho hotel" \
      org.opencontainers.image.source=$POLARIS_REPO \
      org.opencontainers.image.revision=$POLARIS_REVISION \
      org.opencontainers.image.version=$IMAGE_VERSION \
      org.opencontainers.image.licenses=GPL-3.0-only \
      io.habbinho.stack.source=$HOTEL_REPO \
      io.habbinho.stack.revision=$HOTEL_REVISION

WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data /var/www/gamedata \
    && chown 1000:1000 /app /data
COPY --from=build /build/polaris.jar /app/polaris.jar
COPY --from=polaris ["config example/config.ini.example", "/app/config.ini.example"]
COPY --from=polaris LICENSE /app/LICENSE
COPY --chmod=755 entrypoint.sh /entrypoint.sh

USER 1000:1000
EXPOSE 2096
HEALTHCHECK --interval=15s --timeout=5s --start-period=180s --retries=10 \
    CMD ["curl", "--fail", "--silent", "--max-time", "3", "http://127.0.0.1:2096/api/health"]
ENTRYPOINT ["/entrypoint.sh"]
