module.exports = [
"[externals]/crypto [external] (crypto, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("crypto", () => require("crypto"));

module.exports = mod;
}),
"[externals]/next/dist/compiled/@opentelemetry/api [external] (next/dist/compiled/@opentelemetry/api, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/compiled/@opentelemetry/api", () => require("next/dist/compiled/@opentelemetry/api"));

module.exports = mod;
}),
"[externals]/next/dist/compiled/next-server/app-page-turbo.runtime.dev.js [external] (next/dist/compiled/next-server/app-page-turbo.runtime.dev.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/compiled/next-server/app-page-turbo.runtime.dev.js", () => require("next/dist/compiled/next-server/app-page-turbo.runtime.dev.js"));

module.exports = mod;
}),
"[externals]/next/dist/compiled/next-server/app-route-turbo.runtime.dev.js [external] (next/dist/compiled/next-server/app-route-turbo.runtime.dev.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/compiled/next-server/app-route-turbo.runtime.dev.js", () => require("next/dist/compiled/next-server/app-route-turbo.runtime.dev.js"));

module.exports = mod;
}),
"[externals]/next/dist/server/app-render/work-async-storage.external.js [external] (next/dist/server/app-render/work-async-storage.external.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/server/app-render/work-async-storage.external.js", () => require("next/dist/server/app-render/work-async-storage.external.js"));

module.exports = mod;
}),
"[externals]/next/dist/server/app-render/work-unit-async-storage.external.js [external] (next/dist/server/app-render/work-unit-async-storage.external.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/server/app-render/work-unit-async-storage.external.js", () => require("next/dist/server/app-render/work-unit-async-storage.external.js"));

module.exports = mod;
}),
"[externals]/next/dist/server/runtime-reacts.external.js [external] (next/dist/server/runtime-reacts.external.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/server/runtime-reacts.external.js", () => require("next/dist/server/runtime-reacts.external.js"));

module.exports = mod;
}),
"[externals]/next/dist/shared/lib/no-fallback-error.external.js [external] (next/dist/shared/lib/no-fallback-error.external.js, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("next/dist/shared/lib/no-fallback-error.external.js", () => require("next/dist/shared/lib/no-fallback-error.external.js"));

module.exports = mod;
}),
"[externals]/node:stream [external] (node:stream, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("node:stream", () => require("node:stream"));

module.exports = mod;
}),
"[externals]/path [external] (path, cjs)", ((__turbopack_context__, module, exports) => {

var mod = __turbopack_context__.x("path", () => require("path"));

module.exports = mod;
}),
"[project]/app/api/dashboard/applications/route.ts [app-route] (ecmascript)", ((__turbopack_context__) => {
"use strict";

__turbopack_context__.s([
    "GET",
    ()=>GET
]);
var __TURBOPACK__imported__module__$5b$project$5d2f$lib$2f$api$2d$proxy$2e$ts__$5b$app$2d$route$5d$__$28$ecmascript$29$__ = __turbopack_context__.i("[project]/lib/api-proxy.ts [app-route] (ecmascript)");
;
async function GET(request) {
    return (0, __TURBOPACK__imported__module__$5b$project$5d2f$lib$2f$api$2d$proxy$2e$ts__$5b$app$2d$route$5d$__$28$ecmascript$29$__["forwardApiRequest"])("/api/applications", request);
}
}),
"[project]/lib/api-proxy.ts [app-route] (ecmascript)", ((__turbopack_context__) => {
"use strict";

__turbopack_context__.s([
    "forwardApiRequest",
    ()=>forwardApiRequest
]);
const NO_STORE = {
    "Cache-Control": "no-store"
};
function errorResponse(code, detail, status) {
    return Response.json({
        code,
        detail
    }, {
        status,
        headers: NO_STORE
    });
}
function describeUpstreamDetail(detail) {
    if (typeof detail === "string") return detail;
    if (Array.isArray(detail)) {
        const messages = detail.map((item)=>{
            if (!item || typeof item !== "object") return String(item);
            const { loc, msg } = item;
            const field = Array.isArray(loc) ? loc.filter((part)=>part !== "query" && part !== "body").join(".") : "";
            return field ? `${field}: ${msg}` : msg;
        });
        return messages.filter(Boolean).join("; ") || null;
    }
    return null;
}
async function upstreamError(upstream) {
    let detail = null;
    try {
        detail = describeUpstreamDetail((await upstream.json()).detail);
    } catch  {
        detail = null;
    }
    if (upstream.status === 401 || upstream.status === 403) {
        return errorResponse("invalid_api_key", "The backend rejected API_KEY. Make dashboard/.env.local match the backend's API_KEY.", upstream.status);
    }
    if (upstream.status === 400 || upstream.status === 422) {
        return errorResponse("validation_error", detail || "The backend rejected the request parameters.", upstream.status);
    }
    return errorResponse("backend_error", detail || `The backend returned HTTP ${upstream.status}.`, upstream.status);
}
async function forwardApiRequest(endpoint, incoming) {
    const requestUrl = new URL(incoming.url);
    const apiBaseUrl = process.env.API_BASE_URL?.replace(/\/+$/, "");
    const apiKey = process.env.API_KEY;
    if (!apiBaseUrl || !apiKey) {
        return errorResponse("not_configured", "Set API_BASE_URL and API_KEY in dashboard/.env.local.", 503);
    }
    try {
        const healthResponse = await fetch(`${apiBaseUrl}/health`, {
            cache: "no-store"
        });
        const health = healthResponse.ok ? await healthResponse.json() : null;
        if (health?.status !== "ok" || typeof health.environment !== "string") {
            return errorResponse("backend_unavailable", "API_BASE_URL did not resolve to the Application Tracker backend.", 502);
        }
        const headers = new Headers({
            Accept: "application/json",
            "X-API-Key": apiKey
        });
        const upstream = await fetch(`${apiBaseUrl}${endpoint}${requestUrl.search}`, {
            headers,
            cache: "no-store"
        });
        if (!upstream.ok) return upstreamError(upstream);
        const body = await upstream.text();
        return new Response(body, {
            status: upstream.status,
            headers: {
                "Content-Type": upstream.headers.get("content-type") || "application/json",
                ...NO_STORE
            }
        });
    } catch  {
        return errorResponse("backend_unavailable", "Application API is unavailable. Check that the backend is running.", 502);
    }
}
}),
];

//# sourceMappingURL=%5Broot-of-the-server%5D__086-9vdzlmdx0._.js.map