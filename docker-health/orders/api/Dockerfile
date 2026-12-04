FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN --mount=type=cache,target=/root/.cache/go-build CGO_ENABLED=0 go build -o /api .

FROM alpine:3.22
COPY --from=build /api /usr/local/bin/api
HEALTHCHECK --interval=2s --timeout=2s --retries=2 CMD ["api", "-check"]
ENTRYPOINT ["api"]
