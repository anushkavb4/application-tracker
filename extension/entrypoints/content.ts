import { isAtsHost } from "../lib/config";

const APPLY_LABEL_RE = /\b(apply|easy apply|apply on company site|apply with indeed|i'?m interested)\b/i;
const SUBMIT_APPLICATION_RE = /\bsubmit(?:\s+application)?\b/i;
const INTERACTIVE_SELECTOR = 'a[href],button,[role="button"],input[type="submit"],input[type="button"]';
const JOB_CARD_SELECTOR = [
  "article",
  "li",
  '[data-job-id]',
  '[data-entity-urn*="jobPosting"]',
  '[data-testid*="job"]',
  '[data-automation*="job"]',
  '[class*="jobCard"]',
  '[class*="job-card"]',
  '[class*="job-card-container"]',
  '[class*="job-details-jobs-unified-top-card"]',
  '[class*="job_seen_beacon"]',
  '[class*="srpTuple"]',
].join(",");
const JOB_TITLE_SELECTOR = [
  "h1",
  "h2",
  "h3",
  "h4",
  '[data-testid*="job-title"]',
  '[data-automation*="jobTitle"]',
  '[class*="jobTitle"]',
  '[class*="job-title"]',
  '[class*="title"]',
  '[class*="job-card-list__title"]',
  '[class*="job-details-jobs-unified-top-card__job-title"]',
  'a[href*="job-listings-"]',
].join(",");
const COMPANY_SELECTOR = [
  '[data-testid*="company"]',
  '[data-automation*="companyName"]',
  '[class*="companyName"]',
  '[class*="company-name"]',
  '[class*="company-name-link"]',
  '[class*="job-card-container__company-name"]',
  '[class*="artdeco-entity-lockup__subtitle"]',
  '[class*="comp-name"]',
].join(",");
const EXCLUDED_LINK_RE = /\b(login|log-in|sign-in|signin|account|register)\b/i;
const JOB_LINK_RE = /\/(?:job|jobs|job-listings|viewjob|rc\/clk|pagead\/clk)(?:[-/]|\?|$)|[?&](?:jk|vjk|jobid|currentjobid)=/i;
const JOB_SITE_RE = /(^|\.)(?:linkedin\.com|indeed\.com|naukri\.com|rooster\.jobs|apna\.co|workindia\.in|glassdoor\.com|wellfound\.com)$/i;
const JOB_PAGE_RE = /\/(?:job|jobs|career|careers)(?:\/|[-_])/i;

function elementText(element: Element | null): string | undefined {
  const value = element?.textContent?.replace(/\s+/g, " ").trim();
  return value || undefined;
}

function interactiveTarget(path: EventTarget[]): HTMLElement | undefined {
  return path.find(
    (node): node is HTMLElement => node instanceof HTMLElement && node.matches(INTERACTIVE_SELECTOR),
  );
}

function interactiveLabel(element: HTMLElement): string {
  if (element instanceof HTMLInputElement) {
    return element.getAttribute("aria-label") ?? element.value ?? "";
  }
  return [element.getAttribute("aria-label"), element.getAttribute("title"), element.innerText]
    .filter(Boolean)
    .join(" ")
    .trim();
}

function getJobContext(path: EventTarget[]): {
  url?: string;
  role?: string;
  company?: string;
  externalId?: string;
} {
  const elements = path.filter((node): node is HTMLElement => node instanceof HTMLElement);
  const card = elements.find((element) => element.matches(JOB_CARD_SELECTOR));
  const cardId =
    card?.getAttribute("data-job-id") ??
    card?.getAttribute("data-entity-urn")?.match(/jobPosting:(\d+)/)?.[1];
  const role = elementText(card?.querySelector(JOB_TITLE_SELECTOR) ?? null);
  const company = elementText(card?.querySelector(COMPANY_SELECTOR) ?? null);
  const links = card
    ? Array.from(card.querySelectorAll<HTMLAnchorElement>("a[href]")).filter(
        (link) => !EXCLUDED_LINK_RE.test(`${link.textContent ?? ""} ${link.href}`),
      )
    : [];
  const titleLink = role
    ? links.find((link) => elementText(link)?.toLocaleLowerCase() === role.toLocaleLowerCase())
    : undefined;
  const jobLink = titleLink ?? links.find((link) => JOB_LINK_RE.test(link.href));

  return {
    url: jobLink?.href,
    role,
    company,
    externalId: cardId,
  };
}

function sendCaptureMessage(message: Record<string, unknown>): void {
  const browserApi = (globalThis as typeof globalThis & { browser?: typeof chrome }).browser;
  const runtime = browserApi?.runtime?.id ? browserApi.runtime : globalThis.chrome?.runtime;
  if (!runtime?.id || typeof runtime.sendMessage !== "function") {
    return;
  }
  void runtime.sendMessage(message).catch(() => undefined);
}

const seenLinkedInApplyIds = new Set<string>();

function captureLinkedInApplyRoute(): void {
  if (!/(^|\.)linkedin\.com$/i.test(location.hostname)) {
    return;
  }
  const match = location.pathname.match(/\/jobs\/view\/(\d+)\/apply(?:\/|$)/i);
  if (!match || seenLinkedInApplyIds.has(match[1])) {
    return;
  }

  seenLinkedInApplyIds.add(match[1]);
  const details = document.querySelector('[class*="job-details-jobs-unified-top-card"]');
  const role = elementText(details?.querySelector(JOB_TITLE_SELECTOR) ?? null);
  const company = new URL(location.href).searchParams.get("companyName")
    ?? elementText(details?.querySelector(COMPANY_SELECTOR) ?? null);
  sendCaptureMessage({
    type: "capture_intent",
    url: location.href,
    pageTitle: document.title || (company ? `Apply to ${company}` : "LinkedIn job application"),
    referrer: document.referrer || undefined,
    payload: {
      job_title: role,
      company_name: company,
      external_id: match[1],
    },
  });
}

export default defineContentScript({
  matches: ["<all_urls>"],
  allFrames: true,
  runAt: "document_start",
  world: "ISOLATED",
  main(ctx) {
    captureLinkedInApplyRoute();
    ctx.addEventListener(window, "wxt:locationchange", () => captureLinkedInApplyRoute());
    ctx.addEventListener(
      document,
      "click",
      (event) => {
        const path = event.composedPath();
        const target = interactiveTarget(path);
        if (!target) {
          return;
        }
        const label = interactiveLabel(target);
        const isLinkedIn = /(^|\.)linkedin\.com$/i.test(location.hostname);
        if (SUBMIT_APPLICATION_RE.test(label) && isLinkedIn) {
          sendCaptureMessage({
            type: "capture_submit",
            url: location.href,
            pageTitle: document.title,
          });
          return;
        }
        if (!APPLY_LABEL_RE.test(label)) {
          return;
        }

        const job = getJobContext(path);
        if (
          !job.role &&
          !job.company &&
          !job.url &&
          !JOB_SITE_RE.test(location.hostname) &&
          !JOB_PAGE_RE.test(location.pathname)
        ) {
          return;
        }
        const url = job.url ?? location.href;
        if (isLinkedIn) {
          const linkedInJobId = url.match(/\/jobs\/view\/(\d+)/i)?.[1];
          if (linkedInJobId) {
            seenLinkedInApplyIds.add(linkedInJobId);
          }
        }
        sendCaptureMessage({
          type: "capture_intent",
          url,
          pageTitle: document.title,
          referrer: url === location.href ? undefined : location.href,
          payload: {
            job_title: job.role,
            company_name: job.company,
            external_id: job.externalId,
          },
        });
      },
      { capture: true },
    );

    ctx.addEventListener(
      document,
      "submit",
      (event) => {
        if (!isAtsHost(location.href) || !(event.target instanceof HTMLFormElement)) {
          return;
        }
        const submitter = event.submitter;
        const label = submitter instanceof HTMLElement ? interactiveLabel(submitter) : "";
        if (!SUBMIT_APPLICATION_RE.test(label)) {
          return;
        }
        sendCaptureMessage({
          type: "capture_submit",
          url: location.href,
          pageTitle: document.title,
        });
      },
      { capture: true },
    );
  },
});
