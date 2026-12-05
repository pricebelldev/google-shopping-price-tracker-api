# Track a Product – Ruby example (stdlib only)
# Usage: PRICEBELL_API_KEY=your-key ruby track_product.rb
require "json"
require "net/http"
require "uri"

def call(method, url, body = nil)
  uri = URI(url)
  klass = { "GET" => Net::HTTP::Get, "POST" => Net::HTTP::Post, "PUT" => Net::HTTP::Put, "PATCH" => Net::HTTP::Patch, "DELETE" => Net::HTTP::Delete }[method]
  req = klass.new(uri)
  req["Authorization"] = "Bearer #{ENV.fetch("PRICEBELL_API_KEY")}"
  if body
    req["Content-Type"] = "application/json"
    req.body = body
  end
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 120) { |http| http.request(req) }
  abort "HTTP #{res.code}: #{res.body}" unless res.is_a?(Net::HTTPSuccess)
  res.body
end

response = call("POST", "https://www.pricebell.dev/api/v1/products", '{"product": "https://www.google.com/search?ibp=oshop&q=airpods+pro+2&prds=catalogid:6883422599141817139&gl=us&udm=28", "target_price": 179, "wait": true}')

puts JSON.pretty_generate(JSON.parse(response))
