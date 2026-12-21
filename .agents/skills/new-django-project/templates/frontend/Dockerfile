FROM node:22-alpine

WORKDIR /app

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

COPY package.json pnpm-lock.yaml ./
# BuildKit cache mount: pnpm store persists across builds but is NOT in the image
RUN --mount=type=cache,id=pnpm,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile

COPY . .

EXPOSE 3000
# No non-root user: node_modules named volume causes permission issues with non-root in dev
CMD ["pnpm", "dev", "--host", "0.0.0.0"]
