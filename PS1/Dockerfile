FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    fortune-mod fortunes-min cowsay socat \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY wisecow.sh .
RUN chmod +x wisecow.sh
COPY LICENSE .
USER 10001:10001
EXPOSE 4499
CMD ["./wisecow.sh"]
