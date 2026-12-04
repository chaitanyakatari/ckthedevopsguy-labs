FROM golang:1.27 AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /out/orders-api .

FROM alpine:3.22
COPY --from=build /out/orders-api /usr/local/bin/orders-api
