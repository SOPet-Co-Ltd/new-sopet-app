import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const pkgPath = fileURLToPath(new URL('../package.json', import.meta.url));
const pkg = JSON.parse(readFileSync(pkgPath, 'utf8'));

if (!pkg.workspaces) {
  process.exit(0);
}

console.error(`Do not install dependencies from the app root.
Each app keeps its own lockfile. Install inside the app you changed:

  cd sopet-backend && yarn install
  cd sopet-storefront && yarn install
  cd sopet-admin && yarn install

Start all three with: yarn dev
`);
process.exit(1);
