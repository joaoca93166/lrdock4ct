FROM hexpm/elixir:1.14.5-erlang-25.3.2.20-debian-bullseye-20250407-slim AS build

ARG http_proxy
ARG https_proxy
ARG HTTP_PROXY
ARG HTTPS_PROXY

ENV http_proxy=$http_proxy
ENV https_proxy=$https_proxy
ENV HTTP_PROXY=$HTTP_PROXY
ENV HTTPS_PROXY=$HTTPS_PROXY

RUN apt-get update && apt-get install -y \
    nodejs \
    npm \
    build-essential \
    git \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV MIX_ENV=prod

RUN pip3 install --no-cache-dir lark sqlalchemy psycopg2-binary

# Dependências Elixir
COPY mix.exs mix.lock ./
COPY config config
RUN mix local.hex --force && mix local.rebar --force
RUN mix deps.get --only prod && mix deps.compile

# Código e assets
COPY lib lib
COPY priv priv
COPY assets assets

RUN cd assets && npm install
# Compila a app
RUN mix compile

# Build dos assets
RUN mix assets.deploy


# Gera release
RUN mix release

# ==============================

# App stage
FROM debian:bullseye-slim AS app

RUN apt-get update && apt-get install -y \
    openssl \
    libncurses5 \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Instalar deps Python também no runtime
RUN pip3 install --no-cache-dir lark sqlalchemy psycopg2-binary

WORKDIR /app
COPY --from=build /app/_build/prod/rel/lrdock4ct ./

ENV MIX_ENV=prod \
    HOME=/app \
    LANG=C.UTF-8 \
    PORT=50781

CMD ["/app/bin/lrdock4ct", "start"]