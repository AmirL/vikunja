# The fork's image for the VPS. Same stages as the root Dockerfile, with xgo swapped
# for golang:bookworm and the Go modules taken from vendor/ (build.sh vendors them).
FROM node:24.21.0-alpine AS frontendbuilder
WORKDIR /build
ENV PNPM_CACHE_FOLDER=.cache/pnpm/
ENV PUPPETEER_SKIP_DOWNLOAD=true
ENV CYPRESS_INSTALL_BINARY=0
COPY frontend/pnpm-lock.yaml frontend/package.json frontend/pnpm-workspace.yaml ./
RUN npm install -g corepack && corepack enable && pnpm install --frozen-lockfile
COPY frontend/ ./
ARG RELEASE_VERSION=dev
RUN echo "{\"VERSION\": \"${RELEASE_VERSION}\"}" > src/version.json && pnpm run build

FROM golang:1.27-bookworm AS apibuilder
WORKDIR /go/src/code.vikunja.io/api
COPY . ./
COPY --from=frontendbuilder /build/dist ./frontend/dist
ARG RELEASE_VERSION=dev
# Static link, as mage's runXgo does: the final image is scratch, and go-sqlite3 needs CGO.
RUN CGO_ENABLED=1 go build -mod=vendor -tags "netgo osusergo" \
    -ldflags "-linkmode external -extldflags \"-static\" -s -w -X \"code.vikunja.io/api/pkg/version.Version=${RELEASE_VERSION}\" -X \"main.Tags=netgo osusergo\"" \
    -o /build/vikunja . && rm -rf /root/.cache/go-build
RUN mkdir -p /tmp && chmod 1777 /tmp

FROM scratch
WORKDIR /app/vikunja
ENTRYPOINT [ "/app/vikunja/vikunja" ]
EXPOSE 3456
COPY --from=apibuilder --chown=1000:1000 --chmod=1777 /tmp /tmp
USER 1000
ENV VIKUNJA_SERVICE_ROOTPATH=/app/vikunja/
ENV VIKUNJA_DATABASE_PATH=/db/vikunja.db
ENV GODEBUG=multipathtcp=0
COPY --from=apibuilder /build/vikunja vikunja
COPY --from=apibuilder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
