# Sending a newsletter from a home server without getting blocked

[Português](case-study-listmonk-proton.pt-BR.md)

Miracolo Transportes needed to send prospecting emails to companies. I set up [listmonk](https://listmonk.app) on the server and learned most of the rules of email sending by breaking them.

## The setup

- listmonk + Postgres in Docker, bound to `127.0.0.1`.
- The admin panel is only reachable over Tailscale. The Cloudflare Tunnel publishes only the public paths (`/subscription`, `/link`, `/campaign`, `/webhooks`, `/public`), so the admin login is never on the internet.
- Mail goes out through the company's Proton Mail account over SMTP (`smtp.protonmail.ch:587`, STARTTLS, with a Proton SMTP token). A home connection can't send mail directly: port 25 is blocked and home IPs land in spam.

My first choice was Amazon SES. The account was denied production access, so I dropped that idea instead of trying to work around it.

## What broke and why

| What happened | Cause | Fix |
| --- | --- | --- |
| Public signup form returned 500 | listmonk started before Postgres was ready | Health check on the database and `depends_on: condition: service_healthy` |
| `553 Sender address rejected` | The From address wasn't an address of that Proton account | From set to exactly the Proton address |
| `450 too much mail` | Proton blocks bursts | Concurrency 1, message rate 1, batch size 2, sliding window of 2 per hour |
| Sliding window of 1 per hour got stuck | Too strict for listmonk's batching | 2 per hour |
| A campaign was marked finished after a reboot | Batch size 1000: the batch in progress was lost | Small batches, and pausing campaigns before rebooting |
| Lots of bounces | About half of the old contact list was dead | Verifying addresses before importing, blocklisting every bounce, pausing at 3 or more bounces in a day |

## What I took from it

- Sending email is mostly about reputation. Slow, clean sending beats fast sending that gets the domain flagged.
- Read the exact SMTP error. 553 and 450 mean completely different things.
- Long-running jobs and server reboots don't mix. Pause first.
- Respect unsubscribes and the provider's limits. They exist for good reasons.
