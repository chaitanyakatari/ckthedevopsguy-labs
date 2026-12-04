FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN --mount=type=cache,target=/root/.cache/go-build CGO_ENABLED=0 go build -o /hog .

FROM alpine:3.22
COPY --from=build /hog /usr/local/bin/hog
COPY bomb.sh /usr/local/bin/bomb.sh
CMD ["hog", "cpu", "2000"]
