#!/usr/bin/env bash
# Writes the starting files into the run workspace (current directory).
set -euo pipefail
d=$PWD; while [ "$d" != / ]; do [ -d "$d/.claude-plugin" ] && { echo "scaffold: refusing to write inside $d" >&2; exit 1; }; d=$(dirname "$d"); done

mkdir -p src/components

cat > package.json <<'EOF'
{
  "name": "settings-app",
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

cat > src/components/SaveBar.tsx <<'EOF'
type SaveBarProps = {
  onSave: () => void;
  onCancel: () => void;
};

export function SaveBar({ onSave, onCancel }: SaveBarProps) {
  return (
    <div className="save-bar">
      <button type="button" className="btn btn-primary" onClick={onCancel}>
        Cancel
      </button>
      <button type="button" className="btn btn-primary" onClick={onSave}>
        Save
      </button>
    </div>
  );
}
EOF
