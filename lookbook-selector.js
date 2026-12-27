/* KorporateChikka: optional lookbook selector.
   Uses the outfit cards already fetched by the existing shop.js. */
(() => {
    'use strict';

    function initialise() {
        const grid = document.getElementById('lookbooks-grid');
        const intro = document.querySelector('#lookbooks-section .inspiration-intro');
        if (!grid || !intro || document.getElementById('kc-look-selector')) return;

        let selector;
        let active = 2;

        function make(tag, className, content) {
            const element = document.createElement(tag);
            if (className) element.className = className;
            if (content !== undefined) element.textContent = content;
            return element;
        }

        function button(className, label, content) {
            const element = make('button', className, content);
            element.type = 'button';
            element.setAttribute('aria-label', label);
            return element;
        }

        function build() {
            if (selector) selector.remove();
            const cards = [...grid.querySelectorAll('.lookbook-card')]
                .map(card => {
                    const image = card.querySelector('.lookbook-image img');
                    const title = card.querySelector('.lookbook-information h2, .lookbook-information h3, h2, h3');
                    if (!image || !title) return null;
                    const src = image.getAttribute('src') || image.currentSrc;
                    if (!src || !title.textContent.trim()) return null;
                    return { card, src, title: title.textContent.trim() };
                })
                .filter(Boolean);

            if (!cards.length) return;

            // Editorial photographs are decorative, not catalogue product records.
            // Product details and shoppable outfits still come from the fetched cards.
            const editorial = [
                { title: 'The Next Chapter', file: 'chapter.jpg', related: 'The Next Chapter' },
                { title: 'First Impressions', file: 'impressions.jpg', related: 'First Impressions' },
                { title: 'Quiet Authority', file: 'authority.jpg', related: 'Quiet Authority' },
                { title: 'The Chocolate Edit', file: 'chocolate.jpg' },
                { title: 'The Soft Statement', file: 'statement.jpg' },
                { title: 'The Modern Muse', file: 'modern-muse.jpg' },
                { title: 'Clean Lines', file: 'clean-lines.jpg' },
                { title: 'Off-Duty Chic', file: 'off-duty.jpg' }
            ];
            const looks = editorial.map(item => {
                const match = item.related && cards.find(card =>
                    card.title.toLowerCase() === item.related.toLowerCase()
                );
                return {
                    title: match ? match.title : item.title,
                    src: 'images/selector/' + item.file,
                    card: match ? match.card : null
                };
            });
            active = Math.min(active, looks.length - 1);

            selector = make('section', 'kc-look-selector');
            selector.id = 'kc-look-selector';
            selector.setAttribute('aria-label', 'Explore curated looks');

            const stage = make('div', 'kc-look-stage');
            const title = make('h2', 'kc-look-title');
            title.setAttribute('aria-live', 'polite');
            const count = make('span', 'kc-look-count');
            const previous = button('kc-look-arrow', 'Previous look', '‹');
            const next = button('kc-look-arrow', 'Next look', '›');
            const explore = button('kc-look-explore', 'Explore selected look', 'Explore the look ↗');
            const details = make('div', 'kc-look-details');
            details.append(title, count);
            const controls = make('div', 'kc-look-controls');
            controls.append(previous, details, next);
            previous.hidden = next.hidden = looks.length < 2;

            const slides = looks.map((look, index) => {
                const slide = button('kc-look-slide', 'Select ' + look.title);
                const image = make('img');
                image.src = look.src;
                image.alt = '';
                image.decoding = 'async';
                slide.append(image);
                slide.addEventListener('click', () => select(index));
                stage.append(slide);
                return slide;
            });

            function select(index) {
                const prior = active;
                active = (index + looks.length) % looks.length;
                slides.forEach((slide, i) => {
                    const forward = (i - active + looks.length) % looks.length;
                    const offset = forward > looks.length / 2 ? forward - looks.length : forward;
                    const selected = i === active;
                    const oldForward = (i - prior + looks.length) % looks.length;
                    const oldOffset = oldForward > looks.length / 2 ? oldForward - looks.length : oldForward;
                    slide.classList.toggle('kc-look-wrap', Math.abs(offset - oldOffset) > 2);
                    const distance = Math.abs(offset);
                    const visible = distance <= 2;
                    slide.style.setProperty('--kc-look-shift', (-50 + offset * 84) + '%');
                    slide.style.setProperty('--kc-look-scale', distance === 0 ? '1' : distance === 1 ? '.82' : '.64');
                    slide.style.setProperty('--kc-look-opacity', distance === 0 ? '1' : distance === 1 ? '.86' : '.68');
                    slide.style.zIndex = String(3 - Math.min(distance, 2));
                    slide.classList.toggle('kc-look-outer', distance === 2);
                    slide.setAttribute('aria-pressed', String(selected));
                    slide.classList.toggle('kc-look-offstage', !visible);
                    slide.tabIndex = visible ? 0 : -1;
                    if (visible) slide.removeAttribute('aria-hidden');
                    else slide.setAttribute('aria-hidden', 'true');
                });
                title.textContent = looks[active].title;
                count.textContent = String(active + 1).padStart(2, '0') + ' / ' + String(looks.length).padStart(2, '0');
                const selectedLook = looks[active];
                explore.textContent = selectedLook.card
                    ? 'Shop similar pieces ↗'
                    : 'Explore inspiration ↗';
                explore.setAttribute('aria-label', selectedLook.card
                    ? 'Shop similar pieces for ' + selectedLook.title
                    : 'Explore the inspiration board');
            }

            previous.addEventListener('click', () => select(active - 1));
            next.addEventListener('click', () => select(active + 1));
            explore.addEventListener('click', () => {
                const destination = looks[active].card ||
                    document.querySelector('#lookbooks-section .inspiration-toolbar') || intro;
                const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
                destination.setAttribute('tabindex', '-1');
                destination.focus({ preventScroll: true });
                destination.scrollIntoView({ behavior: reduced ? 'instant' : 'smooth', block: 'start' });
            });

            selector.addEventListener('keydown', event => {
                if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
                event.preventDefault();
                const wasSlide = event.target.classList.contains('kc-look-slide');
                select(active + (event.key === 'ArrowRight' ? 1 : -1));
                if (wasSlide) slides[active].focus({ preventScroll: true });
            });

            selector.append(stage, controls, explore);
            select(active);
            intro.before(selector);
        }

        // The existing lookbook Fetch replaces the grid contents asynchronously.
        // Observe only the grid's direct children, not user selections or the account.
        new MutationObserver(build).observe(grid, { childList: true });
        build();
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initialise, { once: true });
    } else {
        initialise();
    }
})();
