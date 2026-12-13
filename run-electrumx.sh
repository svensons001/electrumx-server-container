#!/bin/sh
set -eu

IMAGE=${ELECTRUMX_IMAGE:-lukechilds/electrumx@sha256:c7e630b2ab68545a43907724d9e8b80b105c253ee9794bfa0658ada031a0d22d}
CONTAINER=${ELECTRUMX_CONTAINER_NAME:-electrumx}
NETWORK=${ELECTRUMX_DOCKER_NETWORK:-bitcoin}
RPC_AUTH_FILE=${BITCOIN_RPC_AUTH_FILE:-./rpc-auth.conf}
DATA_DIR=${ELECTRUMX_DATA_DIR:-./data}
BIND_IP=${ELECTRUMX_BIND_IP:-127.0.0.1}
RPC_BIND_IP=${ELECTRUMX_RPC_BIND_IP:-127.0.0.1}
BITCOIN_NODE_HOST=${BITCOIN_NODE_HOST:-libre-relay}
BITCOIN_RPC_PORT=${BITCOIN_RPC_PORT:-8332}

[ -r "$RPC_AUTH_FILE" ] || { echo "Unreadable Bitcoin RPC auth file: $RPC_AUTH_FILE" >&2; exit 1; }
[ -r "$DATA_DIR/electrumx.crt" ] || { echo "Missing TLS certificate: $DATA_DIR/electrumx.crt" >&2; exit 1; }
[ -r "$DATA_DIR/electrumx.key" ] || { echo "Missing TLS private key: $DATA_DIR/electrumx.key" >&2; exit 1; }
docker network inspect "$NETWORK" >/dev/null 2>&1 || { echo "Docker network does not exist: $NETWORK" >&2; exit 1; }

docker pull "$IMAGE"
mkdir -p "$DATA_DIR"

docker run -d \
  --name "$CONTAINER" \
  --restart unless-stopped \
  --network "$NETWORK" \
  --network-alias electrumx \
  --entrypoint /bin/sh \
  -e COIN=Bitcoin \
  -e NET=mainnet \
  -e DB_DIRECTORY=/data \
  -e DB_ENGINE=leveldb \
  -e 'SERVICES=tcp://0.0.0.0:50001,ssl://0.0.0.0:50002,rpc://0.0.0.0:8000' \
  -e REPORT_SERVICES= \
  -e ANON_LOGS=1 \
  -e LOG_LEVEL=info \
  -e "BITCOIN_NODE_HOST=$BITCOIN_NODE_HOST" \
  -e "BITCOIN_RPC_PORT=$BITCOIN_RPC_PORT" \
  -v "$RPC_AUTH_FILE:/relay-rpc.conf:ro" \
  -v "$DATA_DIR:/data" \
  -p "$BIND_IP:50001:50001" \
  -p "$BIND_IP:50002:50002" \
  -p "$RPC_BIND_IP:8000:8000" \
  "$IMAGE" \
  -ec 'test -r /relay-rpc.conf
rpc_user=$(awk -F= '\''$1 == "rpcuser" {print substr($0, index($0, "=") + 1); exit}'\'' /relay-rpc.conf)
rpc_password=$(awk -F= '\''$1 == "rpcpassword" {print substr($0, index($0, "=") + 1); exit}'\'' /relay-rpc.conf)
test -n "$rpc_user" -a -n "$rpc_password"
export DAEMON_URL="http://$rpc_user:$rpc_password@$BITCOIN_NODE_HOST:$BITCOIN_RPC_PORT"
exec electrumx_server'

echo "Started ElectrumX container: $CONTAINER"
