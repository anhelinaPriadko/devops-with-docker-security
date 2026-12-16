FROM docker:cli

WORKDIR /app

RUN command -v git || apk add --no-cache git

COPY builder.sh ./

RUN chmod +x ./builder.sh

ENTRYPOINT ["./builder.sh"]
