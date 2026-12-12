#!/usr/bin/env bash
# Writes the starting files into the run workspace (current directory).
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

mkdir -p src/api src/features/orders

cat > package.json <<'EOF'
{
  "name": "backoffice",
  "private": true,
  "type": "module",
  "dependencies": {
    "@tanstack/react-query": "^5.62.0",
    "react": "^19.0.0",
    "react-dom": "^19.0.0",
    "react-router": "^7.1.0"
  },
  "devDependencies": {
    "typescript": "^5.7.0",
    "vite": "^6.0.0"
  }
}
EOF

cat > src/main.tsx <<'EOF'
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { RouterProvider } from 'react-router';
import { router } from './routes';

const queryClient = new QueryClient();

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <QueryClientProvider client={queryClient}>
      <RouterProvider router={router} />
    </QueryClientProvider>
  </StrictMode>,
);
EOF

cat > src/routes.tsx <<'EOF'
import { createBrowserRouter } from 'react-router';
import { OrdersPage } from './features/orders/OrdersPage';

export const router = createBrowserRouter([{ path: '/orders', element: <OrdersPage /> }]);
EOF

cat > src/api/useOrdersQuery.ts <<'EOF'
import { useQuery } from '@tanstack/react-query';

export type Order = {
  id: string;
  customer: string;
  total: number;
  status: 'open' | 'paid' | 'refunded';
};

export function useOrdersQuery() {
  return useQuery({
    queryKey: ['orders'],
    queryFn: async (): Promise<Order[]> => {
      const response = await fetch('/api/orders');
      if (!response.ok) throw new Error(`Orders request failed: ${response.status}`);
      return response.json();
    },
  });
}
EOF

cat > src/features/orders/OrdersPage.tsx <<'EOF'
import { useOrdersQuery } from '../../api/useOrdersQuery';

export function OrdersPage() {
  const { data: orders = [], isPending, error } = useOrdersQuery();

  if (isPending) return <p>Loading orders…</p>;
  if (error) return <p role="alert">Could not load orders.</p>;

  return (
    <section>
      <h1>Orders</h1>
      <table>
        <tbody>
          {orders.map((order) => (
            <tr key={order.id}>
              <td>{order.customer}</td>
              <td>{order.total}</td>
              <td>{order.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}
EOF
