# Paul Benoit's Personal Portfolio Website

Responsive personal portfolio for a DevOps Engineer and Software Developer, built with HTML, CSS, and vanilla JavaScript.

## Stack

- Static HTML/CSS/JS — no build step, no backend
- Font Awesome via CDN (SRI); Google Fonts (Raleway)
- Hosted on a DigitalOcean Droplet with Apache; DNS managed in DigitalOcean; domain registered through NameCheap

## Infrastructure (upgraded December 2026)

Migrated from the original Ubuntu 14.04/16.04 Droplet to a fresh $4/month Ubuntu 24.04 LTS Droplet with a minimal Apache static stack, HTTPS via Let's Encrypt with auto-renewal, automated security updates, UFW, and SSH key-only authentication. The old LAMP stack, MySQL, PHP milk-vote app, and diagnostic pages were retired; the site is now fully static.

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