document.addEventListener('DOMContentLoaded', function() {
    'use strict';

    const body = document.body;
    const heroBackground = document.querySelector('.hero-background');
    const bars = document.querySelectorAll('.bar');
    const navLinks = [...document.querySelectorAll('.nav-link')];
    const mainNav = document.querySelector('.main-nav');

    const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    // Footer year
    const yearEl = document.getElementById('current-year');
    if (yearEl) yearEl.textContent = new Date().getFullYear();

    // Smooth scrolling for in-page links
    mainNav.addEventListener('click', function(e) {
        const anchor = e.target.closest('a[href^="#"]');
        if (!anchor) return;
        e.preventDefault();
        const target = document.querySelector(anchor.getAttribute('href'));
        if (target) {
            target.scrollIntoView({ behavior: prefersReducedMotion ? 'auto' : 'smooth' });
        }
    });

    // Active nav links via IntersectionObserver (no per-frame layout reads)
    const sections = document.querySelectorAll('main section[id]');
    const setActiveLink = (id) => {
        navLinks.forEach((link) => {
            link.classList.toggle('active', link.getAttribute('href') === `#${id}`);
        });
    };

    const sectionObserver = new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
            if (entry.isIntersecting) setActiveLink(entry.target.id);
        });
    }, { rootMargin: '-40% 0px -55% 0px' });
    sections.forEach((section) => sectionObserver.observe(section));

    // Scroll-driven effects, batched into one animation frame
    const barHeights = [70, 100, 80, 40];
    let ticking = false;

    function onScroll() {
        const y = window.scrollY;

        if (heroBackground && !prefersReducedMotion) {
            heroBackground.style.transform = `translate3d(0, ${y * 0.4}px, 0)`;
        }

        if (y < 500) {
            const ratio = 1 - y / 500;
            bars.forEach((bar, i) => {
                bar.style.height = `${barHeights[i] * ratio}%`;
            });
        }

        scrollTopBtn.style.display = y > 300 ? 'block' : 'none';
        ticking = false;
    }

    window.addEventListener('scroll', () => {
        if (!ticking) {
            window.requestAnimationFrame(onScroll);
            ticking = true;
        }
    }, { passive: true });

    // Skill animation: observe once, then animate (disabled for reduced motion)
    const skillItems = document.querySelectorAll('.skill-list li');
    if (!prefersReducedMotion) {
        const skillObserver = new IntersectionObserver((entries, observer) => {
            entries.forEach((entry) => {
                if (!entry.isIntersecting) return;
                const item = entry.target;
                item.classList.add('animated');
                observer.unobserve(item);
            });
        }, { threshold: 0.2 });
        skillItems.forEach((item) => skillObserver.observe(item));
    } else {
        skillItems.forEach((item) => item.classList.add('animated'));
    }

    // Scroll-to-top button
    const scrollTopBtn = document.createElement('button');
    scrollTopBtn.className = 'scroll-top-btn';
    scrollTopBtn.innerHTML = '&uarr;';
    scrollTopBtn.setAttribute('aria-label', 'Scroll to top');
    scrollTopBtn.addEventListener('click', () => {
        window.scrollTo({ top: 0, behavior: prefersReducedMotion ? 'auto' : 'smooth' });
    });
    body.appendChild(scrollTopBtn);

    onScroll();
});