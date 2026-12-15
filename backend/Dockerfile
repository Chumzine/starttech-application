# Build stage
FROM golang:1.27.5-alpine3.25 AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -o /app/server ./cmd/api

# Runtime stage
FROM alpine:3.25

WORKDIR /app

RUN apk update && apk upgrade --no-cache \
    && apk add --no-cache ca-certificates \
    && rm -rf /var/cache/apk/*

COPY --from=builder /app/server ./server

EXPOSE 8080

CMD ["./server"]
