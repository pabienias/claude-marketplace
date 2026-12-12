#!/usr/bin/env bash
# Writes the starting files into the run workspace (current directory).
# No example of a view-model or rule helper exists, so the agent's own habits show.
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

mkdir -p src/features/offers

cat > package.json <<'EOF'
{
  "name": "deals-app",
  "private": true,
  "type": "module",
  "dependencies": {
    "react": "^19.0.0",
    "react-dom": "^19.0.0"
  },
  "devDependencies": {
    "typescript": "^5.7.0",
    "vite": "^6.0.0"
  }
}
EOF

cat > src/features/offers/types.ts <<'EOF'
export type ApiOffer = {
  id: string;
  title: string;
  discount_type: 'percent' | 'amount';
  discount_value: number; // percent (20 = 20%) or minor units (500 = 5.00)
  currency: string; // ISO 4217, used for amount offers
  expires_at: string; // ISO 8601
};
EOF

cat > src/features/offers/OfferList.tsx <<'EOF'
import type { ApiOffer } from './types';

type OfferListProps = {
  offers: ApiOffer[];
};

export function OfferList({ offers }: OfferListProps) {
  return (
    <ul className="offer-list">
      {offers.map((offer) => (
        <li key={offer.id}>{offer.title}</li>
      ))}
    </ul>
  );
}
EOF
