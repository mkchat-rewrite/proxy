# ================================
# Build
# ================================
FROM swift:6.1-noble AS build

WORKDIR /build

COPY ./Package.* ./
RUN swift package resolve \
        $([ -f ./Package.resolved ] && echo "--force-resolved-versions" || true)

COPY . .

RUN --mount=type=cache,target=/build/.build \
    swift build -c release \
        --product App \
        --static-swift-stdlib && \
    cp .build/release/App /tmp/App

# ================================
# Run
# ================================
FROM ubuntu:24.04

RUN export DEBIAN_FRONTEND=noninteractive \
    && apt-get -q update \
    && apt-get -q install -y ca-certificates tzdata \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --user-group --create-home --system --home-dir /app vapor
WORKDIR /app

COPY --from=build --chown=vapor:vapor /tmp/App .
RUN chmod +x ./App

USER vapor:vapor
EXPOSE 8080

ENTRYPOINT ["./App"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "8080"]
