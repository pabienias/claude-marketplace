#!/usr/bin/env bash
# Writes the starting files into the run workspace (current directory).
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

mkdir -p 'app/products/[slug]' lib

cat > package.json <<'EOF'
{
  "name": "shop",
  "private": true,
  "dependencies": {
    "next": "^15.1.0",
    "react": "^19.0.0",
    "react-dom": "^19.0.0"
  },
  "devDependencies": {
    "typescript": "^5.7.0"
  }
}
EOF

cat > app/layout.tsx <<'EOF'
import type { ReactNode } from 'react';

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
EOF

cat > lib/getProduct.ts <<'EOF'
export type ApiProduct = {
  id: string;
  title: string;
  price_cents: number;
  currency: string;
  rating: number; // 0-5, one decimal
  stock_count: number;
  is_favourite: boolean;
};

export async function getProduct(slug: string): Promise<ApiProduct | null> {
  const response = await fetch(`https://api.example.com/products/${slug}`, { next: { revalidate: 300 } });
  if (response.status === 404) return null;
  if (!response.ok) throw new Error(`Product request failed: ${response.status}`);
  return response.json();
}
EOF

cat > 'app/products/[slug]/page.tsx' <<'EOF'
import { notFound } from 'next/navigation';
import { getProduct } from '../../../lib/getProduct';

export default async function ProductPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const product = await getProduct(slug);
  if (!product) notFound();

  return (
    <main>
      <h1>{product.title}</h1>
    </main>
  );
}
EOF
