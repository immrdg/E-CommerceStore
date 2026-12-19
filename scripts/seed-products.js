#!/usr/bin/env node
// Usage: node scripts/seed-products.js http://<public-ip>
// Creates sample categories and products through the frontend's /api routes. Safe to re-run.
const base = (process.argv[2] || 'http://localhost').replace(/\/$/, '');

const categories = [
  { name: 'Electronics', description: 'Phones, laptops and gadgets' },
  { name: 'Clothing', description: 'Men and women apparel' },
  { name: 'Home', description: 'Furniture and kitchen items' },
  { name: 'Books', description: 'Fiction, technical and more' },
];

const products = [
  ['Electronics', 'Wireless Headphones', 'Bluetooth over-ear headphones with noise cancelling', 129.99, 'SoundMax', 50, true],
  ['Electronics', 'Smartphone X', '6.5 inch OLED display, 128GB storage', 599.0, 'Nova', 30, true],
  ['Electronics', 'Laptop Pro 14', '14 inch laptop, 16GB RAM, 512GB SSD', 1199.0, 'Nova', 15, true],
  ['Electronics', 'Smart Watch', 'Fitness tracking and notifications', 199.5, 'FitTime', 40, false],
  ['Clothing', 'Cotton T-Shirt', 'Soft 100% cotton crew neck t-shirt', 19.99, 'Basic Co', 200, false],
  ['Clothing', 'Denim Jacket', 'Classic fit denim jacket', 69.0, 'BlueLine', 60, true],
  ['Clothing', 'Running Shoes', 'Lightweight breathable running shoes', 89.9, 'StrideFit', 80, true],
  ['Home', 'Coffee Maker', '12-cup programmable coffee maker', 49.99, 'BrewPro', 45, false],
  ['Home', 'Office Chair', 'Ergonomic chair with lumbar support', 159.0, 'SitWell', 25, true],
  ['Home', 'LED Desk Lamp', 'Dimmable lamp with USB charging port', 29.95, 'Lumen', 100, false],
  ['Books', 'Learn Docker in a Month', 'Hands-on guide to containers', 34.5, 'TechPress', 70, false],
  ['Books', 'Terraform in Practice', 'Infrastructure as code on AWS', 39.0, 'TechPress', 55, true],
];

// Self-contained SVG image (no external service to fail).
function image(name) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="600" height="400"><rect width="100%" height="100%" fill="#e8eef7"/><text x="50%" y="50%" font-family="sans-serif" font-size="32" fill="#2c3e50" text-anchor="middle" dominant-baseline="middle">${name}</text></svg>`;
  return { url: 'data:image/svg+xml;utf8,' + encodeURIComponent(svg), alt: name };
}

async function call(method, path, body) {
  const r = await fetch(base + path, {
    method, headers: { 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(`${method} ${path} -> ${r.status} ${JSON.stringify(data)}`);
  return data;
}

(async () => {
  const existing = await call('GET', '/api/categories');
  const ids = {};
  for (const c of existing) ids[c.name] = c._id;
  for (const c of categories) {
    if (!ids[c.name]) ids[c.name] = (await call('POST', '/api/categories', { ...c, slug: c.name.toLowerCase() })).category?._id;
  }
  const have = await call('GET', '/api/products?limit=100');
  const byName = new Map((have.products || []).map((p) => [p.name, p]));
  let added = 0;
  for (const [cat, name, description, price, brand, stock, featured] of products) {
    const found = byName.get(name);
    if (found) {  // refresh the image on products created earlier
      await call('PUT', `/api/products/${found._id}`, { images: [image(name)] });
      continue;
    }
    const slug = name.toUpperCase().replace(/[^A-Z0-9]+/g, '-');
    await call('POST', '/api/products', {
      name, description, price, brand, featured,
      category: ids[cat],
      images: [image(name)],
      inventory: { stock, sku: `SKU-${slug}` },
      tags: [cat.toLowerCase()],
      ratings: { average: 4 + Math.round(Math.random() * 10) / 10, count: Math.floor(Math.random() * 200) },
    });
    added++;
  }
  console.log(`Seeded: ${added} new products (${products.length} total defined).`);
})().catch((e) => { console.error(e.message); process.exit(1); });
