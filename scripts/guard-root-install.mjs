import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const pkgPath = fileURLToPath(new URL('../package.json', import.meta.url));
const pkg = JSON.parse(readFileSync(pkgPath, 'utf8'));

if (!pkg.workspaces) {
  process.exit(0);
}

console.error(`Do not run yarn install at the app root while workspaces are enabled.
Each app keeps its own lockfile. Install dependencies with:

  yarn install:apps

That script installs sopet-backend, sopet-storefront, sopet-admin (and admin MCP) without hoisting app packages into the root node_modules.

Start all three dev servers with: yarn dev
`);
process.exit(1);