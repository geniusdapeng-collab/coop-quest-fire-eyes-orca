FROM node:20-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:20-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production HOST=0.0.0.0
RUN apt-get update \
  && apt-get install -y --no-install-recommends python3 python3-pip \
  && rm -rf /var/lib/apt/lists/*
COPY scripts/requirements-audio.txt scripts/requirements-audio.txt
RUN pip install --break-system-packages -r scripts/requirements-audio.txt
COPY --from=build /app/dist ./dist
COPY package.json ./
EXPOSE 4300
CMD ["node", "dist/boot.js"]
