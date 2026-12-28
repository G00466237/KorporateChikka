(() => {
    const grid = document.getElementById("inspiration-grid");
    const savedPanel = document.getElementById("saved-inspiration-content");
    const message = document.getElementById("inspiration-message");
    let token = "";
    let items = [];
    let revision = 0;
    // Decorative feedback only. Never change the save result or layout.
    function sparkleSavedStar(button) {
        if (!button || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
        const rect = button.getBoundingClientRect();
        if (!rect.width || !rect.height || rect.bottom < 0 || rect.top > window.innerHeight) return;

        const burst = document.createElement("span");
        burst.setAttribute("aria-hidden", "true");
        Object.assign(burst.style, {
            position: "fixed",
            left: (rect.left + rect.width / 2) + "px",
            top: (rect.top + rect.height / 2) + "px",
            width: "0",
            height: "0",
            pointerEvents: "none",
            zIndex: "9999"
        });

        const particles = [
            { x: -26, y: -25, size: 15, colour: "#252525", glyph: "✦" },
            { x: 1, y: -40, size: 12, colour: "#A78A60", glyph: "✧" },
            { x: 30, y: -21, size: 16, colour: "#252525", glyph: "✦" },
            { x: 34, y: 13, size: 10, colour: "#A78A60", glyph: "✧" },
            { x: -32, y: 15, size: 12, colour: "#A78A60", glyph: "✦" }
        ];

        document.body.append(burst);
        // Cleanup is independent of the animation so interrupted bursts cannot linger.
        window.setTimeout(() => burst.remove(), 750);

        particles.forEach((particle, index) => {
            const star = document.createElement("span");
            star.textContent = particle.glyph;
            Object.assign(star.style, {
                position: "absolute",
                left: "0",
                top: "0",
                color: particle.colour,
                font: particle.size + "px/1 Georgia, serif",
                opacity: "0",
                pointerEvents: "none"
            });
            burst.append(star);
            if (typeof star.animate !== "function") return;
            star.animate([
                { transform: "translate(-50%, -50%) scale(.25)", opacity: 0 },
                { transform: "translate(" + (particle.x * .55) + "px, " + (particle.y * .55) + "px) scale(1)", opacity: 1, offset: .32 },
                { transform: "translate(" + particle.x + "px, " + particle.y + "px) scale(.5)", opacity: 0 }
            ], {
                duration: 570,
                delay: index * 20,
                easing: "cubic-bezier(.16,.65,.3,1)",
                fill: "both"
            });
        });
    }
    function render(target, list) {
        target.replaceChildren();
        if (!list.length) target.textContent = "No inspiration saved yet.";
        list.forEach(item => {
            const card = document.createElement("article");
            card.className = "inspiration-card";
            const image = document.createElement("img");
            image.src = item.image_url;
            image.alt = "Style inspiration " + item.id;
            image.loading = "lazy";
            const star = document.createElement("button");
            star.type = "button";
            star.className = "inspiration-star";
            star.dataset.inspirationId = item.id;
            star.textContent = Number(item.saved) ? "★" : "☆";
            star.setAttribute("aria-pressed", String(Boolean(Number(item.saved))));
            star.setAttribute("aria-label", Number(item.saved) ? "Remove saved inspiration" : "Save inspiration");
            card.append(image, star);
            target.append(card);
        });
    }
    async function refresh() {
        const current = ++revision;
        try {
            const response = await fetch("getInspiration.php", {cache:"no-store"});
            if (!response.ok) throw new Error();
            const data = await response.json();
            if (current !== revision) return;
            token = data.token;
            items = data.items;
            render(grid, items);
            render(savedPanel, items.filter(item => Number(item.saved)));
            document.getElementById("inspiration-saved-link").textContent = "☆ Saved inspiration (" + items.filter(item => Number(item.saved)).length + ")";
            message.textContent = "";
        } catch (error) {
            message.textContent = "Unable to load inspiration. Please try again.";
        }
    }
    document.getElementById("lookbooks-button").addEventListener("click", refresh);
    function openSaved() {
        document.getElementById("account-button").click();
        if (document.getElementById("logged-in-section").hidden) { showAccountSection("login"); return; }
        ["profile-content", "orders-content", "wishlist-content"].forEach(id => document.getElementById(id).hidden = true);
        savedPanel.hidden = false;
        refresh();
    }
    document.getElementById("saved-inspiration-button").addEventListener("click", openSaved);
    document.getElementById("inspiration-saved-link").addEventListener("click", openSaved);
    ["profile-button","orders-button","wishlist-menu-button","logout-button"].forEach(id => document.getElementById(id).addEventListener("click", () => { savedPanel.hidden = true; }));
    document.addEventListener("click", async event => {
        const button = event.target.closest(".inspiration-star");
        if (!button || button.disabled) return;
        if (document.getElementById("logged-in-section").hidden) { document.getElementById("account-button").click(); showAccountSection("login"); return; }
        const id = button.dataset.inspirationId;
        const save = button.getAttribute("aria-pressed") === "true" ? "0" : "1";
        button.disabled = true;
        try {
            const response = await fetch("saveInspiration.php", {method:"POST",body:new URLSearchParams({id,save,token})});
            const data = await response.json();
            if (data.status === "login_required") { document.getElementById("account-button").click(); showAccountSection("login"); return; }
            if (!response.ok || data.status !== "success") throw new Error();
            await refresh();

            // refresh() replaces the button, so find its newly rendered saved state.
            if (save === "1") {
                const updated = Array.from(grid.querySelectorAll(".inspiration-star"))
                    .find(star => star.dataset.inspirationId === id &&
                        star.getAttribute("aria-pressed") === "true");
                try { sparkleSavedStar(updated); }
                catch (animationError) { console.debug("Save animation unavailable."); }
            }
        } catch (error) { alert("Unable to update saved inspiration. Please try again."); }
        finally { button.disabled = false; }
    });
    new MutationObserver(() => {
        savedPanel.hidden = true;
        refresh();
    }).observe(document.getElementById("logged-in-section"), {attributes:true,attributeFilter:["hidden"]});
})();