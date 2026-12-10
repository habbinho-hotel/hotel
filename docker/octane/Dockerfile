# syntax=docker/dockerfile:1

# Octane and Octane-Renderer are separate repositories. They are supplied as
# the named build contexts "octane" and "renderer" (see compose.dev.yaml) and
# placed side by side because Octane resolves ../Octane-Renderer at build time.
FROM --platform=$BUILDPLATFORM node:22-bookworm-slim AS build
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    YARN_ENABLE_TELEMETRY=0 \
    OCTANE_JSON_MODE=jsonc \
    OCTANE_SINGLE_BUNDLE=1 \
    VITE_BASE=/ \
    NODE_OPTIONS=--max-old-space-size=3072
RUN corepack enable
WORKDIR /src

# Octane-Renderer is consumed as source: Octane aliases @octane/* straight to
# these files, and pixi.js is loaded from the renderer's node_modules.
COPY --from=renderer package.json yarn.lock .yarnrc.yml index.ts tsconfig.json ./Octane-Renderer/
COPY --from=renderer src ./Octane-Renderer/src
COPY --from=renderer packages ./Octane-Renderer/packages
COPY --from=renderer protocol ./Octane-Renderer/protocol

# Copy the build inputs explicitly; the source checkout may contain a .git
# directory and local node_modules that must not enter the image.
COPY --from=octane package.json yarn.lock .yarnrc.yml tsconfig.json vite.config.mjs .browserslistrc index.html postcss.config.js tailwind.config.js configuration-keys.json ./Octane/
COPY --from=octane css-utils ./Octane/css-utils
COPY --from=octane localization ./Octane/localization
COPY --from=octane public ./Octane/public
COPY --from=octane scripts ./Octane/scripts
COPY --from=octane src ./Octane/src
COPY --from=octane texts ./Octane/texts
COPY --from=octane Content-Gamedata ./Octane/Content-Gamedata

RUN --mount=type=cache,target=/root/.yarn/berry/cache \
    cd Octane-Renderer && yarn install --immutable
RUN --mount=type=cache,target=/root/.yarn/berry/cache \
    cd Octane && yarn install --immutable

# The symlink matches the layout the installer and vite.config.mjs document.
# The @octane/* aliases win over it, so the bundle always uses live sources.
RUN mkdir -p Octane/node_modules/@octane \
    && ln -s /src/Octane-Renderer Octane/node_modules/@octane/renderer \
    && cd Octane \
    && yarn build

FROM nginx:stable-alpine
RUN apk add --no-cache jq
ARG OCTANE_REPO=https://github.com/habbinho-hotel/Octane
ARG OCTANE_REVISION=unknown
ARG OCTANE_RENDERER_REPO=https://github.com/habbinho-hotel/Octane-Renderer
ARG OCTANE_RENDERER_REVISION=unknown
ARG HOTEL_REPO=https://github.com/habbinho-hotel/hotel
ARG HOTEL_REVISION=unknown
ARG IMAGE_VERSION=dev
LABEL org.opencontainers.image.title="Octane" \
      org.opencontainers.image.description="Octane client and Octane-Renderer for the Habbinho hotel" \
      org.opencontainers.image.source=$OCTANE_REPO \
      org.opencontainers.image.revision=$OCTANE_REVISION \
      org.opencontainers.image.version=$IMAGE_VERSION \
      org.opencontainers.image.licenses=GPL-3.0-only \
      io.habbinho.octane.renderer.source=$OCTANE_RENDERER_REPO \
      io.habbinho.octane.renderer.revision=$OCTANE_RENDERER_REVISION \
      io.habbinho.stack.source=$HOTEL_REPO \
      io.habbinho.stack.revision=$HOTEL_REVISION

COPY --from=build /src/Octane/dist/ /usr/share/nginx/html/
COPY --from=octane LICENSE /usr/share/nginx/html/licenses/Octane.txt
COPY --from=renderer LICENSE /usr/share/nginx/html/licenses/Octane-Renderer.txt
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY localization/pt-br.jsonc /usr/share/nginx/html/configuration/config/pt-br.jsonc
COPY --chmod=755 entrypoint.sh /docker-entrypoint.d/40-octane-config.sh
