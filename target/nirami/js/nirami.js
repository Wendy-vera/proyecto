/* ============================================================
   NIRAMI — JavaScript principal
   ============================================================ */

/* ── Utilidades globales ─────────────────────────────────── */
const $ = (sel, ctx = document) => ctx.querySelector(sel);
const $$ = (sel, ctx = document) => [...ctx.querySelectorAll(sel)];

/* ── Sidebar toggle (móvil) ──────────────────────────────── */
const sidebar  = $('.sidebar');
const burger   = $('.header__burger');
if (burger && sidebar) {
    burger.addEventListener('click', () => {
        sidebar.classList.toggle('open');
    });
    document.addEventListener('click', e => {
        if (sidebar.classList.contains('open')
            && !sidebar.contains(e.target)
            && e.target !== burger) {
            sidebar.classList.remove('open');
        }
    });
}

/* ── Toast de notificaciones ─────────────────────────────── */
function mostrarToast(mensaje, tipo = 'info', duracion = 4000) {
    let wrap = $('.notif-toast-wrap');
    if (!wrap) {
        wrap = document.createElement('div');
        wrap.className = 'notif-toast-wrap';
        document.body.appendChild(wrap);
    }
    const toast = document.createElement('div');
    toast.className = `notif-toast ${tipo}`;
    toast.textContent = mensaje;
    wrap.appendChild(toast);
    setTimeout(() => {
        toast.style.transition = 'opacity .4s';
        toast.style.opacity    = '0';
        setTimeout(() => toast.remove(), 400);
    }, duracion);
}

/* Leer parámetro ?msg= y mostrar toast al cargar */
document.addEventListener('DOMContentLoaded', () => {
    const params = new URLSearchParams(location.search);
    const msg    = params.get('msg');
    if (msg) {
        const textos = {
            ok: '✅ Operación realizada con éxito.',
            eliminado: '🗑️ Elemento eliminado correctamente.',
            logout: '👋 Sesión cerrada.',
            registro_ok: '🎉 Cuenta creada. Ya puedes iniciar sesión.',
            tiene_productos: '⚠️ No se puede eliminar: la categoría tiene productos.',
        };
        mostrarToast(textos[msg] || msg, msg === 'eliminado' || msg === 'tiene_productos' ? 'advertencia' : 'exito');
    }
    // error
    const err = params.get('error');
    if (err) mostrarToast(err, 'error');
});

/* ── Preview de imagen al seleccionar archivo ────────────── */
document.addEventListener('change', e => {
    if (e.target.type !== 'file') return;
    const preview = document.getElementById(e.target.dataset.preview);
    if (!preview) return;
    const file = e.target.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = ev => {
        preview.src = ev.target.result;
        preview.style.display = 'block';
    };
    reader.readAsDataURL(file);
});

/* ── Toggle favorito (AJAX) ──────────────────────────────── */
document.addEventListener('click', async e => {
    const btn = e.target.closest('.btn-favorito');
    if (!btn) return;
    e.preventDefault();
    const idProducto = btn.dataset.id;
    const ctx        = btn.dataset.ctx || '';
    try {
        const res  = await fetch(`${ctx}/cliente/favoritos/toggle`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: `idProducto=${idProducto}`
        });
        const data = await res.json();
        btn.classList.toggle('activo', data.favorito);
        btn.title = data.favorito ? 'Quitar de favoritos' : 'Añadir a favoritos';
        mostrarToast(data.favorito ? '❤️ Añadido a favoritos' : '🤍 Quitado de favoritos', 'info', 2500);
    } catch { mostrarToast('Error al actualizar favorito', 'error'); }
});

/* ── Marcar notificaciones como leídas ───────────────────── */
const notifBtn = $('.notif-badge');
if (notifBtn) {
    notifBtn.addEventListener('click', async () => {
        const ctx = notifBtn.dataset.ctx || '';
        try {
            await fetch(`${ctx}/notificaciones`, { method: 'POST' });
            const badge = $('.notif-badge__count');
            if (badge) badge.remove();
        } catch { /* silencioso */ }
    });
}

/* ── Confirmación antes de eliminar ──────────────────────── */
document.addEventListener('submit', e => {
    const form = e.target;
    if (form.dataset.confirm) {
        if (!confirm(form.dataset.confirm)) e.preventDefault();
    }
});

/* ── Contador de carrito en el header ────────────────────── */
function actualizarContadorCarrito(n) {
    const badge = $('.cart-badge');
    if (!badge) return;
    badge.textContent = n;
    badge.style.display = n > 0 ? 'inline-block' : 'none';
}

/* ── Selección de cantidad en detalle de producto ────────── */
const qtyInput = $('#qty-input');
const qtyMinus = $('#qty-minus');
const qtyPlus  = $('#qty-plus');
if (qtyInput && qtyMinus && qtyPlus) {
    const max = parseInt(qtyInput.max) || 999;
    qtyMinus.addEventListener('click', () => {
        const v = parseInt(qtyInput.value) || 1;
        if (v > 1) qtyInput.value = v - 1;
    });
    qtyPlus.addEventListener('click', () => {
        const v = parseInt(qtyInput.value) || 1;
        if (v < max) qtyInput.value = v + 1;
        else mostrarToast('Stock máximo disponible: ' + max, 'advertencia', 2500);
    });
}

/* ── Resaltar enlace activo en sidebar ───────────────────── */
document.addEventListener('DOMContentLoaded', () => {
    const links = $$('.sidebar__link');
    const current = location.pathname;
    links.forEach(a => {
        if (a.getAttribute('href') && current.includes(a.getAttribute('href'))) {
            a.classList.add('active');
        }
    });
});

/* ── Formatear precios en COP ────────────────────────────── */
function formatCOP(valor) {
    return new Intl.NumberFormat('es-CO', {
        style: 'currency', currency: 'COP', maximumFractionDigits: 0
    }).format(valor);
}

/* ── Exportar para uso en JSP inline ─────────────────────── */
window.nirami = { mostrarToast, actualizarContadorCarrito, formatCOP };
