FROM hexpm/elixir:1.14.5-erlang-25.3.2.20-debian-bullseye-20250407-slim AS build

RUN apt-get update && apt-get install -y \
    curl gnupg && \
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs build-essential git && \
    node -v && npm -v && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV MIX_ENV=prod

# Dependências Elixir
COPY mix.exs mix.lock ./ 
COPY config config
RUN mix local.hex --force && \
    mix local.rebar --force && \
    mix deps.get --only prod && \
    mix deps.compile

# Código e assets
COPY lib lib
COPY priv priv
COPY assets assets

# Build dos assets e digest
RUN npm install --prefix ./assets && \
    npm run deploy --prefix ./assets && \
    mix phx.digest

# Compila e gera release
RUN mix compile && \
    mix release

# ==============================

FROM debian:bullseye-slim AS app

RUN apt-get update && apt-get install -y \
    openssl libncurses5 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /app/_build/prod/rel/lrdock4ct ./

ENV MIX_ENV=prod \
    HOME=/app \
    LANG=C.UTF-8

CMD ["/app/bin/lrdock4ct", "start"]