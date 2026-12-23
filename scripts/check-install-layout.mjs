import { existsSync, readdirSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = dirname(fileURLToPath(new URL('..', import.meta.url)));
const rootModules = join(root, 'node_modules');
const backendDir = join(root, 'sopet-backend');

const forbiddenInRoot = ['typeorm', 'next', 'graphql', '@nestjs/typeorm'];

/** @type {Set<string>} */
const allowedRootTopLevel = new Set(['.bin', '.yarn-integrity', 'turbo', '@turbo']);

function fail(message) {
  console.error(message);
  console.error('\nFix with: yarn install:apps (from the app root)');
  process.exit(1);
}

if (existsSync(rootModules)) {
  for (const name of forbiddenInRoot) {
    if (existsSync(join(rootModules, name))) {
      fail(
        `Mixed install detected: ${join(rootModules, name)} should not exist.\n` +
          'Per-app dependencies must stay inside each app folder, not the app root node_modules.',
      );
    }
  }

  const entries = readdirSync(rootModules).filter((e) => !allowedRootTopLevel.has(e));
  if (entries.length > 0) {
    fail(
      `Unexpected packages in app root node_modules: ${entries.join(', ')}\n` +
        'Expected turbo only at the app root. Run: yarn install:apps',
    );
  }
}

if (!existsSync(join(backendDir, 'package.json'))) {
  process.exit(0);
}

try {
  const backendRequire = createRequire(join(backendDir, 'package.json'));
  const typeormFromApp = backendRequire.resolve('typeorm');
  const nestTypeormEntry = backendRequire.resolve('@nestjs/typeorm');
  const typeormFromNest = createRequire(nestTypeormEntry).resolve('typeorm');

  if (typeormFromApp !== typeormFromNest) {
    fail(
      'Duplicate typeorm copies detected:\n' +
        `  sopet-backend resolves: ${typeormFromApp}\n` +
        `  @nestjs/typeorm resolves: ${typeormFromNest}\n` +
        'Nest cannot inject DataSource when these differ. Run: yarn install:apps',
    );
  }
} catch (err) {
  const message = err instanceof Error ? err.message : String(err);
  fail(`Could not verify backend typeorm layout: ${message}\nRun: yarn install:apps`);
}