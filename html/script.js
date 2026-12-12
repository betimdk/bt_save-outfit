const app = document.getElementById('app');
const storeLabelEl = document.getElementById('store-label');
const currentIdsLabel = document.getElementById('current-ids-label');
const outfitNameInput = document.getElementById('outfit-name-input');
const btnSaveOutfit = document.getElementById('btn-save-outfit');
const searchInput = document.getElementById('search-input');
const outfitCountEl = document.getElementById('outfit-count');
const outfitsListEl = document.getElementById('outfits-list');

const renameOverlay = document.getElementById('rename-overlay');
const renameInput = document.getElementById('rename-input');

let state = {
    outfits: [],
    previewingId: null,
    hasWornOutfit: false,
    searchQuery: '',
    renamingId: null
};

function postNUI(eventName, payload = {}) {
    fetch(`https://${GetParentResourceName()}/${eventName}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(payload)
    });
}

function updateCurrentHeader(c) {
    if (!c) return;
    currentIdsLabel.textContent = `Top #${c.torso_1 ?? 0} · Bukser #${c.pants_1 ?? 0} · Sko #${c.shoes_1 ?? 0}`;
}

function renderList() {
    const query = state.searchQuery.toLowerCase().trim();
    outfitCountEl.textContent = `${state.outfits.length} gemte`;

    const filtered = state.outfits.filter(item => item.name.toLowerCase().includes(query));

    if (filtered.length === 0) {
        outfitsListEl.innerHTML = `
            <div class="empty-state">
                <h3>${state.outfits.length === 0 ? 'Ingen gemte outfits endnu' : 'Ingen match fundet'}</h3>
                <p>${state.outfits.length === 0
                    ? 'Skriv et navn øverst og tryk på "Gem" for at gemme dit nuværende sæt i databasen.'
                    : 'Prøv at søge efter et andet navn.'}</p>
            </div>
        `;
        return;
    }

    outfitsListEl.innerHTML = '';

    filtered.forEach(item => {
        const c = item.clothing || {};
        const isPreviewing = state.previewingId === item.id;

        const row = document.createElement('div');
        row.className = `outfit-item ${isPreviewing ? 'previewing' : ''}`;

        row.innerHTML = `
            <div class="item-main">
                <div class="item-title-row">
                    <span class="item-title">${escapeHtml(item.name)}</span>
                    ${isPreviewing ? `<span class="preview-pill">Prøver nu</span>` : ''}
                </div>
                <div class="item-specs">
                    <span class="spec-tag">Top #${c.torso_1 ?? 0}:${c.torso_2 ?? 0}</span>
                    <span class="spec-tag">Bukser #${c.pants_1 ?? 0}:${c.pants_2 ?? 0}</span>
                    <span class="spec-tag">Sko #${c.shoes_1 ?? 0}</span>
                    ${c.bproof_1 > 0 ? `<span class="spec-tag">Vest #${c.bproof_1}</span>` : ''}
                </div>
            </div>
            <div class="item-actions">
                <button class="btn-wear">Tag på</button>
                <button class="icon-btn rename" title="Omdøb">✎</button>
                <button class="icon-btn delete" title="Slet">✕</button>
            </div>
        `;

        // Klik på selve rækken for at prøve outfittet live på 3D-karakteren
        row.addEventListener('click', (e) => {
            if (e.target.closest('button')) return;
            state.previewingId = item.id;
            state.hasWornOutfit = false;
            postNUI('previewOutfit', { clothing: c });
            renderList();
        });

        // Klik på "Tag på" for at bekræfte og beholde outfittet
        row.querySelector('.btn-wear').addEventListener('click', () => {
            state.previewingId = item.id;
            state.hasWornOutfit = true;
            postNUI('wearOutfit', { clothing: c });
            renderList();
        });

        row.querySelector('.rename').addEventListener('click', () => {
            state.renamingId = item.id;
            renameInput.value = item.name;
            renameOverlay.classList.remove('hidden');
            renameInput.focus();
        });

        row.querySelector('.delete').addEventListener('click', () => {
            postNUI('deleteOutfit', { id: item.id });
        });

        outfitsListEl.appendChild(row);
    });
}

function escapeHtml(str) {
    return String(str).replace(/&/g, '&').replace(/</g, '<').replace(/>/g, '>').replace(/"/g, '"');
}

function closeMenu() {
    const shouldRevert = state.previewingId !== null && !state.hasWornOutfit;
    app.classList.add('hidden');
    renameOverlay.classList.add('hidden');
    searchInput.value = '';
    state.searchQuery = '';
    state.previewingId = null;
    state.hasWornOutfit = false;
    postNUI('close', { revert: shouldRevert });
}

// 3D Karakter Rotation med mus & knapper
const dragZone = document.getElementById('drag-rotate-zone');
let isDragging = false;
let lastX = 0;

dragZone.addEventListener('mousedown', (e) => {
    if (e.target.closest('button')) return;
    isDragging = true;
    lastX = e.clientX;
});

window.addEventListener('mousemove', (e) => {
    if (!isDragging) return;
    const deltaX = e.clientX - lastX;
    lastX = e.clientX;
    postNUI('rotatePed', { delta: deltaX * 0.65 });
});

window.addEventListener('mouseup', () => {
    isDragging = false;
});

document.getElementById('btn-rot-left').addEventListener('click', () => postNUI('rotatePed', { delta: -25 }));
document.getElementById('btn-rot-right').addEventListener('click', () => postNUI('rotatePed', { delta: 25 }));

// Gem nyt outfit
btnSaveOutfit.addEventListener('click', () => {
    const name = outfitNameInput.value.trim();
    if (!name) {
        outfitNameInput.focus();
        return;
    }
    postNUI('saveOutfit', { name });
    outfitNameInput.value = '';
});

outfitNameInput.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') btnSaveOutfit.click();
});

searchInput.addEventListener('input', (e) => {
    state.searchQuery = e.target.value;
    renderList();
});

document.getElementById('btn-close').addEventListener('click', closeMenu);

document.getElementById('btn-rename-cancel').addEventListener('click', () => {
    renameOverlay.classList.add('hidden');
    state.renamingId = null;
});

document.getElementById('btn-rename-confirm').addEventListener('click', () => {
    const newName = renameInput.value.trim();
    if (newName && state.renamingId !== null) {
        postNUI('renameOutfit', { id: state.renamingId, name: newName });
    }
    renameOverlay.classList.add('hidden');
    state.renamingId = null;
});

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        if (!renameOverlay.classList.contains('hidden')) {
            renameOverlay.classList.add('hidden');
        } else if (!app.classList.contains('hidden')) {
            closeMenu();
        }
    }
});

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'open') {
        storeLabelEl.textContent = (data.storeLabel || 'TØJBUTIK').toUpperCase();
        state.previewingId = null;
        state.hasWornOutfit = false;
        updateCurrentHeader(data.currentData);
        app.classList.remove('hidden');
        renderList();
    } else if (data.action === 'syncOutfits') {
        state.outfits = data.outfits || [];
        if (data.currentData) updateCurrentHeader(data.currentData);
        renderList();
    } else if (data.action === 'updateCurrent') {
        updateCurrentHeader(data.currentData);
    }
});