const statusElement = document.getElementById("status");
const appsGridElement = document.getElementById("apps-grid");
const appsCountElement = document.getElementById("apps-count");
const cardTemplate = document.getElementById("app-card-template");
const currentBaseUrl = new URL(document.baseURI);

async function loadConfig() {
  const response = await fetch("./config.json", { cache: "no-store" });

  if (!response.ok) {
    throw new Error(`Impossibile leggere config.json (${response.status})`);
  }

  return response.json();
}

function validateApps(config) {
  if (!config || !Array.isArray(config.apps)) {
    throw new Error("config.json deve contenere un array 'apps'.");
  }

  return config.apps.map((app, index) => {
    if (!app.name || !app.url || !app.description) {
      throw new Error(
        `Voce apps[${index}] non valida: servono name, url e description.`,
      );
    }

    return app;
  });
}

function getBasePort() {
  const fallbackPort =
    window.location.port ||
    (window.location.protocol === "https:" ? "443" : "80");
  const portNumber = Number.parseInt(fallbackPort, 10);

  if (Number.isNaN(portNumber)) {
    throw new Error("Porta corrente non valida.");
  }

  return Math.floor(portNumber / 100) * 100;
}

function resolveAppUrl(url) {
  const withHost = url.replaceAll("{{HOST}}", window.location.hostname);
  const withResolvedPort = withHost.replace(/\{\{PORT\}\}(\d+)/g, (_, suffix) => {
    const resolvedPort = getBasePort() + Number.parseInt(suffix, 10);
    return String(resolvedPort);
  });

  return new URL(withResolvedPort, currentBaseUrl).href;
}

function renderApps(apps) {
  const fragment = document.createDocumentFragment();

  apps.forEach((app) => {
    const card = cardTemplate.content.firstElementChild.cloneNode(true);
    const resolvedUrl = resolveAppUrl(app.url);

    card.querySelector(".app-name").textContent = app.name;
    card.querySelector(".app-description").textContent = app.description;
    card.querySelector(".app-url").textContent = resolvedUrl;

    const link = card.querySelector(".app-link");
    link.href = resolvedUrl;
    link.setAttribute("aria-label", `Apri ${app.name}`);

    fragment.appendChild(card);
  });

  appsGridElement.replaceChildren(fragment);
  appsGridElement.hidden = false;
  statusElement.hidden = true;
  appsCountElement.textContent = `${apps.length} applicazioni disponibili`;
}

function renderError(message) {
  statusElement.textContent = message;
  statusElement.classList.add("error");
  statusElement.hidden = false;
  appsGridElement.hidden = true;
  appsCountElement.textContent = "Configurazione non disponibile";
}

async function init() {
  try {
    const config = await loadConfig();
    const apps = validateApps(config);

    if (apps.length === 0) {
      statusElement.textContent = "Nessuna applicazione configurata.";
      appsCountElement.textContent = "0 applicazioni disponibili";
      return;
    }

    renderApps(apps);
  } catch (error) {
    renderError(error instanceof Error ? error.message : "Errore inatteso.");
  }
}

init();
