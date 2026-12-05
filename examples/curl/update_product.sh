#!/usr/bin/env bash
# Change Alerts and Checks – cURL example
# Usage: PRICEBELL_API_KEY=your-key bash update_product.sh
set -euo pipefail

curl -sS --fail-with-body -X PATCH "https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30" \
  -H "Authorization: Bearer ${PRICEBELL_API_KEY}" \
  -H "Content-Type: application/json" \
  --data '{"target_price": 169.99, "interval_minutes": 360}'
