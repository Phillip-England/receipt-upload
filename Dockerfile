FROM golang:1.24-bookworm AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=1 go build -trimpath -o /receipt-upload .

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=builder /receipt-upload /usr/local/bin/receipt-upload
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh && mkdir -p /app/data /app/config
EXPOSE 8725
CMD ["/app/start.sh"]
