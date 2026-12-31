# scripts

The automation that keeps the server running without me babysitting it.

## smart-report: daily disk health emails

After the drives on this server started disconnecting at random ([long story](../docs/case-study-psu.md)), I didn't want to find out about a disk problem by losing data. So now the server emails me about its disks every day.

How it fits together:

- **smartd** ([`smart-report/smartd.conf`](smart-report/smartd.conf)) watches all three drives all the time. It runs a short self-test every night at 2am and a long one on Saturdays at 3am on the HDDs, and it keeps an eye on temperature and on the attributes that usually show up before a disk dies (reallocated, pending and uncorrectable sectors).
- If smartd sees a problem, it runs **[`smart-report.sh`](smart-report/smart-report.sh)** right away and I get an alert email for that disk.
- On top of that, two **systemd timers** run the same script on a schedule:
  - every day at 8am: daily report
  - every Monday at 9am: weekly report

  They're `Persistent=true`, so if the server was off at 8am, the report goes out as soon as it boots.

Every report has the health status, temperature, power-on hours, the important SMART attributes, the last errors and self-tests for each HDD, plus uptime, load and disk usage of the storage pool.

The script uses the `mail` command, which sends through an SMTP account configured separately. That config has my email password, so it's not in this repo.

### Install

```bash
sudo cp smart-report/smart-report.sh /usr/local/bin/ && sudo chmod +x /usr/local/bin/smart-report.sh
sudo cp smart-report/smartd.conf /etc/smartd.conf      # change the -m address
sudo cp -r smart-report/systemd/* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now smartd smart-daily-report.timer smart-weekly-report.timer
sudo /usr/local/bin/smart-report.sh daily               # send one now to test
```

## docker-updater: the "update everything" button

My Glance dashboard has a **Docker updater** button. It calls a tiny Python API, which runs the update script in the background.

**[`docker_updater.sh`](docker-updater/docker_updater.sh)** goes through every Docker Compose project, pulls the new images and recreates only the containers that changed. A few things I added after it bit me:

- **It keeps going if one project fails**, and lists the failures at the end (exit code 1), instead of saying "update complete" no matter what.
- **Minecraft only gets its image downloaded.** It's started on demand from my [control panel](https://github.com/Gabe-AGS/minecraft-control-panel), so `docker compose up -d` here would turn it on for nothing.
- **It warns about forgotten projects.** If there's a compose project in `/opt/docker` that isn't in the list, it says so. (The first version had two paths missing the leading `/`, so Nextcloud and Copyparty were silently skipped for a while. Not anymore.)
- Every line has a timestamp, since the output goes to a log file.

**[`docker-updater-api.py`](docker-updater/docker-updater-api.py)** is the button's backend, Python standard library only:

- It needs a **secret token** in the link, so nobody else on my network can trigger it.
- A **file lock** makes sure only one update runs at a time (a second click gets a `409`).
- `/status` shows whether an update is running, plus the end of the log.

| Endpoint | What it does |
| --- | --- |
| `GET /update?token=…` | Starts the update (or `409` if one is already running) |
| `GET /status?token=…` | `running` or `idle`, plus the end of the log |

### Install

```bash
cp docker-updater/docker_updater.sh docker-updater/docker-updater-api.py ~/
sudo cp docker-updater/docker-updater-api.env.example /etc/docker-updater-api.env
sudo chmod 600 /etc/docker-updater-api.env
sudoedit /etc/docker-updater-api.env                  # set UPDATER_TOKEN (openssl rand -hex 24)
sudo cp docker-updater/docker-updater-api.service /etc/systemd/system/
sudo systemctl daemon-reload && sudo systemctl enable --now docker-updater-api
```

The Glance button is just a link to `http://<server>:8890/update?token=…`.

[← back to the homelab](../README.md)
