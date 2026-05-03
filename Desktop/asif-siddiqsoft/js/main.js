// ===== NAVBAR SCROLL =====
const navbar = document.querySelector('.navbar');
window.addEventListener('scroll', () => {
  navbar.classList.toggle('scrolled', window.scrollY > 40);
});

// ===== HAMBURGER / MOBILE NAV =====
const hamburger = document.querySelector('.hamburger');
const mobileNav = document.querySelector('.mobile-nav');
const mobileClose = document.querySelector('.mobile-close');
hamburger?.addEventListener('click', () => mobileNav.classList.add('open'));
mobileClose?.addEventListener('click', () => mobileNav.classList.remove('open'));
mobileNav?.querySelectorAll('a').forEach(a => a.addEventListener('click', () => mobileNav.classList.remove('open')));

// ===== ACTIVE NAV LINK =====
const sections = document.querySelectorAll('section[id]');
const navLinks = document.querySelectorAll('.nav-links a');
const observer = new IntersectionObserver((entries) => {
  entries.forEach(e => {
    if (e.isIntersecting) {
      navLinks.forEach(a => a.classList.toggle('active', a.getAttribute('href') === '#' + e.target.id));
    }
  });
}, { threshold: 0.4 });
sections.forEach(s => observer.observe(s));

// ===== CHAT WIDGET =====
const chatBtn = document.querySelector('.chat-btn');
const chatPopup = document.querySelector('.chat-popup');
chatBtn?.addEventListener('click', () => chatPopup.classList.toggle('open'));
document.addEventListener('click', (e) => {
  if (!e.target.closest('.chat-widget')) chatPopup?.classList.remove('open');
});

// ===== CONTACT FORM =====
const form = document.querySelector('#contact-form');
form?.addEventListener('submit', (e) => {
  e.preventDefault();
  const btn = form.querySelector('.form-submit');
  btn.textContent = 'Sending…';
  btn.disabled = true;
  setTimeout(() => {
    form.style.display = 'none';
    document.querySelector('.form-success').style.display = 'block';
  }, 1400);
});

// ===== SCROLL ANIMATIONS =====
const animEls = document.querySelectorAll('.service-card, .why-card, .industry-card, .testi-card, .tech-item, .process-step');
const animObs = new IntersectionObserver((entries) => {
  entries.forEach((e, i) => {
    if (e.isIntersecting) {
      setTimeout(() => {
        e.target.style.opacity = '1';
        e.target.style.transform = 'translateY(0)';
      }, i * 60);
      animObs.unobserve(e.target);
    }
  });
}, { threshold: 0.1 });

animEls.forEach(el => {
  el.style.opacity = '0';
  el.style.transform = 'translateY(28px)';
  el.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
  animObs.observe(el);
});

// ===== COUNTER ANIMATION =====
const counters = document.querySelectorAll('.stat-num[data-count]');
const countObs = new IntersectionObserver((entries) => {
  entries.forEach(e => {
    if (e.isIntersecting) {
      const target = parseInt(e.target.dataset.count);
      const suffix = e.target.dataset.suffix || '';
      let current = 0;
      const step = target / 60;
      const timer = setInterval(() => {
        current = Math.min(current + step, target);
        e.target.innerHTML = Math.floor(current) + suffix + (e.target.dataset.plus ? '<span>+</span>' : '');
        if (current >= target) clearInterval(timer);
      }, 20);
      countObs.unobserve(e.target);
    }
  });
}, { threshold: 0.5 });
counters.forEach(c => countObs.observe(c));

// ===== SMOOTH SCROLL FOR ANCHOR LINKS =====
document.querySelectorAll('a[href^="#"]').forEach(a => {
  a.addEventListener('click', (e) => {
    const target = document.querySelector(a.getAttribute('href'));
    if (target) {
      e.preventDefault();
      target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });
});

// ===== NEWSLETTER FORM =====
document.querySelector('.newsletter-form')?.addEventListener('submit', (e) => {
  e.preventDefault();
  e.target.innerHTML = '<p style="color:var(--accent2);font-weight:600">✓ Subscribed! Thank you.</p>';
});
