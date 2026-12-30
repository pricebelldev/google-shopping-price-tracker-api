<p align="center">
  <a href="https://www.pricebell.dev?utm_source=github&amp;utm_medium=referral&amp;utm_campaign=google-shopping-price-tracker-api"><img src="images/banner.png" alt="Google Shopping Price Tracker API by PriceBell" width="100%"></a>
</p>

# Google Shopping Price Tracker API

[![Get API key](https://img.shields.io/badge/PriceBell-Get%20an%20API%20key-111827)](https://www.pricebell.dev/signup?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api) [![API docs](https://img.shields.io/badge/Docs-API%20reference-0EA5E9)](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

The **PriceBell Google Shopping Price Tracker API** manages a watchlist of Google Shopping products: add a product link or ID, get it checked on schedule in its country, then read, change, re-check or remove it.

- **Track a Product** — Adds a product ID or a Google Shopping link to your watchlist.
- **List Tracked Products** — Your watchlist, newest first, with each product's latest state and its recent prices (trend).
- **Get a Tracked Product** — The product's latest state and every price read of the period, oldest first.
- **Change Alerts and Checks** — Target price, drop alerts, check interval, or pause.
- **Check the Price Now** — Asks for a check right away (1 credit), at most once per 5 minutes; earlier calls return the product unchanged.
- **Stop Tracking a Product** — Removes the product and its price history.
- **Plan and Remaining Credits** — Your plan, the credits left (monthly allowance and packs), how many products you track and the credits they use per month, the credits each alert email costs, the days of history you can read, and the API and MCP requests made this month out of the plan's.

Use it for price monitoring, competitor pricing, MAP monitoring, deal apps and internal dashboards across 34 countries.

| Endpoint | Request | Cost |
|---|---|---|
| [Track a Product](#track-a-product) | `POST /products` | 1 credit per price check |
| [List Tracked Products](#list-tracked-products) | `GET /products` | No credit |
| [Get a Tracked Product](#get-a-tracked-product) | `GET /products/{id}` | No credit |
| [Change Alerts and Checks](#change-alerts-and-checks) | `PATCH /products/{id}` | No credit |
| [Check the Price Now](#check-the-price-now) | `POST /products/{id}/check` | 1 credit |
| [Stop Tracking a Product](#stop-tracking-a-product) | `DELETE /products/{id}` | No credit |
| [Plan and Remaining Credits](#plan-and-remaining-credits) | `GET /account` | No credit |

## Table of contents

- [How it works](#how-it-works)
- [Track a Product](#track-a-product)
- [List Tracked Products](#list-tracked-products)
- [Get a Tracked Product](#get-a-tracked-product)
- [Change Alerts and Checks](#change-alerts-and-checks)
- [Check the Price Now](#check-the-price-now)
- [Stop Tracking a Product](#stop-tracking-a-product)
- [Plan and Remaining Credits](#plan-and-remaining-credits)
- [Code examples in other languages](#code-examples-in-other-languages)
- [Use cases](#use-cases)
- [Why PriceBell?](#why-pricebell)
- [FAQ](#faq)
- [Official SDKs](#official-sdks)
- [Related repositories](#related-repositories)
- [Support](#support)

## How it works

1. **[Create a PriceBell account](https://www.pricebell.dev/signup?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)** and copy your API key from [your account](https://www.pricebell.dev/app?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api#api).
2. **Call `https://www.pricebell.dev/api/v1`** with the header `Authorization: Bearer YOUR_API_KEY`.
3. **Use the result** in your app, or let PriceBell email you when a price moves.

```bash
export PRICEBELL_API_KEY="your-api-key"
pip install requests        # Python
# TypeScript: Node.js 18+ (native fetch), run with `npx tsx file.ts`
```

## Track a Product

Adds a product ID or a Google Shopping link to your watchlist. A product ID alone works only for a product PriceBell already knows in that country (a search result, or one added by its link before): otherwise send its Google Shopping link. The first check runs in the background within seconds (checking is true until then): poll GET /products/{id}, or send wait: true to get the answer once it's done (up to 45 seconds). Each price check of a tracked product in one country costs 1 credit; a product checked daily uses about 30 credits a month. Each alert email costs 1 credit, whatever the plan; without enough credits, the alert isn't sent. Without credits the product is added and its first check waits. What Google Shopping answers shows on the product (last_error), never as an error here. Adding a product you already track returns it unchanged, with status 200.

`POST https://www.pricebell.dev/api/v1/products` · **1 credit per price check** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `product` | body | string | ✅ | product ID (6883422599141817139) or Google Shopping product link. A product ID alone works only for a product PriceBell already knows in that country (a search result, or one added by its link before): otherwise send its… |
| `marketplace` | body | string (`us`, `gb`, `fr`, `de`, `es`, `it`) | — | Country whose Google Shopping results are read, in its currency, e.g. us (US): us (USD), gb (GBP), fr (EUR), de (EUR), es (EUR), it (EUR), nl (EUR), be (EUR), at (EUR), ch (CHF), ie (EUR), pt (EUR), pl (PLN), se (SEK), d… |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 30 with Business, 5 with Scale, 5 with Volume, 5 with Enterprise. |
| `wait` | body | boolean | — | Answer once the first check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.pricebell.dev/api/v1/products",
    headers=HEADERS,
    json={'product': 'https://www.google.com/search?ibp=oshop&q=airpods+pro+2&prds=catalogid:6883422599141817139&gl=us&udm=28', 'target_price': 179, 'wait': True},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type TrackAProduct = {
  product_id?: string;
  google_product_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.pricebell.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "https://www.google.com/search?ibp=oshop&q=airpods+pro+2&prds=catalogid:6883422599141817139&gl=us&udm=28",
  "target_price": 179,
  "wait": true
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as TrackAProduct;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "google_product_id": "6883422599141817139",
  "marketplace": "us",
  "url": "https://www.pricebell.dev/go/6883422599141817139?m=us",
  "title": "Apple AirPods Pro 2nd Generation with MagSafe Charging Case",
  "image": "https://www.pricebell.dev/api/images/0123456789abcdef0123456789abcdef.webp",
  "brand": "Apple",
  "currency": "USD",
  "price": 199.99,
  "first_price": 249,
  "lowest_price": 189.99,
  "highest_price": 249,
  "in_stock": true,
  "stock": "12 sellers",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 179,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `google_product_id` | string | The product's Google Shopping id: the number after catalogid: in a Google Shopping link, or the id a search result was returned with |
| `marketplace` | string | Google Shopping store |
| `url` | string | Product page on Google Shopping |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by Google Shopping |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | Google Shopping's availability text |
| `coupon` | string | Always null: Google Shopping pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: Google Shopping has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## List Tracked Products

Your watchlist, newest first, with each product's latest state and its recent prices (trend). Filter with google_product_id (and marketplace) to know if a product is tracked, or with filter to get the same lists as the app's tabs.

`GET https://www.pricebell.dev/api/v1/products` · **No credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `google_product_id` | query | string | — | Only this product ID |
| `marketplace` | query | string (`us`, `gb`, `fr`, `de`, `es`, `it`) | — | Only this Google Shopping store |
| `filter` | query | string (`all`, `drops`, `target`, `out_of_stock`, `attention`, `paused`) | — | Only the products of one of the app's watchlist filters. all: Every tracked product (default). drops: Cheaper now than when the product was added. target: At or below its target price. out_of_stock: No offer at the last … |
| `page` | query | integer | — | Page number |
| `limit` | query | integer | — | Products per page |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.pricebell.dev/api/v1/products",
    headers=HEADERS,
    params={
        "filter": "drops",
        "limit": "20",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ListTrackedProducts = {
  products?: {
    product_id?: string;
    google_product_id?: string;
    marketplace?: string;
    url?: string;
    title?: string;
    image?: string;
    brand?: string;
    currency?: string;
    price?: number;
    first_price?: number;
    lowest_price?: number;
    highest_price?: number;
    in_stock?: boolean;
    stock?: string;
    coupon?: string;
    seller?: string;
    best_sellers_rank?: string;
    target_price?: number;
    alert_on_drop?: boolean;
    alerts_paused?: boolean;
    interval_minutes?: number;
    status?: string;
    pause_reason?: string;
    last_error?: string;
    found_on?: string[];
    [key: string]: unknown;
  }[];
  total?: number;
  page?: number;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "filter": "drops",
  "limit": "20",
});

const response = await fetch(`https://www.pricebell.dev/api/v1/products?${params}`, { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ListTrackedProducts;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "products": [
    {
      "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
      "google_product_id": "6883422599141817139",
      "marketplace": "us",
      "url": "https://www.pricebell.dev/go/6883422599141817139?m=us",
      "title": "Apple AirPods Pro 2nd Generation with MagSafe Charging Case",
      "image": "https://www.pricebell.dev/api/images/0123456789abcdef0123456789abcdef.webp",
      "brand": "Apple",
      "currency": "USD",
      "price": 199.99,
      "first_price": 249,
      "lowest_price": 189.99,
      "highest_price": 249,
      "in_stock": true,
      "stock": "12 sellers",
      "coupon": null,
      "seller": "example",
      "best_sellers_rank": null,
      "target_price": 179,
      "alert_on_drop": true,
      "alerts_paused": false,
      "interval_minutes": 1440,
      "status": "active",
      "pause_reason": null,
      "last_error": null,
      "found_on": []
    }
  ],
  "total": 1,
  "page": 1
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `products[]` | object[] |  |
| `products[].product_id` | string | Id of this watchlist entry |
| `products[].google_product_id` | string | The product's Google Shopping id: the number after catalogid: in a Google Shopping link, or the id a search result was returned with |
| `products[].marketplace` | string | Google Shopping store |
| `products[].url` | string | Product page on Google Shopping |
| `products[].title` | string | null until the first check |
| `products[].image` | string | Main product image |
| `products[].brand` | string | Brand shown by Google Shopping |
| `products[].currency` | string | ISO code, e.g. USD, EUR, JPY |
| `products[].price` | number | Latest price; null when there is no offer |
| `products[].first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `products[].lowest_price` | number | Lowest price seen |
| `products[].highest_price` | number | Highest price seen |
| `products[].in_stock` | boolean | null until the first check |
| `products[].stock` | string | Google Shopping's availability text |
| `products[].coupon` | string | Always null: Google Shopping pages show no coupons |
| `products[].seller` | string | Seller of the offer shown (Buy Box) |
| `products[].best_sellers_rank` | string | Always null: Google Shopping has no Best Sellers Rank |
| `products[].target_price` | number | Alert threshold |
| `products[].alert_on_drop` | boolean | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `products[].alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `products[].interval_minutes` | integer | Minutes between two checks |
| `products[].status` | string | Paused products aren't checked |
| `products[].pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `products[].last_error` | string | Why the last check didn't go through, if it didn't |

## Get a Tracked Product

The product's latest state and every price read of the period, oldest first. The history covers every read of this product ID on this marketplace, including those made before you added it, so a product added today can come with months of prices; created_at says when you added it. A price the store gave in another currency than the marketplace's isn't part of it. A history of more than 5000 points is thinned evenly, keeping its first and last point. The free plan reads the last 30 days: history_limited says when the period asked for was cut.

`GET https://www.pricebell.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `days` | query | integer | — | History period in days. The free plan reads the last 30: history_days says which period was returned. |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    params={
        "days": "30",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type GetATrackedProduct = {
  product_id?: string;
  google_product_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "days": "30",
});

const response = await fetch(`https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30?${params}`, { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as GetATrackedProduct;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "google_product_id": "6883422599141817139",
  "marketplace": "us",
  "url": "https://www.pricebell.dev/go/6883422599141817139?m=us",
  "title": "Apple AirPods Pro 2nd Generation with MagSafe Charging Case",
  "image": "https://www.pricebell.dev/api/images/0123456789abcdef0123456789abcdef.webp",
  "brand": "Apple",
  "currency": "USD",
  "price": 199.99,
  "first_price": 249,
  "lowest_price": 189.99,
  "highest_price": 249,
  "in_stock": true,
  "stock": "12 sellers",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 179,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `google_product_id` | string | The product's Google Shopping id: the number after catalogid: in a Google Shopping link, or the id a search result was returned with |
| `marketplace` | string | Google Shopping store |
| `url` | string | Product page on Google Shopping |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by Google Shopping |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | Google Shopping's availability text |
| `coupon` | string | Always null: Google Shopping pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: Google Shopping has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Change Alerts and Checks

Target price, drop alerts, check interval, or pause. Send only what changes. On the free plan, alerts (price drop, offered again, target price) email for the first 5 products added among the active ones with an alert set; the others stay tracked, without emails (alerts_paused: true), until one of those has its alert turned off or is paused. A plan or a credit pack alerts on every product. alert_on_drop and target_price can be set on any product either way.

`PATCH https://www.pricebell.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 30 with Business, 5 with Scale, 5 with Volume, 5 with Enterprise. |
| `alert_on_drop` | body | boolean | — | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `paused` | body | boolean | — | Stop checking (and charging) for now; false resumes, unless our team paused it (paused_by_team) |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.patch(
    "https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    json={'target_price': 169.99, 'interval_minutes': 360},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ChangeAlertsAndChecks = {
  product_id?: string;
  google_product_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", {
  method: "PATCH",
  headers,
  body: JSON.stringify({
  "target_price": 169.99,
  "interval_minutes": 360
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ChangeAlertsAndChecks;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "google_product_id": "6883422599141817139",
  "marketplace": "us",
  "url": "https://www.pricebell.dev/go/6883422599141817139?m=us",
  "title": "Apple AirPods Pro 2nd Generation with MagSafe Charging Case",
  "image": "https://www.pricebell.dev/api/images/0123456789abcdef0123456789abcdef.webp",
  "brand": "Apple",
  "currency": "USD",
  "price": 199.99,
  "first_price": 249,
  "lowest_price": 189.99,
  "highest_price": 249,
  "in_stock": true,
  "stock": "12 sellers",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 179,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `google_product_id` | string | The product's Google Shopping id: the number after catalogid: in a Google Shopping link, or the id a search result was returned with |
| `marketplace` | string | Google Shopping store |
| `url` | string | Product page on Google Shopping |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by Google Shopping |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | Google Shopping's availability text |
| `coupon` | string | Always null: Google Shopping pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: Google Shopping has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Check the Price Now

Asks for a check right away (1 credit), at most once per 5 minutes; earlier calls return the product unchanged. A paused product has to be resumed first. The check runs in the background; with wait=true the answer waits for it. Read last_error if it didn't go through.

`POST https://www.pricebell.dev/api/v1/products/{id}/check` · **1 credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `wait` | query | boolean | — | Answer once the check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30/check",
    headers=HEADERS,
    params={
        "wait": "true",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type CheckThePriceNow = {
  product_id?: string;
  google_product_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "wait": "true",
});

const response = await fetch(`https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30/check?${params}`, { method: "POST", headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as CheckThePriceNow;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "google_product_id": "6883422599141817139",
  "marketplace": "us",
  "url": "https://www.pricebell.dev/go/6883422599141817139?m=us",
  "title": "Apple AirPods Pro 2nd Generation with MagSafe Charging Case",
  "image": "https://www.pricebell.dev/api/images/0123456789abcdef0123456789abcdef.webp",
  "brand": "Apple",
  "currency": "USD",
  "price": 199.99,
  "first_price": 249,
  "lowest_price": 189.99,
  "highest_price": 249,
  "in_stock": true,
  "stock": "12 sellers",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 179,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `google_product_id` | string | The product's Google Shopping id: the number after catalogid: in a Google Shopping link, or the id a search result was returned with |
| `marketplace` | string | Google Shopping store |
| `url` | string | Product page on Google Shopping |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Brand shown by Google Shopping |
| `currency` | string | ISO code, e.g. USD, EUR, JPY |
| `price` | number | Latest price; null when there is no offer |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | Google Shopping's availability text |
| `coupon` | string | Always null: Google Shopping pages show no coupons |
| `seller` | string | Seller of the offer shown (Buy Box) |
| `best_sellers_rank` | string | Always null: Google Shopping has no Best Sellers Rank |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is offered again (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Stop Tracking a Product

Removes the product and its price history.

`DELETE https://www.pricebell.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.delete(
    "https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type StopTrackingAProduct = {
  deleted?: boolean;
  product_id?: string;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.pricebell.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", { method: "DELETE", headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as StopTrackingAProduct;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "deleted": true,
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30"
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `deleted` | boolean |  |
| `product_id` | string |  |

## Plan and Remaining Credits

Your plan, the credits left (monthly allowance and packs), how many products you track and the credits they use per month, the credits each alert email costs, the days of history you can read, and the API and MCP requests made this month out of the plan's. Not counted as a request. Requests are counted per calendar month (UTC) and per minute, in the space a key works in, on its owner's plan: 200 and 30 a minute on the free plan, 5,000 and 60 with credit packs, 5,000 and 60 with Starter, 50,000 and 120 with Pro, 500,000 and 300 with Business, 1,000,000 and 500 with Scale, 2,500,000 and 1000 with Volume, 5,000,000 and 2000 with Enterprise. Over MCP, each tool call is one request. Every counted answer tells the month's quota in X-RateLimit-Limit, what's left in X-RateLimit-Remaining and when it starts again in X-RateLimit-Reset (Unix seconds). Past the month's requests, the API answers 402 api_limit until the 1st, with the plan that has more; past the minute's, 429 rate_limited with Retry-After (seconds to wait) and the minute's quota in the X-RateLimit headers. A refused request isn't counted. At most 8 requests of an account run at once. GET /account (get_account), which says how many are left, isn't counted. The free plan reads the last 30 days of price history; a plan or a credit pack opens all of it.

`GET https://www.pricebell.dev/api/v1/account` · **No credit** · [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api)

### Request parameters

_No parameter._

### Python example

```python
import os

import requests

API_KEY = os.environ["PRICEBELL_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.pricebell.dev/api/v1/account",
    headers=HEADERS,
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type PlanAndRemainingCredits = {
  plan?: string;
  plan_name?: string;
  plan_offered_until?: string;
  credits?: number;
  renews_at?: string;
  credits_refill_at?: string;
  products?: number;
  product_limit?: number;
  fastest_interval_minutes?: number;
  alert_credits?: number;
  monthly_credits?: number;
  history_days?: number;
  api_requests_used?: number;
  api_requests_limit?: number;
  api_requests_reset_at?: string;
  api_requests_per_minute?: number;
  workspace?: Record<string, unknown>;
  manage_url?: string;
};

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.pricebell.dev/api/v1/account", { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as PlanAndRemainingCredits;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "plan": "basic",
  "plan_name": "Starter",
  "plan_offered_until": null,
  "credits": 588,
  "renews_at": "2026-12-01T09:12:44.000Z",
  "credits_refill_at": "2026-12-01T09:12:44.000Z",
  "products": 42,
  "product_limit": 50000,
  "fastest_interval_minutes": 60,
  "alert_credits": 1,
  "monthly_credits": 1260,
  "history_days": 730,
  "api_requests_used": 1234,
  "api_requests_limit": 5000,
  "api_requests_reset_at": "2026-12-01T00:00:00.000Z",
  "api_requests_per_minute": 60,
  "workspace": null,
  "manage_url": "https://www.pricebell.dev/app"
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `plan` | string | Plan id. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `plan_name` | string | Display name of the plan. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `plan_offered_until` | string | When the plan ends, if our team offered it: the account then goes back to the free plan unless the plan is chosen. Null on a plan paid for and on the free plan. |
| `credits` | integer | Credits left, packs included. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `renews_at` | string | Next renewal of a subscription. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `credits_refill_at` | string | When the monthly credits next come back: every 30 days on the free plan, at the renewal of a monthly plan, every month during a yearly one. Null for a free acco |
| `products` | integer | Tracked products |
| `product_limit` | integer | Products the plan allows |
| `fastest_interval_minutes` | integer | Shortest interval_minutes the account can choose now |
| `alert_credits` | integer | Credits each alert email costs this account, on top of the check: 1, whatever the plan. Without enough credits, the alert email isn't sent; nothing is charged w |
| `monthly_credits` | integer | Credits the active products use per 30 days at their intervals |
| `history_days` | integer | Days of price history the account can read: 30 on the free plan, 730 with a plan or a credit pack |
| `api_requests_used` | integer | API and MCP requests the space made this month (UTC), refused ones left out |
| `api_requests_limit` | integer | Requests the plan allows per month: 200 on the free plan, 5,000 with credit packs, 5,000 with Starter, 50,000 with Pro, 500,000 with Business, 1,000,000 with Sc |
| `api_requests_reset_at` | string | When the month's requests start again: the 1st of next month, 00:00 UTC |
| `api_requests_per_minute` | integer | Requests the plan allows per minute: past them, 429 rate_limited |
| `workspace` | object | The team workspace the key works in (its plan, credits and products are the workspace's owner's), or null in your own space: id, name, role (owner, admin, membe |
| `manage_url` | string | Where to change plan or buy a pack |

## Code examples in other languages

Ready-to-run examples live in [`examples/`](examples); each reads your key from `PRICEBELL_API_KEY`.

| Language | `track-product` | `list-products` | `get-product` | `update-product` | `check-product` | `delete-product` | `account` |
|---|---|---|---|---|---|---|---|
| cURL (Bash) | [track_product.sh](examples/curl/track_product.sh) | [list_products.sh](examples/curl/list_products.sh) | [get_product.sh](examples/curl/get_product.sh) | [update_product.sh](examples/curl/update_product.sh) | [check_product.sh](examples/curl/check_product.sh) | [delete_product.sh](examples/curl/delete_product.sh) | [account.sh](examples/curl/account.sh) |
| PHP | [track_product.php](examples/php/track_product.php) | [list_products.php](examples/php/list_products.php) | [get_product.php](examples/php/get_product.php) | [update_product.php](examples/php/update_product.php) | [check_product.php](examples/php/check_product.php) | [delete_product.php](examples/php/delete_product.php) | [account.php](examples/php/account.php) |
| C# | [TrackProduct.cs](examples/csharp/TrackProduct.cs) | [ListProducts.cs](examples/csharp/ListProducts.cs) | [GetProduct.cs](examples/csharp/GetProduct.cs) | [UpdateProduct.cs](examples/csharp/UpdateProduct.cs) | [CheckProduct.cs](examples/csharp/CheckProduct.cs) | [DeleteProduct.cs](examples/csharp/DeleteProduct.cs) | [Account.cs](examples/csharp/Account.cs) |
| Go | [track_product.go](examples/go/track_product.go) | [list_products.go](examples/go/list_products.go) | [get_product.go](examples/go/get_product.go) | [update_product.go](examples/go/update_product.go) | [check_product.go](examples/go/check_product.go) | [delete_product.go](examples/go/delete_product.go) | [account.go](examples/go/account.go) |
| Java | [TrackProductExample.java](examples/java/TrackProductExample.java) | [ListProductsExample.java](examples/java/ListProductsExample.java) | [GetProductExample.java](examples/java/GetProductExample.java) | [UpdateProductExample.java](examples/java/UpdateProductExample.java) | [CheckProductExample.java](examples/java/CheckProductExample.java) | [DeleteProductExample.java](examples/java/DeleteProductExample.java) | [AccountExample.java](examples/java/AccountExample.java) |
| Ruby | [track_product.rb](examples/ruby/track_product.rb) | [list_products.rb](examples/ruby/list_products.rb) | [get_product.rb](examples/ruby/get_product.rb) | [update_product.rb](examples/ruby/update_product.rb) | [check_product.rb](examples/ruby/check_product.rb) | [delete_product.rb](examples/ruby/delete_product.rb) | [account.rb](examples/ruby/account.rb) |
| Node.js | [track_product.mjs](examples/nodejs/track_product.mjs) | [list_products.mjs](examples/nodejs/list_products.mjs) | [get_product.mjs](examples/nodejs/get_product.mjs) | [update_product.mjs](examples/nodejs/update_product.mjs) | [check_product.mjs](examples/nodejs/check_product.mjs) | [delete_product.mjs](examples/nodejs/delete_product.mjs) | [account.mjs](examples/nodejs/account.mjs) |

## Use cases

- **Price monitoring** — Follow your own and your competitors' products on a schedule.
- **Competitor pricing** — See when the lowest Google Shopping price moves.
- **Deal apps** — List what got cheaper with `filter=drops` and show it to your users.
- **Dashboards** — Feed each product's latest state and recent prices into your tools.

## Why PriceBell?

- **A watchlist that runs on its own** — each product is checked on schedule, from every 5 minutes to every 24 hours depending on the plan.
- **34 Google Shopping countries** — from the US, the UK and the euro area to Canada, Brazil, India, Australia and the UAE, each priced in its own currency.
- **Every seller at once** — the offers of a product as sold new, cheapest first, with struck-through prices and the median price.
- **Compare countries** — track the same product in several countries and see where it's cheapest, converted at the day's reference rates.
- **Price history for any product ID** — read every price PriceBell has seen, free and without tracking the product.
- **Pay for what you check** — each price check costs 1 credit (about 30 credits a month for a product checked daily) and failed checks are refunded. Free for 5 products.
- **Copy-paste examples** — Python and TypeScript in each README, 7 more languages in `examples/`.

## FAQ

### How do I authenticate?

[Create a PriceBell account](https://www.pricebell.dev/signup?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api), copy your API key from [your account](https://www.pricebell.dev/app?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api#api) and send it as `Authorization: Bearer YOUR_API_KEY` with every request to `https://www.pricebell.dev/api/v1`. Keys start with `pb_`.

### How much does it cost?

`POST /products`: 1 credit per price check, `GET /products`: No credit, `GET /products/{id}`: No credit, `PATCH /products/{id}`: No credit, `POST /products/{id}/check`: 1 credit, `DELETE /products/{id}`: No credit, `GET /account`: No credit. PriceBell is free for 5 products; a product checked daily in one country uses about 30 credits a month, each alert email costs 1 credit and failed checks are refunded. See [PriceBell pricing](https://www.pricebell.dev/pricing?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api).

### How long does the first check take?

It runs in the background within seconds (`checking` is true until then). Poll `GET /products/{id}`, or send `wait: true` to get the answer once it's done, up to 45 seconds.

### How often can a product be checked?

`interval_minutes` accepts 5, 30, 60, 360, 720 or 1440 (daily, the default). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro or Business, 5 with Scale, Volume or Enterprise.

### Which countries are supported?

34: `us`, `gb`, `fr`, `de`, `es`, `it`, `nl`, `be`, `at`, `ch`, `ie`, `pt`, `pl`, `se`, `dk`, `no`, `fi`, `cz`, `hu`, `ro`, `gr`, `tr`, `ca`, `mx`, `br`, `ar`, `cl`, `co`, `au`, `nz`, `in`, `sg`, `ae` and `za`, each in its own currency.

### Where do I find the product ID?

It is the `catalogid` in a Google Shopping link, or the `google_product_id` returned by `GET /search`. A product ID alone works only for a product PriceBell already knows in that country: otherwise send its Google Shopping link.

### Which languages are supported?

Any language that can make an HTTP request. This README shows Python and TypeScript; the [`examples/`](examples) folder contains cURL, PHP, C#, Go, Java, Ruby and Node.js.

## Official SDKs

Use PriceBell from your own language with a typed client:

| SDK | Package | Install |
| --- | --- | --- |
| Node.js | [`@pricebell/sdk`](https://www.npmjs.com/package/@pricebell/sdk) | `npm install @pricebell/sdk` |
| Python | [`pricebell`](https://pypi.org/project/pricebell/) | `pip install pricebell` |
| Go | [`pricebell-go`](https://pkg.go.dev/github.com/pricebelldev/pricebell-go) | `go get github.com/pricebelldev/pricebell-go` |
| .NET | [`PriceBell`](https://www.nuget.org/packages/PriceBell) | `dotnet add package PriceBell` |
| Ruby | [`pricebell`](https://rubygems.org/gems/pricebell) | `gem install pricebell` |
| PHP | [`pricebell/sdk`](https://packagist.org/packages/pricebell/sdk) | `composer require pricebell/sdk` |
| Java | [`pricebell-java`](https://github.com/pricebelldev/pricebell-java) | build from source, see its README |
| CLI | [`@pricebell/cli`](https://www.npmjs.com/package/@pricebell/cli) | `npm install -g @pricebell/cli` |
| MCP server | [`@pricebell/mcp`](https://www.npmjs.com/package/@pricebell/mcp) | `npx -y @pricebell/mcp` |

## Related repositories

- [Google Shopping Price History API](https://github.com/pricebelldev/google-shopping-price-history-api)
- [Google Shopping Price Alerts API](https://github.com/pricebelldev/google-shopping-price-alerts-api)
- [Google Shopping Search API](https://github.com/pricebelldev/google-shopping-search-api)
- [Google Shopping Sellers API](https://github.com/pricebelldev/google-shopping-sellers-api)
- [Google Shopping Price Comparison API](https://github.com/pricebelldev/google-shopping-price-comparison-api)
- [All PriceBell repositories](https://github.com/pricebelldev)

## Support

- 📚 Read the [API reference](https://www.pricebell.dev/docs?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api).
- ✉️ Write to [contact@pricebell.dev](mailto:contact@pricebell.dev).
- 🔑 [Get your API key](https://www.pricebell.dev/signup?utm_source=github&utm_medium=referral&utm_campaign=google-shopping-price-tracker-api).

---

<p align="center">
  <a href="https://www.pricebell.dev?utm_source=github&amp;utm_medium=referral&amp;utm_campaign=google-shopping-price-tracker-api">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="images/logo-dark.svg">
      <img src="images/logo.svg" alt="PriceBell" height="28">
    </picture>
  </a>
  <br>
  <sub>Built by <a href="https://www.pricebell.dev?utm_source=github&amp;utm_medium=referral&amp;utm_campaign=google-shopping-price-tracker-api">PriceBell</a>. Examples are released under the MIT license.</sub>
</p>
