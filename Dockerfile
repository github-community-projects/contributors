#checkov:skip=CKV_DOCKER_2
#checkov:skip=CKV_DOCKER_3
#trivy:ignore:AVD-DS-0002
FROM python:3.15.2-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e AS builder

WORKDIR /action/workspace
COPY pyproject.toml uv.lock *.py /action/workspace/
COPY --from=ghcr.io/astral-sh/uv:0.10.9@sha256:10902f58a1606787602f303954cea099626a4adb02acbac4c69920fe9d278f82 /uv /uvx /bin/

RUN apt-get -y update \
    && apt-get -y install --no-install-recommends gcc=4:14.2.0-1 libc6-dev=2.41-12+deb13u5 libffi-dev=3.4.8-2 \
    && uv sync --frozen --no-dev --no-editable \
    && rm -rf /var/lib/apt/lists/*

FROM python:3.15.2-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e
LABEL com.github.actions.name="contributors" \
    com.github.actions.description="GitHub Action that given an organization or repository, produces information about the contributors over the specified time period." \
    com.github.actions.icon="users" \
    com.github.actions.color="green" \
    maintainer="@zkoppert" \
    org.opencontainers.image.url="https://github.com/github-community-projects/contributors" \
    org.opencontainers.image.source="https://github.com/github-community-projects/contributors" \
    org.opencontainers.image.documentation="https://github.com/github-community-projects/contributors" \
    org.opencontainers.image.vendor="GitHub" \
    org.opencontainers.image.description="GitHub Action that given an organization or repository, produces information about the contributors over the specified time period."

WORKDIR /action/workspace
COPY pyproject.toml uv.lock *.py /action/workspace/

COPY --from=ghcr.io/astral-sh/uv:0.10.9@sha256:10902f58a1606787602f303954cea099626a4adb02acbac4c69920fe9d278f82 /uv /uvx /bin/
COPY --from=builder /action/workspace/.venv /action/workspace/.venv

RUN apt-get -y update \
    && apt-get -y install --no-install-recommends git=1:2.47.3-0+deb13u1 \
    && rm -rf /var/lib/apt/lists/*

# Add a simple healthcheck to satisfy container scanners
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
  CMD ["python3", "-c", "import os,sys; sys.exit(0 if os.path.exists('/action/workspace/contributors.py') else 1)"]

ENV PYTHONUNBUFFERED=1
ENV UV_LINK_MODE=copy

CMD ["/action/workspace/contributors.py"]
ENTRYPOINT ["uv", "run", "--no-dev", "--project", "/action/workspace"]
