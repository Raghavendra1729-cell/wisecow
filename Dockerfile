FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends cowsay fortune-mod fortunes netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# cowsay and fortune are installed in /usr/games
ENV PATH="/usr/games:${PATH}"

# wisecow.sh creates a pipe file in its folder, so the user must own it
RUN useradd --uid 1000 --create-home cow
WORKDIR /home/cow
COPY wisecow.sh .
USER 1000

EXPOSE 4499
CMD ["bash", "wisecow.sh"]
