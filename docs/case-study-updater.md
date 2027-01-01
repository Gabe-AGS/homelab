# The update script that skipped two services for months

[Português](case-study-updater.pt-BR.md)

I have a script that pulls new Docker images and recreates the containers, and a button on my Glance dashboard that runs it. It always said it finished fine. When I finally read it line by line, two services hadn't been updated in months.

## The bug

The old script had a list of folders to update. Almost all of them were written like `/opt/docker/immich`, but two were missing the first slash:

```bash
opt/docker/copyparty
opt/docker/nextcloud
```

Without the `/` those are relative paths, so the script looked for `opt/docker/copyparty` inside whatever folder it was started from. That folder doesn't exist, the `cd` failed, and the script didn't check for it. It printed an error nobody read and moved on to the next service. Copyparty and Nextcloud, the two that store files for other people, were the ones left behind.

## The rewrite

- **A list of project names** instead of paths. The script builds the path from one base folder (`/opt/docker`), so a typo can't turn into a relative path.
- **It stops treating errors as success.** Each project that fails to pull or start is counted, and the script ends with a list of failures and a non-zero exit code.
- **It warns about projects it doesn't know.** Anything in `/opt/docker` that isn't in the lists shows up as a warning, so a new service can't be forgotten.
- **Some projects are special.** Minecraft only gets its image pulled (`PULL_ONLY`), because restarting it would kick players. An old project I don't use is in `IGNORE`.
- **Timestamps in the log** and `docker image prune` at the end. The first run cleaned up 7.17 GB of old images.

The dashboard button now goes through a small API with a token and a lock, so two updates can't run at the same time, and there's a `/status` endpoint to see whether one is running.

## What I took from it

- "It finished" and "it worked" aren't the same. Scripts that run unattended need to report failures loudly.
- `set -e` alone wouldn't have been enough here. What matters is deciding what a failure means and making it visible.
- Reading old scripts is worth the time. This one looked fine for months.

Code: [`scripts/docker-updater/`](../scripts/docker-updater).
