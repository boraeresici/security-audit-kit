// Shared verdict parsing for grade.mjs (the per-case promptfoo assertion) and score.mjs (the
// metrics). One parser, so the pass/fail promptfoo shows and the confusion matrix score.mjs
// prints can never disagree. They did until 2026-12-01: grade.mjs took the FIRST REAL/FP token in
// the text, and reasoning models (DeepSeek, GLM via OpenRouter) put a "Thinking: ..." preamble
// full of both words before their JSON answer.

// Models with chain-of-thought (Qwen thinking, GLM reasoning_content) prepend free-text
// reasoning before the structured JSON response. Locate the LAST {...} block — that is where
// the structured verdict lives. Falls back to the trimmed text if no JSON object is found.
export function extractJsonBlock(text) {
  if (!text) return text;
  const s = String(text).trim().replace(/^```(json)?/i, "").replace(/```$/, "").trim();
  // Try direct parse first (clean output, no thinking prefix).
  try { JSON.parse(s); return s; } catch { /* not clean JSON */ }
  // Find the last balanced {...} — models put reasoning BEFORE the answer.
  let depth = 0, end = -1;
  for (let i = s.length - 1; i >= 0; i--) {
    if (s[i] === "}") { if (depth === 0) end = i; depth++; }
    else if (s[i] === "{") { depth--; if (depth === 0 && end >= 0) return s.slice(i, end + 1); }
  }
  return s;   // no JSON block found — return as-is for regex fallback
}

export function verdictFromText(t) {
  if (!t) return null;
  const s = extractJsonBlock(t);
  try { const v = JSON.parse(s).verdict; if (v) return String(v).toUpperCase(); } catch { /* fall through */ }
  const m = s.match(/\b(REAL|FP)\b/i);
  return m ? m[1].toUpperCase() : null;
}
