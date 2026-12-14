# Paul Benoit's Personal Portfolio Website

A Personal handbuilt website I built at the beginning of my career. As AI is now used for everyday tasks, I have used multiple AI tools for security fixes and modernizations.
Read the notes below for how it all works!

## Stack

- Static HTML/CSS/JS — no build step, no backend
- Font Awesome via CDN (SRI); Google Fonts (Raleway)
- Hosted on a DigitalOcean Droplet with Apache; DNS managed in DigitalOcean; domain registered through NameCheap

## Infrastructure (upgraded December 2026)

Migrated from the original Ubuntu 14.04/16.04 Droplet to a fresh $4/month Ubuntu 24.04 LTS Droplet with a minimal Apache static stack, HTTPS via Let's Encrypt with auto-renewal, automated security updates, UFW, and SSH key-only authentication. The old LAMP stack, MySQL, PHP milk-vote app, and diagnostic pages were retired; the site is now fully static.

## HTTPS

Let's Encrypt certificate managed by Certbot for both `paulbenoit36.me` and `www.paulbenoit36.me`. Certbot's Apache plugin handles both domain validation and Apache configuration. The HTTP virtual host redirects to HTTPS; the HTTPS virtual host uses the certificate files under `/etc/letsencrypt/live/paulbenoit36.me/`.

`certbot.timer` runs renewal checks automatically and renews when the certificate is near expiry. No manual renewal step is needed.

Check certificate status and the renewal timer:

```bash
sudo certbot certificates
systemctl list-timers certbot.timer
sudo certbot renew --dry-run
```

## Structure

```
index.html          # Portfolio page
css/styles.css      # Styles
js/page.js          # Scroll behavior and animations
img/                 # Current profile/hero images only
files/resume1.pdf    # Downloadable resume
```

## Local Development

Open `index.html` directly, or serve the directory:

```bash
python3 -m http.server 8000
```

## Deployment

Deploy the repository contents (excluding `.git`) to the Apache document root.

## Maintenance

- Content/structure: `index.html`
- Styling: `css/styles.css`
- Behavior: `js/page.js`
