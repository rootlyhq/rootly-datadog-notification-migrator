FROM node:24.24.0-alpine@sha256:0b019592717d952c939500c73f855a8441f7b6d0b9ad4b4cdcaf086c7de477c4 AS build

WORKDIR /app

COPY package.json yarn.lock .yarnrc.yml ./
RUN corepack enable && corepack install && yarn install --immutable

COPY tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN yarn build && yarn workspaces focus --all --production

FROM node:24.24.0-alpine@sha256:0b019592717d952c939500c73f855a8441f7b6d0b9ad4b4cdcaf086c7de477c4 AS runtime

ENV NODE_ENV=production

WORKDIR /app
COPY --from=build --chown=node:node /app/package.json ./
COPY --from=build --chown=node:node /app/dist ./dist
COPY --from=build --chown=node:node /app/node_modules ./node_modules

RUN mkdir /work && chown node:node /work
WORKDIR /work
USER node

ENTRYPOINT ["node", "/app/dist/cli.js"]
