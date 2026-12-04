FROM golang:1.27 AS build
WORKDIR /src
COPY go.mod main.go ./
RUN go build -o /out/orders-api .

FROM scratch
COPY --from=build /out/orders-api /orders-api
EXPOSE 8080
CMD ["/orders-api"]
