// Scriptable fake of the Anthropic Messages API (SSE), zero dependencies.
//
//   POST /v1/messages        -> pops the next scripted scenario (or default "ok")
//   POST /__script           -> body: JSON array of scenarios (appended to queue)
//   POST /__default          -> body: scenario used when the queue is empty
//   POST /__rules            -> body: [{whenTask:"create-app", ...scenario}] permanent, matched by task (beats queue)
//   POST /__reset            -> clears queue, default and recorded requests
//   GET  /__requests         -> recorded requests [{t, headers, body}]
//
// Scenario: { status?:200, headers?:{}, errorBody?:string, text?:string|string[],
//             stop?:"end_turn"|"max_tokens", rawLines?:string[], dropBeforeResponse?:bool,
//             dropAfterChunks?:int, delayMs?:int }
// "text" array = one content_block_delta per element.
import http from "node:http";

export function startMock(port = 0) {
  let queue = [];
  let def = { text: "ok" };
  let rules = [];   // permanent scenarios matched by task of first/last message
  let recorded = [];
  const sse = (obj) => `event: ${obj.type}\ndata: ${JSON.stringify(obj)}\n\n`;

  const server = http.createServer(async (req, res) => {
    const chunks = [];
    for await (const c of req) chunks.push(c);
    const raw = Buffer.concat(chunks).toString("utf8");
    const url = req.url.split("?")[0];
    const json = (o, s = 200) => { res.writeHead(s, { "content-type": "application/json" }); res.end(JSON.stringify(o)); };

    if (url === "/__reset") { queue = []; rules = []; def = { text: "ok" }; recorded = []; return json({ ok: true }); }
    if (url === "/__rules") { rules = JSON.parse(raw); return json({ rules: rules.length }); }
    if (url === "/__script") { queue.push(...JSON.parse(raw)); return json({ queued: queue.length }); }
    if (url === "/__default") { def = JSON.parse(raw); return json({ ok: true }); }
    if (url === "/__requests") return json(recorded);
    if (url !== "/v1/messages" || req.method !== "POST") return json({ error: "not found" }, 404);

    let body = null;
    try { body = JSON.parse(raw); } catch {}
    recorded.push({ t: Date.now(), headers: req.headers, body });
    const taskOf = (m) => { try { return JSON.parse(m.content).task; } catch { return null; } };
    const ms = body?.messages || [];
    const tasks = [ms[0] && taskOf(ms[0]), ms.length && taskOf(ms[ms.length - 1])];
    const rule = rules.find((r) => tasks.includes(r.whenTask));
    const sc = rule ? rule : queue.length ? queue.shift() : def;
    if (sc.delayMs) await new Promise((r) => setTimeout(r, sc.delayMs));
    if (sc.dropBeforeResponse) { req.socket.destroy(); return; }
    const status = sc.status || 200;
    if (status !== 200) {
      res.writeHead(status, { "content-type": "application/json", ...(sc.headers || {}) });
      res.end(sc.errorBody ?? JSON.stringify({ type: "error", error: { type: "api_error", message: "scripted " + status } }));
      return;
    }
    res.writeHead(200, { "content-type": "text/event-stream", "cache-control": "no-cache", ...(sc.headers || {}) });
    res.write(sse({ type: "message_start", message: { id: "msg_mock", role: "assistant", content: [] } }));
    res.write(sse({ type: "content_block_start", index: 0, content_block: { type: "text", text: "" } }));
    const parts = Array.isArray(sc.text) ? sc.text : sc.text != null ? [sc.text] : [];
    let n = 0;
    for (const p of parts) {
      res.write(sse({ type: "content_block_delta", index: 0, delta: { type: "text_delta", text: p } }));
      n++;
      if (sc.dropAfterChunks != null && n >= sc.dropAfterChunks) { await new Promise((r) => setTimeout(r, 30)); req.socket.destroy(); return; }
    }
    for (const l of sc.rawLines || []) res.write(l + "\n");
    res.write(sse({ type: "content_block_stop", index: 0 }));
    res.write(sse({ type: "message_delta", delta: { stop_reason: sc.stop || "end_turn" }, usage: { output_tokens: 1 } }));
    res.write(sse({ type: "message_stop" }));
    res.end();
  });
  return new Promise((resolve) => server.listen(port, "127.0.0.1", () =>
    resolve({ server, port: server.address().port, url: `http://127.0.0.1:${server.address().port}` })));
}

if (process.argv[1] && process.argv[1].endsWith("anthropic-mock.mjs")) {
  const m = await startMock(Number(process.env.MOCK_PORT || 8787));
  console.log("mock listening", m.url);
}
