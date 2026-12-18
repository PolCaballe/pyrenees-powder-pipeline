FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal

ARG TARGETARCH=amd64

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) ARCH="x86_64" ;; \
      arm64) ARCH="aarch64" ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/aws-emulator.rpm "https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-${ARCH}.rpm"; \
    rpm -i /tmp/aws-emulator.rpm; \
    rm -f /tmp/aws-emulator.rpm; \
    mkdir -p /home/emulator; \
    chown -R 1000:1000 /home/emulator; \
    chmod 755 /home/emulator

USER 1000

ENV HOME=/home/emulator \
    EMULATOR_BIND_ADDRESS=0.0.0.0 \
    EMULATOR_TELEMETRY=off

EXPOSE 9297

HEALTHCHECK --interval=5s --timeout=3s --start-period=15s --retries=10 \
    CMD curl -sf --cacert /home/emulator/.aws/emulator/9297/ca.pem https://127.0.0.1:9297/__admin/health || exit 1

ENTRYPOINT ["aws-emulator"]
