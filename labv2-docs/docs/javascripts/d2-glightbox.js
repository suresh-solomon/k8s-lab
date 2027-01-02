document$.subscribe(() => {
  // Find every D2 wrapper or diagram element on the page
  const containers = document.querySelectorAll('.d2, object[data*="svg"], svg.d2-svg');

  containers.forEach((container) => {
    if (container.dataset.zoomBound) return;
    container.dataset.zoomBound = 'true';

    // Tell mkdocs-glightbox to ignore this element so its broken-image modal never fires
    container.classList.add('off-glb');
    container.querySelectorAll('img, object, svg, a').forEach((child) => {
      child.classList.add('off-glb');
    });

    // Add a clean transparent click-shield so <object> elements don't swallow mouse clicks
    container.style.position = 'relative';
    const shield = document.createElement('div');
    Object.assign(shield.style, {
      position: 'absolute',
      inset: '0',
      cursor: 'zoom-in',
      zIndex: '10'
    });
    container.appendChild(shield);

    shield.addEventListener('click', (e) => {
      e.preventDefault();
      e.stopPropagation();
      openSvgModal(container);
    });
  });

  function openSvgModal(container) {
    let scale = 1, panX = 0, panY = 0, isDragging = false, startX = 0, startY = 0;

    // 1. Grab the inner <svg> or <object>
    const innerObj = container.tagName === 'OBJECT' ? container : container.querySelector('object');
    const innerSvg = container.tagName === 'SVG' ? container : container.querySelector('svg');

    let contentEl;
    if (innerSvg) {
      contentEl = innerSvg.cloneNode(true);
    } else if (innerObj && innerObj.contentDocument?.documentElement) {
      // Extract the live SVG DOM from inside the <object>
      contentEl = document.importNode(innerObj.contentDocument.documentElement, true);
    } else if (innerObj) {
      // Fallback: clone the <object> itself with explicit dimensions
      contentEl = innerObj.cloneNode(true);
      contentEl.style.pointerEvents = 'none';
    } else {
      return;
    }

    // Force explicit dimensions so SVGs with 100% width/height don't collapse to 0x0
    Object.assign(contentEl.style, {
      width: '88vw',
      height: '84vh',
      maxWidth: '88vw',
      maxHeight: '84vh',
      background: '#ffffff',
      borderRadius: '8px',
      padding: '16px',
      boxShadow: '0 12px 40px rgba(0,0,0,0.5)',
      transformOrigin: 'center center',
      userSelect: 'none'
    });

    const overlay = document.createElement('div');
    Object.assign(overlay.style, {
      position: 'fixed', inset: '0', zIndex: '99999',
      background: 'rgba(15, 23, 42, 0.9)',
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      cursor: 'grab', overflow: 'hidden'
    });

    const controls = document.createElement('div');
    controls.innerHTML = 'Scroll to zoom &bull; Drag to pan &bull; Esc or click outside to close &nbsp; <button id="d2-close" style="background:#ef4444;color:#fff;border:none;border-radius:4px;padding:4px 10px;cursor:pointer;font-weight:bold;">✕ Close</button>';
    Object.assign(controls.style, {
      position: 'fixed', top: '16px', right: '20px', zIndex: '100000',
      background: 'rgba(30, 41, 59, 0.95)', color: '#f8fafc',
      padding: '8px 14px', borderRadius: '6px', fontSize: '13px', fontFamily: 'sans-serif'
    });

    const updateTransform = () => {
      contentEl.style.transform = `translate(${panX}px, ${panY}px) scale(${scale})`;
    };

    overlay.addEventListener('wheel', (e) => {
      e.preventDefault();
      const delta = e.deltaY < 0 ? 1.15 : 0.87;
      scale = Math.min(Math.max(0.5, scale * delta), 8);
      updateTransform();
    }, { passive: false });

    overlay.addEventListener('mousedown', (e) => {
      if (e.target.id === 'd2-close') return;
      isDragging = true;
      startX = e.clientX - panX;
      startY = e.clientY - panY;
      overlay.style.cursor = 'grabbing';
    });
    window.addEventListener('mousemove', (e) => {
      if (!isDragging) return;
      panX = e.clientX - startX;
      panY = e.clientY - startY;
      updateTransform();
    });
    window.addEventListener('mouseup', () => {
      isDragging = false;
      overlay.style.cursor = 'grab';
    });

    const close = () => overlay.remove();
    overlay.addEventListener('click', (e) => { if (e.target === overlay) close(); });
    controls.querySelector('#d2-close').addEventListener('click', close);
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); }, { once: true });

    overlay.appendChild(contentEl);
    overlay.appendChild(controls);
    document.body.appendChild(overlay);
  }
});
