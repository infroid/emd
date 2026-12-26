// EMD project plan: theme, side navigation and screenshot zoom. One place for the list of pages.
(() => {
  const PAGES = [
    ["Plan", null, [["index", "Whole plan", "grid-1x2-fill", ""], ["screens", "All screens", "phone", ""], ["compliance", "Rules and compliance", "shield-check", ""], ["sources", "Facts and sources", "link-45deg", ""]]],
    ["For patients", "purple", [["patient-app", "Patient app", "heart-pulse-fill", "1"], ["sos", "SOS and emergency", "exclamation-octagon-fill", "4"]]],
    ["For care teams", "blue", [["doctor", "Doctor workspace", "prescription2", "1"], ["lab", "Lab and imaging", "droplet-half", "2"], ["pharmacy", "Pharmacy", "capsule", "2"], ["hospital", "Hospital wards", "hospital-fill", "3"]]],
    ["For the business", "amber", [["front-desk", "Front desk", "calendar2-check-fill", "1"], ["clinic-site", "Clinic website", "globe2", "1"], ["billing", "Billing and claims", "receipt-cutoff", "1"], ["growth", "Patient growth (CRM)", "megaphone-fill", "2"], ["operations", "Operations (ERP)", "box-seam-fill", "3"], ["chain", "Chain console", "diagram-3-fill", "4"]]],
    ["Shared platform", "teal", [["core", "Core platform", "hdd-stack-fill", "0"], ["record-consent", "Record and consent", "file-earmark-lock2-fill", "0"], ["connections", "Connections", "plug-fill", "0"], ["intelligence", "Clinical intelligence", "stars", "1"]]],
  ];
  const root = document.documentElement;
  const here = document.body.dataset.page;
  const side = document.querySelector(".side");
  side.innerHTML = PAGES.map(([name, accent, list]) => `<h2>${name}</h2>` + list.map(([slug, title, icon, phase]) =>
    `<a href="${slug}.html"${accent ? ` data-accent="${accent}"` : ""}${slug === here ? ' aria-current="page"' : ""}><i class="bi bi-${icon}" aria-hidden="true"></i>${title}${phase !== "" ? `<span class="p" title="Phase ${phase}">P${phase}</span>` : ""}</a>`).join("")).join("");
  const flat = PAGES.flatMap((g) => g[2]);
  const at = flat.findIndex((p) => p[0] === here);
  const next = document.querySelector(".next");
  if (next && at >= 0) next.innerHTML = [at > 0 && ["←", flat[at - 1]], at < flat.length - 1 && ["→", flat[at + 1]]].map((x) => !x ? "<span></span>" : `<a href="${x[1][0]}.html">${x[0] === "←" ? "← " : ""}${x[1][1]}${x[0] === "→" ? " →" : ""}</a>`).join("");

  const set = (t) => { root.dataset.theme = t; const b = document.getElementById("theme"); b.innerHTML = `<i class="bi bi-${t === "dark" ? "sun-fill" : "moon-stars-fill"}" aria-hidden="true"></i>`; b.setAttribute("aria-label", t === "dark" ? "Use light theme" : "Use dark theme"); };
  set(root.dataset.theme || "light");
  document.getElementById("theme").onclick = () => { const t = root.dataset.theme === "dark" ? "light" : "dark"; set(t); try { localStorage.setItem("emd-theme", t); } catch { /* private mode */ } };
  const menu = document.getElementById("menu");
  menu.onclick = () => { const open = side.toggleAttribute("data-open"); menu.setAttribute("aria-expanded", String(open)); };
  side.addEventListener("focusout", (e) => { const to = e.relatedTarget; if (to && to !== menu && !side.contains(to) && side.hasAttribute("data-open")) menu.click(); });
  // The figures read this setting once
  matchMedia("(prefers-reduced-motion: reduce)").addEventListener("change", () => location.reload());
  document.addEventListener("keydown", (e) => { if (e.key === "Escape" && side.hasAttribute("data-open")) { menu.click(); menu.focus(); } });

  // A tap moves the figure the same way as a mouse
  document.querySelectorAll(".iso-stage").forEach((s) => s.addEventListener("pointerdown", (e) => { if (e.pointerType === "touch") s.dispatchEvent(new PointerEvent("pointermove", { clientX: e.clientX, clientY: e.clientY, pointerType: "touch", bubbles: true })); }));

  // Screenshots open larger
  const zoom = document.createElement("dialog");
  zoom.className = "zoom";
  zoom.innerHTML = '<button class="ibtn" aria-label="Close"><i class="bi bi-x-lg"></i></button><img alt=""><p></p>';
  document.body.append(zoom);
  zoom.onclick = (e) => { if (e.target === zoom || e.target.closest("button")) zoom.close(); };
  document.querySelectorAll(".shots img").forEach((img) => {
    const b = document.createElement("button");
    b.type = "button"; b.setAttribute("aria-label", `Enlarge: ${img.alt}`);
    img.loading = "lazy"; img.replaceWith(b); b.append(img);
    b.onclick = () => { const z = zoom.querySelector("img"); z.src = img.src; z.alt = img.alt; zoom.querySelector("p").textContent = img.alt; zoom.showModal(); };
  });
  // An h4 straight under an h2 is announced as level 3
  let up = 2;
  document.querySelectorAll("main h2, main h3, main h4").forEach((h) => { if (h.tagName !== "H4") up = +h.tagName[1]; else if (up === 2) h.setAttribute("aria-level", "3"); });

  // Rules in the role tables are printed, not only shown on hover
  document.querySelectorAll(".perm td>i[title]").forEach((i) => {
    i.setAttribute("role", "img"); i.setAttribute("aria-label", i.title);
    if (/^(yes|no|view|view only)$/i.test(i.title)) return;
    const s = document.createElement("small");
    s.textContent = i.title; s.setAttribute("aria-hidden", "true");
    s.style.cssText = "display:block;font-size:11px;line-height:1.25;max-width:15ch;margin:2px auto 0;color:var(--fg-3)";
    i.after(s);
  });
  document.querySelectorAll(".tbl,.ui,.dia,.shots").forEach((el) => { if (el.scrollWidth > el.clientWidth + 2) { el.tabIndex = 0; el.setAttribute("role", "region"); el.setAttribute("aria-label", el.getAttribute("aria-label") || "Scrollable content"); } });
})();
