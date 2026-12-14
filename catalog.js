(() => {
  const url = "__SUPABASE_URL__";
  const key = "__SUPABASE_PUBLISHABLE_KEY__";
  if (!url.startsWith("https://")) return; // Opening the source HTML uses the original static site.

  const search = $("#menu-search");
  const category = $("#menu-category");
  const results = $(".catalog-results");
  const rupiah = new Intl.NumberFormat("id-ID", {
    style: "currency", currency: "IDR", maximumFractionDigits: 0
  });
  const local = (en, id) => language === "id" ? id : en;

  function updateCafe(cafe) {
    const phone = cafe.whatsapp.replace(/\D/g, "");
    const hours = cafe.opens_at + " — " + cafe.closes_at;
    $("#cafe-address").textContent = cafe.address;
    $("#cafe-hours").textContent = hours + " WIB";
    $(".announcement span:last-child").textContent = "MEDAN · OPEN DAILY " + hours.replaceAll(" ", "");
    $("#cafe-phone").textContent = cafe.whatsapp;
    $("#cafe-instagram").textContent = "@" + cafe.instagram;
    $("#instagram .text-link").textContent = "@" + cafe.instagram + " ↗";
    $$('a[href^="https://www.instagram.com/"]').forEach(link => {
      link.href = "https://www.instagram.com/" + encodeURIComponent(cafe.instagram) + "/";
    });
    $$('a[href^="https://api.whatsapp.com/"]').forEach(link => {
      link.href = "https://api.whatsapp.com/send/?phone=" + phone;
    });
    if (/^https:\/\/app\.grab\.com\/s\/[a-zA-Z0-9]+$/.test(cafe.grab_url)) {
      $(".floating-grab").href = cafe.grab_url;
    }
    if (/^https:\/\/maps\.app\.goo\.gl\/[a-zA-Z0-9]+$/.test(cafe.maps_url)) {
      $("#cafe-address + a").href = cafe.maps_url;
    }
    const map = $(".map-frame iframe");
    const address = cafe.address.replace(/\s+/g, " ");
    const source = new URL(map.src);
    if (source.searchParams.get("q") !== address) {
      source.searchParams.set("q", address);
      map.src = source.href;
      map.title = "KAIA Coffee — " + address;
    }
  }

  function element(tag, text) {
    const node = document.createElement(tag);
    node.textContent = text;
    return node;
  }

  function menuRow(item) {
    const row = document.createElement("li");
    const title = element("span", item.name);
    const description = local(item.description_en, item.description_id);
    if (description) title.append(element("small", description));
    row.append(title);
    if (!item.available) {
      row.append(element("em", local("Sold out", "Habis")));
    } else if (item.large_price_idr) {
      row.append(element("span", "R · " + rupiah.format(item.price_idr)),
                 element("span", "L · " + rupiah.format(item.large_price_idr)));
    } else {
      row.append(element("span", rupiah.format(item.price_idr)));
    }
    return row;
  }

  function initCatalog(categories) {
    function render(keepOpen = false) {
      const query = search.value.trim().toLowerCase();
      const expanded = new Set($$("details[open]", results).map(group => group.id));
      results.replaceChildren();
      let count = 0;
      for (const group of categories) {
        if (category.value && category.value !== group.id) continue;
        const items = group.items.filter(item => item.name.toLowerCase().includes(query));
        if (!items.length) continue;
        const section = document.createElement("details");
        section.id = "category-" + group.id;
        section.open = keepOpen ? expanded.has(section.id) : Boolean(query || category.value || !count);
        const summary = element("summary", local(group.name_en, group.name_id));
        summary.append(element("small", items.length));
        const list = document.createElement("ul");
        list.append(...items.map(menuRow));
        section.append(summary, list);
        results.append(section);
        count += items.length;
      }
      $(".catalog-status").textContent = count
        ? local(count + " items · R regular, L large", count + " pilihan · R reguler, L besar")
        : local("No items found.", "Menu tidak ditemukan.");
    }

    function labels() {
      const current = category.value;
      const placeholder = local("Search menu", "Cari menu");
      search.placeholder = placeholder;
      search.setAttribute("aria-label", placeholder);
      category.setAttribute("aria-label", local("Category", "Kategori"));
      category.replaceChildren(new Option(local("All categories", "Semua kategori"), ""));
      for (const group of categories) {
        category.add(new Option(local(group.name_en, group.name_id), group.id));
      }
      category.value = current;
    }

    labels();
    render();
    search.addEventListener("input", () => render());
    category.addEventListener("change", () => render());
    langButton.addEventListener("click", () => { labels(); render(true); });
    $("#catalog").hidden = false;
    // Keep fixed shortcuts clear of menu descriptions and prices.
    const visibility = new IntersectionObserver(([entry]) => {
      $(".floating-orders").classList.toggle("reading-menu", entry.isIntersecting);
    });
    visibility.observe($("#catalog"));
  }

  async function loadCatalog() {
    const response = await fetch(url + "/rest/v1/rpc/kaia_catalog", {
      headers: { apikey: key },
      signal: AbortSignal.timeout(8000)
    });
    if (!response.ok) throw new Error("HTTP " + response.status);
    const { cafe, categories } = await response.json();
    if (cafe) updateCafe(cafe);
    initCatalog(categories);
    const photos = $(".menu-photos");
    photos.open = false;
    photos.hidden = !cafe?.show_menu_photos || !categories.length;
  }

  loadCatalog().catch(error => console.warn("Using KAIA static menu.", error.message));
})();
