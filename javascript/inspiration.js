(() => {
    const grid = document.getElementById("inspiration-grid");
    const savedPanel = document.getElementById("saved-inspiration-content");
    const message = document.getElementById("inspiration-message");
    let token = "";
    let items = [];
    let revision = 0;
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
        } catch (error) { alert("Unable to update saved inspiration. Please try again."); }
        finally { button.disabled = false; }
    });
    new MutationObserver(() => {
        savedPanel.hidden = true;
        refresh();
    }).observe(document.getElementById("logged-in-section"), {attributes:true,attributeFilter:["hidden"]});
})();
