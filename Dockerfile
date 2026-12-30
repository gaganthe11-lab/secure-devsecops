FROM node:24-alpine

RUN apk upgrade --no-cache

RUN rm -rf /usr/local/lib/node_modules/npm \
    /usr/local/bin/npm \
    /usr/local/bin/npx

WORKDIR /app

COPY --chown=node:node app.js .

EXPOSE 3000

USER node


CMD ["node", "app.js"]
