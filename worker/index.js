// Cloudflare Worker: turns an Arabic question into search keywords/roots.
// It never answers the question and never rewrites dictionary text.
// No secret is needed: the model runs through the Workers AI binding (env.AI).

const MAX_QUERY_CHARS = 200;
const DEFAULT_MODEL = '@cf/google/gemma-4-26b-a4b-it'; // alternative: '@cf/qwen/qwen3-30b-a3b-fp8'

const SYSTEM_PROMPT = `You prepare search terms for classical Arabic dictionaries (Lisan al-Arab, al-Qamus al-Muhit, al-Sihah, al-Mu'jam al-Wasit, Asas al-Balagha).
The user writes a question in Arabic. Reply with JSON only, no other text:
{"roots":[...],"words":[...],"intent":"meaning"|"difference"|"root"|"description"|"other"}
- "roots": the triliteral/quadriliteral root of each word the user asks about, without diacritics (example: for "الفرق بين الجود والكرم" return ["جود","كرم"]).
- "words": the exact dictionary headwords or key words from the question, without diacritics and without the definite article. If the user describes a meaning without naming the word, put the most likely Arabic words for that meaning here (at most 5).
- Maximum 6 items in total. Do not explain. Do not add definitions.`;

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
}

function clean(list) {
  if (!Array.isArray(list)) return [];
  const out = [];
  for (const v of list) {
    if (typeof v !== 'string') continue;
    const t = v.replace(/[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]/g, '').trim();
    if (t.length >= 2 && t.length <= 30 && !out.includes(t)) out.push(t);
  }
  return out.slice(0, 6);
}

function extractJson(text) {
  if (typeof text !== 'string') return null;
  const m = text.match(/\{[\s\S]*\}/);
  if (!m) return null;
  try { return JSON.parse(m[0]); } catch { return null; }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname !== '/keywords') return json({ error: 'not_found' }, 404);
    if (request.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

    // Per-client limit (approximate, per Cloudflare location). See wrangler.toml.
    const clientKey = request.headers.get('cf-connecting-ip') || 'unknown';
    if (env.LIMITER) {
      const { success } = await env.LIMITER.limit({ key: clientKey });
      if (!success) return json({ error: 'rate_limited' }, 429);
    }

    let q = '';
    try { q = String((await request.json()).q ?? '').trim(); } catch { return json({ error: 'bad_json' }, 400); }
    if (!q || q.length > MAX_QUERY_CHARS) return json({ error: 'bad_query' }, 400);

    try {
      const result = await env.AI.run(env.MODEL || DEFAULT_MODEL, {
        messages: [
          { role: 'system', content: SYSTEM_PROMPT },
          { role: 'user', content: q },
        ],
        max_tokens: 300,
        temperature: 0,
        response_format: { type: 'json_object' },
        // Best effort: ask reasoning models not to spend tokens on thinking.
        chat_template_kwargs: { enable_thinking: false },
      });
      // Workers AI returns either an OpenAI-style object or { response }.
      const text = result?.choices?.[0]?.message?.content ?? result?.response ?? '';
      const parsed = typeof text === 'object' ? text : extractJson(text);
      if (!parsed) return json({ error: 'bad_model_output' }, 502);
      return json({
        roots: clean(parsed.roots),
        words: clean(parsed.words),
        intent: typeof parsed.intent === 'string' ? parsed.intent : 'other',
      });
    } catch (e) {
      // Out of free quota or model error: the app falls back to offline search.
      return json({ error: 'ai_unavailable' }, 503);
    }
  },
};
