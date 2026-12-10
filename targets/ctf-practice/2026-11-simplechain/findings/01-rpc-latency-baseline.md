# 01 - testnet explorer rpc infrastructure denial of service (DNS failure)

**severity:** P1 (Critical Infrastructure)
**status:** Confirmed
**date:** 24 November 2026

## summary
the official SimpleChain Testnet Explorer and its associated RPC endpoint (`https://test.explorer.simplechain.com/rpc`) are completely unreachable due to a DNS resolution failure. however, the root domain (`simplechain.com`) resolves successfully, indicating an isolated infrastructure Denial of Service (DoS) vector on the explorer subdomains. this prevents users and automated systems from verifying on-chain state.

## environment
- **network:** SimpleChain Testnet
- **endpoint:** `https://test.explorer.simplechain.com/rpc`
- **tool:** `curl`, `nslookup`
- **dns resolver:** Cloudflare (`1.1.1.1`)
- **location:** Batam, Indonesia

## steps to reproduce
1. attempt to resolve the testnet explorer subdomain:

~~~bash
nslookup test.explorer.simplechain.com 1.1.1.1
~~~
