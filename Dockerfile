FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends libx11-6 libxext6 libxrender1 libxi6 libxcursor1 libxinerama1 libxrandr2 libxfixes3 libxss1 libasound2 libpulse0 libudev1 ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY build/server/ /app/
RUN chmod +x /app/SURVIVAL_KING.x86_64
EXPOSE 2456/udp
ENTRYPOINT ["/app/SURVIVAL_KING.x86_64", "--headless", "--", "--server"]
