# Builds LobeHub's self-hosted Agent Gateway (agent-gateway-go) from the
# upstream monorepo subdirectory. The module is self-contained and buildable
# standalone (see agent-gateway-go/README.md).
ARG GATEWAY_REF=master

FROM --platform=$BUILDPLATFORM golang:1.26-alpine AS builder
RUN apk add --no-cache git
ARG GATEWAY_REF
WORKDIR /src
RUN git clone --depth 1 --branch "${GATEWAY_REF}" \
      https://github.com/lobehub/lobehub-gateway.git .
WORKDIR /src/agent-gateway-go
ARG TARGETOS TARGETARCH
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
      go build -trimpath -ldflags='-s -w' \
      -o /out/agent-gateway ./cmd/agent-gateway-go

FROM alpine:3.24
RUN adduser -D -H -u 10001 appuser
USER appuser
ENV PORT=8787
EXPOSE 8787
COPY --from=builder /out/agent-gateway /usr/local/bin/agent-gateway
ENTRYPOINT ["agent-gateway"]
