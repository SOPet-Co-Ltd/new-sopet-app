# new-sopet-app

Turbo runner at the app root. Starts **backend**, **storefront**, and **admin** in parallel. Each app is its own git repo on `main`; this repo does not pin their commits.

## First-time clone

```bash
git clone https://github.com/SOPet-Co-Ltd/new-sopet-app.git
cd new-sopet-app
sh scripts/setup.sh
```

`setup.sh` registers `.githooks` and clones or updates the three apps to `origin/main`.

## App remotes

| Folder             | Remote                                                     |
| ------------------ | ---------------------------------------------------------- |
| `sopet-backend`    | `https://github.com/SOPet-Co-Ltd/new-sopet-backend.git`    |
| `sopet-storefront` | `https://github.com/SOPet-Co-Ltd/new-sopet-storefront.git` |
| `sopet-admin`      | `https://github.com/SOPet-Co-Ltd/new-sopet-admin.git`      |

## Commands

| Command           | Purpose                                                  |
| ----------------- | -------------------------------------------------------- |
| `yarn repos:sync` | Clone missing apps or fast-forward each to `origin/main` |
| `yarn repos:pull` | `git pull` this repo, then sync all three apps           |
| `yarn dev`        | Run all three dev servers (after apps are present)       |

After `git pull` at the root, if new root commits were merged, the `post-merge` hook runs `repos:sync`. If the root was already up to date, run `yarn repos:sync` yourself to refresh the apps.

## Dependencies

- Node.js 22+, Yarn 1.22+
- Install **turbo** at this root only once (before `workspaces` blocks `yarn install` at root, use the committed lockfile flow documented in `scripts/guard-root-install.mjs`)

Install dependencies **inside each app** you work on:

```bash
cd sopet-backend && yarn install
cd sopet-storefront && yarn install
cd sopet-admin && yarn install
```

Do not run `yarn install` at the app root (guard script blocks it to keep per-app lockfiles).

## Ports

| App             | URL                           |
| --------------- | ----------------------------- |
| Storefront      | http://localhost:3000         |
| Admin           | http://localhost:3001         |
| Backend GraphQL | http://localhost:3002/graphql |
