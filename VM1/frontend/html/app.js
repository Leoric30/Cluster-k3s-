const $ = (sel) => document.querySelector(sel);

async function getJSON(url, opts = {}) {
  const res = await fetch(url, { cache: "no-store", ...opts });
  if (!res.ok) {
    const cuerpo = await res.text();
    throw new Error(`${res.status} ${res.statusText} ${cuerpo.slice(0, 120)}`);
  }
  return res.status === 204 ? null : res.json();
}

function pintar(dl, datos, ok = true) {
  dl.replaceChildren();
  dl.closest(".card").classList.toggle("error", !ok);
  for (const [k, v] of Object.entries(datos)) {
    const dt = document.createElement("dt");
    const dd = document.createElement("dd");
    dt.textContent = k;
    dd.textContent = v ?? "—";
    dl.append(dt, dd);
  }
}

async function cargarInfo() {
  try {
    const f = await getJSON("/frontend-info");
    pintar($("#front"), { pod: f.pod, nodo: f.nodo, "IP pod": f.ip, versión: f.version });
  } catch (e) {
    pintar($("#front"), { error: e.message }, false);
  }

  try {
    const b = await getJSON("/api/info");
    pintar($("#back"), { pod: b.pod, nodo: b.nodo, "IP pod": b.ip, versión: b.version });
    const db = b.db;
    pintar(
      $("#db"),
      db.ok
        ? { host: db.host, "IP servidor": db.ip_servidor, versión: db.version, notas: db.notas }
        : { error: db.error },
      db.ok
    );
  } catch (e) {
    pintar($("#back"), { error: e.message }, false);
    pintar($("#db"), { estado: "sin datos (backend no disponible)" }, false);
  }
}

async function cargarNotas() {
  const ul = $("#notas");
  try {
    const notas = await getJSON("/api/notas");
    ul.replaceChildren();
    for (const n of notas) {
      const li = document.createElement("li");
      const texto = document.createElement("span");
      texto.textContent = n.texto;
      const meta = document.createElement("small");
      meta.textContent = `#${n.id} · ${n.creada_por} · ${new Date(n.creada_en).toLocaleString()}`;
      const borrar = document.createElement("button");
      borrar.textContent = "✕";
      borrar.title = "Borrar";
      borrar.onclick = async () => {
        await getJSON(`/api/notas/${n.id}`, { method: "DELETE" });
        refrescar();
      };
      li.append(texto, meta, borrar);
      ul.append(li);
    }
    if (!notas.length) ul.innerHTML = "<li><em>Sin notas</em></li>";
  } catch (e) {
    ul.innerHTML = "";
    const li = document.createElement("li");
    li.className = "error";
    li.textContent = `No se pudieron cargar: ${e.message}`;
    ul.append(li);
  }
}

async function probarBalanceo() {
  const conteo = {};
  const peticiones = Array.from({ length: 20 }, () =>
    getJSON("/api/health").then((r) => { conteo[r.pod] = (conteo[r.pod] || 0) + 1; }).catch(() => {
      conteo["(error)"] = (conteo["(error)"] || 0) + 1;
    })
  );
  await Promise.all(peticiones);
  const ul = $("#balanceo");
  ul.replaceChildren();
  for (const [pod, n] of Object.entries(conteo).sort()) {
    const li = document.createElement("li");
    li.style.setProperty("--pct", `${(n / 20) * 100}%`);
    li.textContent = `${pod}: ${n}`;
    ul.append(li);
  }
}

function refrescar() {
  cargarInfo();
  cargarNotas();
}

$("#form-nota").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  const texto = $("#texto").value.trim();
  if (!texto) return;
  try {
    await getJSON("/api/notas", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ texto }),
    });
    $("#texto").value = "";
    refrescar();
  } catch (e) {
    alert(`Error al guardar: ${e.message}`);
  }
});
$("#btn-refrescar").addEventListener("click", refrescar);
$("#btn-balanceo").addEventListener("click", probarBalanceo);

refrescar();
