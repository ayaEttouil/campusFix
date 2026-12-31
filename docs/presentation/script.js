(() => {
  const deck = document.getElementById('deck');
  const slides = Array.from(document.querySelectorAll('.slide'));
  const dotsContainer = document.getElementById('dots');
  const prevBtn = document.getElementById('prevBtn');
  const nextBtn = document.getElementById('nextBtn');
  const fullBtn = document.getElementById('fullBtn');
  const counter = document.getElementById('counter');
  const progressBar = document.getElementById('progressBar');
  const hint = document.getElementById('hint');
  const viewport = document.querySelector('.deck-viewport');
  let current = 0;
  let touchStartX = null;

  const dots = slides.map((_, index) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'dot';
    button.setAttribute('aria-label', `Aller à la slide ${index + 1}`);
    button.title = `Slide ${index + 1}`;
    button.addEventListener('click', () => go(index));
    dotsContainer.appendChild(button);
    return button;
  });

  function fitDeck() {
    const availableWidth = Math.max(320, window.innerWidth - 28);
    const availableHeight = Math.max(200, window.innerHeight - 58 - 22);
    const scale = Math.min(availableWidth / 1280, availableHeight / 720);
    deck.style.transform = `translate(-50%, -50%) scale(${Math.max(0.15, scale)})`;
  }

  function go(index, updateHash = true) {
    current = Math.max(0, Math.min(slides.length - 1, index));
    slides.forEach((slide, i) => {
      const active = i === current;
      slide.classList.toggle('active', active);
      slide.setAttribute('aria-hidden', active ? 'false' : 'true');
    });
    dots.forEach((dot, i) => {
      dot.classList.toggle('active', i === current);
      dot.setAttribute('aria-current', i === current ? 'true' : 'false');
    });
    counter.textContent = `${current + 1} / ${slides.length}`;
    progressBar.style.width = `${((current + 1) / slides.length) * 100}%`;
    prevBtn.disabled = current === 0;
    nextBtn.disabled = current === slides.length - 1;
    if (updateHash) {
      history.replaceState(null, '', `#slide-${current + 1}`);
    }
  }

  function next() { go(current + 1); hideHint(); }
  function prev() { go(current - 1); hideHint(); }

  let hintHidden = false;
  function hideHint() {
    if (hintHidden) return;
    hintHidden = true;
    hint.classList.add('hidden');
  }

  prevBtn.addEventListener('click', prev);
  nextBtn.addEventListener('click', next);

  fullBtn.addEventListener('click', async () => {
    try {
      if (!document.fullscreenElement) {
        await document.documentElement.requestFullscreen();
      } else {
        await document.exitFullscreen();
      }
    } catch (e) {
      // Plein écran non disponible (iframe, navigateur, etc.)
    }
  });

  window.addEventListener('keydown', (event) => {
    if (event.ctrlKey || event.altKey || event.metaKey) return;
    const key = event.key;
    if (['ArrowRight', 'ArrowDown', 'PageDown', ' '].includes(key)) {
      event.preventDefault();
      next();
    } else if (['ArrowLeft', 'ArrowUp', 'PageUp'].includes(key)) {
      event.preventDefault();
      prev();
    } else if (key === 'Home') {
      event.preventDefault();
      go(0);
      hideHint();
    } else if (key === 'End') {
      event.preventDefault();
      go(slides.length - 1);
      hideHint();
    } else if (key.toLowerCase() === 'f') {
      event.preventDefault();
      fullBtn.click();
    }
  });

  viewport.addEventListener('touchstart', (event) => {
    if (event.touches.length === 1) touchStartX = event.touches[0].clientX;
  }, { passive: true });
  viewport.addEventListener('touchend', (event) => {
    if (touchStartX === null || !event.changedTouches.length) return;
    const delta = event.changedTouches[0].clientX - touchStartX;
    touchStartX = null;
    if (Math.abs(delta) < 45) return;
    if (delta < 0) next(); else prev();
  }, { passive: true });

  window.addEventListener('resize', fitDeck);
  document.addEventListener('fullscreenchange', fitDeck);

  const hashMatch = window.location.hash.match(/slide-(\d+)/);
  const initial = hashMatch ? Number(hashMatch[1]) - 1 : 0;
  fitDeck();
  go(initial, false);
  window.setTimeout(hideHint, 7000);
})();
