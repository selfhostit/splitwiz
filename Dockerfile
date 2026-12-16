# The build stages run on the build machine's own platform and cross-compile,
# so images for ARM boards build as fast as the x86-64 one.

# Base images are pinned by digest; Dependabot moves the digests weekly.

# --- web app ---
FROM --platform=$BUILDPLATFORM node:26-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

# --- backend ---
FROM --platform=$BUILDPLATFORM golang:1.27-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS backend
# Build with the Go version that go.mod's toolchain line names (downloaded and checked
# against the Go checksum database), not whichever one the pinned image happens to have.
ENV GOTOOLCHAIN=auto
ARG TARGETOS TARGETARCH TARGETVARIANT
WORKDIR /src
COPY backend/go.mod backend/go.sum ./
RUN go mod download && go version
COPY backend/ ./
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -trimpath -ldflags="-s -w" -o /splitwiz .

# --- runtime ---
FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS runtime
# Take Alpine's security fixes now rather than waiting for the base image to be rebuilt.
RUN apk upgrade --no-cache \
    && apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY --from=backend /splitwiz /app/splitwiz
COPY --from=web /web/dist /app/pb_public
VOLUME /app/pb_data
EXPOSE 8090
HEALTHCHECK --interval=60s --timeout=5s CMD wget -qO- http://127.0.0.1:8090/api/health || exit 1
CMD ["/app/splitwiz", "serve", "--http=0.0.0.0:8090", "--dir=/app/pb_data", "--publicDir=/app/pb_public"]
