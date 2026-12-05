function timingSafeEqualStr(a, b) {
  const enc = new TextEncoder();
  const ba = enc.encode(a);
  const bb = enc.encode(b);
  if (ba.byteLength !== bb.byteLength) {
    return false;
  }
  return crypto.subtle.timingSafeEqual(ba, bb);
}

function extractBearerOrQueryToken(request, url) {
  const auth = request.headers.get("Authorization") || "";
  if (auth.toLowerCase().startsWith("bearer ")) {
    return auth.slice(7).trim();
  }
  return url.searchParams.get("token") || "";
}

const CORS_HEADERS = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "GET, POST, OPTIONS",
  "access-control-allow-headers": "authorization, content-type",
};

function withCors(response) {
  // Never wrap HTTP 101 WebSocket Upgrade responses — return them untouched.
  if (response.status === 101 || response.webSocket) {
    return response;
  }
  const headers = new Headers(response.headers);
  for (const [k, v] of Object.entries(CORS_HEADERS)) {
    headers.set(k, v);
  }
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    if (url.pathname === "/healthz") {
      return Response.json(
        {
          status: "ok",
          service: "openuu-relay-edge",
          mode: "cloudflare-tunnel-vpc",
        },
        { headers: CORS_HEADERS }
      );
    }

    // Enforce Bearer token at Cloudflare Edge on `/relay` when RELAY_AUTH_TOKEN is configured
    const expectedToken = (env.RELAY_AUTH_TOKEN || "").trim();
    if (expectedToken && url.pathname.startsWith("/relay")) {
      const provided = extractBearerOrQueryToken(request, url);
      if (!provided || !timingSafeEqualStr(provided, expectedToken)) {
        return new Response("Unauthorized private OpenUU relay", {
          status: 401,
          headers: {
            ...CORS_HEADERS,
            "WWW-Authenticate": 'Bearer realm="openuu-relay"',
          },
        });
      }
    }

    // Forward HTTP + WebSocket (101 Switching Protocols + Sec-WebSocket-Protocol) over Cloudflare Tunnel VPC
    const targetUrl = new URL(url.pathname + url.search, "http://127.0.0.1:3340");
    const forwarded = new Request(targetUrl.toString(), request);
    const resp = await env.RELAY_ORIGIN.fetch(forwarded);
    return withCors(resp);
  },
};
