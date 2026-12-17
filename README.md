# ElectrumX Server Container

A small deployment wrapper for running the Bitcoin ElectrumX server image used by this setup. This repository does **not** contain or rebuild ElectrumX itself.

## Provenance

The launcher is Sven Hotzkow's deployment wrapper, generalized from the standalone launcher in the OpenClaw Bitcoin stack. It runs the prebuilt image `lukechilds/electrumx`, pinned by default to the image digest already used by that deployment.

Source chain:

1. This repository's launcher: authored by Sven Hotzkow.
2. Container build and published image: [lukechilds/docker-electrumx](https://github.com/lukechilds/docker-electrumx) / [Docker Hub image](https://hub.docker.com/r/lukechilds/electrumx). The upstream Dockerfile clones the ElectrumX source from [spesmilo/electrumx](https://github.com/spesmilo/electrumx).
3. The upstream Docker-image repository and ElectrumX source identify their license as MIT. Their source and license notices are not copied into this repository; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The launcher and documentation here are licensed to Sven Hotzkow under the PolyForm Noncommercial License 1.0.0. The third-party image and its contents remain governed by their respective upstream terms.

## Requirements

- Docker Engine
- An existing Docker network connected to a Bitcoin-compatible node with RPC enabled
- A Bitcoin RPC auth file with `rpcuser=...` and `rpcpassword=...`
- A data directory containing `electrumx.crt` and `electrumx.key`

## Start

Create or select a Docker network shared with your Bitcoin node, then configure the launcher:

```sh
docker network create bitcoin
export ELECTRUMX_DOCKER_NETWORK=bitcoin
export BITCOIN_NODE_HOST=bitcoin-node
export BITCOIN_RPC_AUTH_FILE=/absolute/path/to/rpc-auth.conf
export ELECTRUMX_DATA_DIR=/absolute/path/to/electrumx-data
export ELECTRUMX_BIND_IP=127.0.0.1
export ELECTRUMX_RPC_BIND_IP=127.0.0.1
./run-electrumx.sh
```

The RPC auth file and data directory stay outside the repository. Do not commit credentials, TLS private keys, or ElectrumX database data. Restrict the RPC service to trusted containers. By default, the TCP, TLS, and RPC ports bind to loopback; set `ELECTRUMX_BIND_IP` to a trusted interface only when remote clients need access. Keep the ElectrumX RPC port on loopback unless there is a specific trusted consumer.

The Bitcoin node hostname and RPC port default to `libre-relay:8332` and can be overridden with `BITCOIN_NODE_HOST` and `BITCOIN_RPC_PORT`. Ensure RPC credentials are suitable for inclusion in an HTTP URL (URL-encode special characters if needed).

The image digest can be overridden with `ELECTRUMX_IMAGE`; do so only after verifying the replacement image and its provenance.

## License

This repository's original launcher and documentation are licensed under the PolyForm Noncommercial License 1.0.0; see [LICENSE](LICENSE). Upstream components retain their own attribution and licenses.
