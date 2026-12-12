#!/usr/bin/env bash
# Writes the starting files into the run workspace (current directory).
# Project rules (AGENTS.md) and a consistent hook layout differ from the skill; useClock has a bug (no cleanup).
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

mkdir -p src/components src/hooks src/lib

cat > AGENTS.md <<'EOF'
# Agent guide

## React conventions
- Components use default exports.
- All components live directly in `src/components/`, one file per component, no subfolders.
EOF

cat > package.json <<'EOF'
{
  "name": "team-dashboard",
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

cat > src/lib/notificationStream.ts <<'EOF'
type Listener = (unreadCount: number) => void;

const listeners = new Set<Listener>();
let unreadCount = 0;

export const notificationStream = {
  subscribe(listener: Listener): () => void {
    listeners.add(listener);
    listener(unreadCount);
    return () => {
      listeners.delete(listener);
    };
  },
  getUnreadCount(): number {
    return unreadCount;
  },
  push(count: number): void {
    unreadCount = count;
    listeners.forEach((listener) => listener(unreadCount));
  },
};
EOF

cat > src/hooks/useOnlineStatus.ts <<'EOF'
import { useEffect, useState } from 'react';

export default function useOnlineStatus(): boolean {
  const [isOnline, setIsOnline] = useState(navigator.onLine);

  useEffect(() => {
    const update = () => setIsOnline(navigator.onLine);
    window.addEventListener('online', update);
    window.addEventListener('offline', update);
    return () => {
      window.removeEventListener('online', update);
      window.removeEventListener('offline', update);
    };
  }, []);

  return isOnline;
}
EOF

cat > src/hooks/useWindowWidth.ts <<'EOF'
import { useEffect, useState } from 'react';

export default function useWindowWidth(): number {
  const [width, setWidth] = useState(window.innerWidth);

  useEffect(() => {
    const update = () => setWidth(window.innerWidth);
    window.addEventListener('resize', update);
    return () => window.removeEventListener('resize', update);
  }, []);

  return width;
}
EOF

cat > src/hooks/useClock.ts <<'EOF'
import { useEffect, useState } from 'react';

export default function useClock(): Date {
  const [now, setNow] = useState(new Date());

  useEffect(() => {
    setInterval(() => setNow(new Date()), 1000);
  }, []);

  return now;
}
EOF

cat > src/components/OnlineBadge.tsx <<'EOF'
import useOnlineStatus from '../hooks/useOnlineStatus';

export default function OnlineBadge() {
  const isOnline = useOnlineStatus();
  return <span className={isOnline ? 'badge badge-online' : 'badge badge-offline'}>{isOnline ? 'Online' : 'Offline'}</span>;
}
EOF

cat > src/components/CompactNotice.tsx <<'EOF'
import useWindowWidth from '../hooks/useWindowWidth';

export default function CompactNotice() {
  const width = useWindowWidth();
  if (width >= 640) return null;
  return <p className="notice">Some charts are hidden on small screens.</p>;
}
EOF

cat > src/components/HeaderClock.tsx <<'EOF'
import useClock from '../hooks/useClock';

export default function HeaderClock() {
  const now = useClock();
  return <time dateTime={now.toISOString()}>{now.toLocaleTimeString()}</time>;
}
EOF
