// Track a Product – Node.js example (Node 18+, ES module)
// Usage: PRICEBELL_API_KEY=your-key node track_product.mjs

const headers = { Authorization: `Bearer ${process.env.PRICEBELL_API_KEY}`, "Content-Type": "application/json" };

const response = await fetch("https://www.pricebell.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "https://www.google.com/search?ibp=oshop&q=airpods+pro+2&prds=catalogid:6883422599141817139&gl=us&udm=28",
  "target_price": 179,
  "wait": true
}),
});
if (!response.ok) {
  console.error(`HTTP ${response.status}: ${await response.text()}`);
  process.exit(1);
}

console.log(JSON.stringify(await response.json(), null, 2));
