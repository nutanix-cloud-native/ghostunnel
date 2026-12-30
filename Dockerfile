# Dockerfile for ghostunnel/ghostunnel, useful as a basis for other images.
#
# To build this image:
#     docker build -t ghostunnel/ghostunnel .
#
# To run ghostunnel from the image (for example):
#     docker run --rm ghostunnel/ghostunnel --version

# Pin golang to 1.27.5 (index digest) so image builds do not float past the
# patched toolchain required for the NKP 2.20 critical CVE set.
FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build

# Dependencies
RUN apk add --no-cache --update gcc musl-dev libtool make git

# Copy source
COPY . /go/src/github.com/mesosphere/ghostunnel

# Build
RUN cd /go/src/github.com/mesosphere/ghostunnel && \
    GO111MODULE=on make clean ghostunnel && \
    cp ghostunnel /usr/bin/ghostunnel

# Create a multi-stage build with the binary
FROM alpine:3.24.4
LABEL org.opencontainers.image.source=https://github.com/alpinelinux/docker-alpine

# brotli-libs: Alpine 3.24 fix for CVE-2026-111497 (1.2.0-r1 -> 1.2.1-r0).
RUN apk add --no-cache --update libtool curl && \
    apk upgrade --no-cache brotli-libs
COPY --from=build /usr/bin/ghostunnel /usr/bin/ghostunnel

ENTRYPOINT ["/usr/bin/ghostunnel"]
