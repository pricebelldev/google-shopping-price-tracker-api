#!/usr/bin/env bash
# Track a Product – cURL example
# Usage: PRICEBELL_API_KEY=your-key bash track_product.sh
set -euo pipefail

curl -sS --fail-with-body -X POST "https://www.pricebell.dev/api/v1/products" \
  -H "Authorization: Bearer ${PRICEBELL_API_KEY}" \
  -H "Content-Type: application/json" \
  --data '{"product": "https://www.google.com/search?ibp=oshop&q=airpods+pro+2&prds=catalogid:6883422599141817139&gl=us&udm=28", "target_price": 179, "wait": true}'
