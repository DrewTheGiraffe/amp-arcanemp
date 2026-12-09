# syntax=docker/dockerfile:1

ARG ARCANEMP_VERSION=0.0.0
ARG AMP_BASE_TAG=debian

FROM ghcr.io/arcane-mp/arcanemp-server:${ARCANEMP_VERSION} AS arcanemp

FROM cubecoders/ampbase:${AMP_BASE_TAG}

ARG ARCANEMP_VERSION

LABEL org.opencontainers.image.title="AMP ArcaneMP Server" \
      org.opencontainers.image.description="ArcaneMP dedicated server runtime packaged for CubeCoders AMP" \
      org.opencontainers.image.source="https://github.com/DrewTheGiraffe/amp-arcanemp" \
      org.opencontainers.image.version="${ARCANEMP_VERSION}"

# Copy only the version-matched runtime. The libnode soname changes between
# ArcaneMP releases, so intentionally discover it rather than hard-coding it.
COPY --from=arcanemp /opt/arcanemp/ArcaneMPServer \
                      /opt/arcanemp/crashpad_handler \
                      /opt/arcanemp/libnode.so.* \
                      /opt/arcanemp/
COPY arcanemp-amp-launcher /usr/local/bin/arcanemp-amp-launcher
COPY ampstart-arcanemp.sh /ampstart.d/50-arcanemp.sh

ENV LD_LIBRARY_PATH=/opt/arcanemp

RUN set -eux; \
    chmod 0555 /opt/arcanemp/ArcaneMPServer \
               /opt/arcanemp/crashpad_handler \
               /usr/local/bin/arcanemp-amp-launcher \
               /ampstart.d/50-arcanemp.sh; \
    test "$(find /opt/arcanemp -maxdepth 1 -type f -name 'libnode.so.*' | wc -l)" -eq 1; \
    LD_LIBRARY_PATH=/opt/arcanemp ldd /opt/arcanemp/ArcaneMPServer > /tmp/arcanemp-ldd.txt; \
    cat /tmp/arcanemp-ldd.txt; \
    ! grep -q "not found" /tmp/arcanemp-ldd.txt; \
    rm /tmp/arcanemp-ldd.txt

# cubecoders/ampbase supplies /ampstart.sh and its tini entrypoint. Do not
# replace them: ADS uses that entrypoint to start and supervise the AMP instance.
