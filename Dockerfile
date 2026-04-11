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
    cp "$(swift build -c release --show-bin-path)/App" /usr/local/bin/App

# ================================
# Run
# ================================
FROM alpine:3.21

RUN apk add --no-cache libstdc++ tzdata ca-certificates

RUN addgroup -S app && adduser -S -G app app
WORKDIR /app
COPY --from=build --chown=app:app /usr/local/bin/App .

USER app:app
EXPOSE 8080

ENTRYPOINT ["./App"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "8080"]
