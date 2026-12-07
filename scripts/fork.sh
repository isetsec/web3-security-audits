#!/bin/bash
CHAIN=${1:-eth}; PORT=${2:-8545}
case "$CHAIN" in
  eth)  RPC=$RPC_ETH ;;
  arb)  RPC=$RPC_ARB ;;
  op)   RPC=$RPC_OP ;;
  base) RPC=$RPC_BASE ;;
  poly) RPC=$RPC_POLY ;;
  *) echo "eth|arb|op|base|poly"; exit 1 ;;
esac
BLOCK=${3:-$(cast block-number --rpc-url "$RPC")}
echo "[*] fork $CHAIN @ $BLOCK -> localhost:$PORT"
anvil --fork-url "$RPC" --fork-block-number "$BLOCK" --port "$PORT" \
  --cache-path ~/hunt/cache --no-mining
