import { CONFIG_KEY, DEFAULT_API_BASE_URL } from "../../lib/config";
import type { QueueState, TrackerConfig } from "../../lib/types";

const apiUrl = document.querySelector<HTMLInputElement>("#api-url")!;
const apiKey = document.querySelector<HTMLInputElement>("#api-key")!;
const trackingToggle = document.querySelector<HTMLButtonElement>("#tracking-toggle")!;
const trackingBadge = document.querySelector<HTMLDivElement>("#tracking-badge")!;
const sentCount = document.querySelector<HTMLElement>("#sent-count")!;
const queueCount = document.querySelector<HTMLElement>("#queue-count")!;
const droppedCount = document.querySelector<HTMLElement>("#dropped-count")!;
const localClock = document.querySelector<HTMLTimeElement>("#local-clock")!;
const status = document.querySelector<HTMLDivElement>("#status")!;

function show(message: string, isError = false): void {
  status.textContent = message;
  status.classList.toggle("error", isError);
}

function updateLocalClock(): void {
  localClock.textContent = new Intl.DateTimeFormat(undefined, {
    hour: "numeric",
    minute: "2-digit",
    timeZoneName: "short",
  }).format(new Date());
}

function renderStatus(queue: QueueState, trackingEnabled: boolean): void {
  trackingToggle.textContent = trackingEnabled ? "Pause tracking" : "Resume tracking";
  trackingToggle.classList.toggle("paused", !trackingEnabled);
  trackingToggle.setAttribute("aria-pressed", String(trackingEnabled));
  trackingBadge.textContent = trackingEnabled ? "TRACKING" : "PAUSED";
  trackingBadge.classList.toggle("paused", !trackingEnabled);
  sentCount.textContent = String(queue.sentToday ?? 0);
  queueCount.textContent = String(queue.events.length);
  droppedCount.textContent = String(queue.droppedToday ?? 0);
}

function validApiUrl(value: string): boolean {
  try {
    const parsed = new URL(value);
    return parsed.protocol === "http:" || parsed.protocol === "https:";
  } catch {
    return false;
  }
}

async function load(): Promise<void> {
  try {
    const response = await chrome.runtime.sendMessage({ type: "get_status" }) as {
      queue: QueueState;
      trackingEnabled: boolean;
      config: { apiBaseUrl: string; hasApiKey: boolean };
    };
    apiUrl.value = response.config.apiBaseUrl || DEFAULT_API_BASE_URL;
    apiKey.placeholder = response.config.hasApiKey ? "Saved — leave blank to keep" : "Paste API key";
    renderStatus(response.queue, response.trackingEnabled);
  } catch {
    show("Couldn’t load extension status. Reload the extension and try again.", true);
  }
}

async function checkConnection(): Promise<{ ok: boolean; message: string }> {
  const stored = await chrome.storage.local.get(CONFIG_KEY);
  const current = (stored[CONFIG_KEY] ?? {}) as Partial<TrackerConfig>;
  const baseUrl = apiUrl.value.trim();
  const key = apiKey.value.trim() || current.apiKey || "";
  if (!validApiUrl(baseUrl)) {
    return { ok: false, message: "Enter a valid backend URL, such as http://localhost:8000." };
  }
  if (!key) {
    return { ok: false, message: "API key missing. Enter it and save settings first." };
  }

  try {
    const response = await fetch(`${baseUrl.replace(/\/$/, "")}/api/applications?page_size=1`, {
      headers: { "X-API-Key": key },
      cache: "no-store",
    });
    if (response.status === 401) {
      return { ok: false, message: "API reachable, but the API key is incorrect." };
    }
    if (!response.ok) {
      return { ok: false, message: `API returned HTTP ${response.status}.` };
    }
    return { ok: true, message: "Connected and authenticated." };
  } catch {
    return { ok: false, message: "Couldn’t reach the API. Check Docker and the backend URL." };
  }
}

document.querySelector<HTMLButtonElement>("#save")!.addEventListener("click", async () => {
  const stored = await chrome.storage.local.get(CONFIG_KEY);
  const current = (stored[CONFIG_KEY] ?? {}) as Partial<TrackerConfig>;
  const nextUrl = apiUrl.value.trim();
  const enteredKey = apiKey.value.trim();
  const nextKey = enteredKey || current.apiKey || "";

  if (!nextUrl) {
    show("Enter the backend API URL before saving.", true);
    return;
  }
  if (!validApiUrl(nextUrl)) {
    show("Enter a valid backend URL, such as http://localhost:8000.", true);
    return;
  }
  if (!nextKey) {
    show("Enter the API key before saving connection settings.", true);
    return;
  }
  if ((current.apiBaseUrl || DEFAULT_API_BASE_URL) === nextUrl && current.apiKey === nextKey) {
    apiKey.value = "";
    show("No changes to save. Your settings are unchanged.");
    return;
  }

  const config: TrackerConfig = { apiBaseUrl: nextUrl, apiKey: nextKey };
  await chrome.storage.local.set({ [CONFIG_KEY]: config });
  apiKey.value = "";
  apiKey.placeholder = "Saved — leave blank to keep";
  show("Settings saved. Test the connection to verify them.");
});

document.querySelector<HTMLButtonElement>("#test")!.addEventListener("click", async () => {
  const result = await checkConnection();
  show(result.message, !result.ok);
});

document.querySelector<HTMLButtonElement>("#flush")!.addEventListener("click", async () => {
  const connection = await checkConnection();
  if (!connection.ok) {
    show(connection.message, true);
    return;
  }

  const response = await chrome.runtime.sendMessage({ type: "flush" }) as {
    queue: QueueState;
    trackingEnabled: boolean;
  };
  renderStatus(response.queue, response.trackingEnabled);
  if (response.queue.lastError) {
    show(response.queue.lastError, true);
  } else if (response.queue.events.length) {
    show(`Connected, but ${response.queue.events.length} event(s) are still waiting to sync.`, true);
  } else {
    show("Connected. The queue is already empty.");
  }
});

trackingToggle.addEventListener("click", async () => {
  const response = await chrome.runtime.sendMessage({ type: "toggle_tracking" }) as {
    queue: QueueState;
    trackingEnabled: boolean;
  };
  renderStatus(response.queue, response.trackingEnabled);
  show(response.trackingEnabled ? "Tracking resumed." : "Tracking paused. Queued events can still sync.");
});

updateLocalClock();
window.setInterval(updateLocalClock, 30_000);
void load();
