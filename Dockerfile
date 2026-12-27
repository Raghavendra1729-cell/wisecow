FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends cowsay fortune-mod fortunes netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd --uid 1000 --create-home cow
WORKDIR /home/cow
COPY wisecow.sh .
USER 1000

EXPOSE 4499
CMD ["bash", "wisecow.sh"]
