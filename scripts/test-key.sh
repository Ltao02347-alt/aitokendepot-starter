#!/usr/bin/env bash
# Smoke test for an AI Token Depot prepaid key.
# Reads the key from $OPENAI_API_KEY. Nothing is hardcoded.
#
#   export OPENAI_API_KEY=sk-your-prepaid-key
#   ./scripts/test-key.sh
#
# Optional: OPENAI_BASE_URL (default https://api.aitokendepot.com/v1)
#           OPENAI_MODEL    (default deepseek/deepseek-chat)

set -euo pipefail

BASE_URL="${OPENAI_BASE_URL:-https://api.aitokendepot.com/v1}"
MODEL="${OPENAI_MODEL:-deepseek/deepseek-chat}"

if [[ -z "${OPENAI_API_KEY:-}" ]]; then
  echo "OPENAI_API_KEY is not set. Export your prepaid key first." >&2
  exit 1
fi

for bin in curl; do
  command -v "$bin" >/dev/null 2>&1 || { echo "$bin is required" >&2; exit 1; }
done

pretty() {
  if command -v jq >/dev/null 2>&1; then jq .; else cat; echo; fi
}

echo "== GET ${BASE_URL}/models"
models_body="$(mktemp)"
trap 'rm -f "$models_body"' EXIT
models_status="$(curl -sS -o "$models_body" -w '%{http_code}' \
  "${BASE_URL}/models" \
  -H "Authorization: Bearer ${OPENAI_API_KEY}")"

if [[ "$models_status" != "200" ]]; then
  echo "models request failed with HTTP ${models_status}" >&2
  pretty < "$models_body" >&2
  exit 1
fi

if command -v jq >/dev/null 2>&1; then
  count="$(jq '.data | length' "$models_body")"
  echo "HTTP 200, ${count} models available to this key:"
  jq -r '.data[].id' "$models_body" | sed 's/^/  /'
else
  echo "HTTP 200"
  cat "$models_body"; echo
fi

echo
echo "== POST ${BASE_URL}/chat/completions (model: ${MODEL})"
chat_body="$(mktemp)"
trap 'rm -f "$models_body" "$chat_body"' EXIT

if command -v jq >/dev/null 2>&1; then
  payload="$(jq -n --arg m "$MODEL" '{model: $m, messages: [{role: "user", content: "Reply with the single word: ok"}], max_tokens: 16}')"
else
  payload="{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"Reply with the single word: ok\"}],\"max_tokens\":16}"
fi

chat_status="$(curl -sS -o "$chat_body" -w '%{http_code}' \
  "${BASE_URL}/chat/completions" \
  -H "Authorization: Bearer ${OPENAI_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$payload")"

if [[ "$chat_status" != "200" ]]; then
  echo "chat request failed with HTTP ${chat_status}" >&2
  pretty < "$chat_body" >&2
  exit 1
fi

if command -v jq >/dev/null 2>&1; then
  echo "reply: $(jq -r '.choices[0].message.content // empty' "$chat_body")"
  echo "prompt tokens: $(jq -r '.usage.prompt_tokens // "?"' "$chat_body"), completion tokens: $(jq -r '.usage.completion_tokens // "?"' "$chat_body")"
else
  cat "$chat_body"; echo
fi

echo "key works."
