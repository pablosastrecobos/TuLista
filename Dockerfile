# --- Etapa base ---
FROM elixir:1.17-alpine AS base

RUN apk add --no-cache build-base git bash curl inotify-tools

WORKDIR /app

RUN mix local.hex --force && \
    mix local.rebar --force

# --- Etapa de desarrollo ---
FROM base AS dev
ENV MIX_ENV=dev
COPY mix.exs mix.lock* ./
RUN mix deps.get
COPY . .
CMD ["mix", "phx.server"]

# --- Etapa de compilación para producción (VPS) ---
FROM base AS build
ENV MIX_ENV=prod
COPY mix.exs mix.lock ./
RUN mix deps.get --only $MIX_ENV
RUN mkdir config
COPY config/config.exs config/${MIX_ENV}.exs config/
RUN mix deps.compile

COPY priv priv
COPY lib lib
COPY assets assets

RUN mix assets.deploy
RUN mix compile
COPY config/runtime.exs config/
RUN mix release

# --- Etapa final ligera para el VPS ---
FROM alpine:3.20 AS prod
RUN apk add --no-cache libstdc++ openssl ncurses-libs

WORKDIR /app
RUN chown nobody /app

ENV MIX_ENV=prod
COPY --from=build --chown=nobody:root /app/_build/${MIX_ENV}/rel/tulista ./

USER nobody
CMD ["/app/bin/tulista", "start"]