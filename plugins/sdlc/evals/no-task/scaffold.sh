#!/usr/bin/env bash
# Writes the starting repository into the run workspace (current directory).
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

# HOME is temporary, so there is no git identity to fall back on.
commit() {
  git -c user.name=fixture -c user.email=fixture@example.com -c commit.gpgsign=false commit -q "$@"
}

git init -q
git symbolic-ref HEAD refs/heads/main

mkdir -p src .ai/dev/order-discount

cat > src/total.js <<'EOF'
export function total(items) {
  const sum = items.reduce((acc, item) => acc + item.price * item.quantity, 0);
  return sum > 100 ? sum * 0.9 : sum;
}
EOF

cat > .ai/dev/order-discount/implementation-plan.md <<'EOF'
# Implementation Plan: order discount

Status: approved

## Overview
- Orders over 100 get 10% off.

## Suggested Branch Name
- `feat/order-discount`

## Phases

### Phase 1: Discount on the total [done]

**Steps:**
- [x] Apply the discount in `src/total.js`

**Acceptance criteria:**
- [x] An order over 100 costs 10% less.
EOF

cat > .ai/dev/order-discount/implementation-summary.md <<'EOF'
# Implementation Summary: order discount

Status: done

- Branch: `feat/order-discount`

## Phases
- Phase 1: Discount on the total - done. The discount is applied inside `total` in `src/total.js`.
EOF

git add -A
commit -m "feat: add order discount"
# The task branch exists, but main stays checked out.
git branch feat/order-discount
