# AI Token Depot starter

Small examples for calling Claude, GPT, Gemini and DeepSeek through one OpenAI-compatible endpoint:

```
https://api.aitokendepot.com/v1
```

The keys sold at [aitokendepot.com](https://aitokendepot.com) are prepaid. Each key has a fixed balance, and when the balance runs out, requests stop. There is no card on file and nothing renews.

## Why a prepaid key

A few situations where a hard cap is easier to live with than open billing:

- **Coding agents.** Cline, Roo Code, Claude Code and similar tools can loop on retries or re-read large files. With a prepaid key, the worst case is the balance on that key.
- **Hackathons.** Hand each team a small key for the weekend. Nobody has to share a personal API account, and the spend per team is known in advance.
- **Contractors and short projects.** Give a contractor a key with a set amount instead of adding them to your provider account. When the project ends, the key is done.
- **No USD card.** Keys are priced in USD and paid with USDT (TRC20). The key is delivered automatically after the payment confirms on-chain.

Usage is billed at our upstream cost + 10%. That covers USDT payments, no-card checkout and hard spending caps. The markup is stated on the site.

If you just want to see whether it works, there is a [free trial key](https://aitokendepot.com/en/trial). It needs an email, no card. One claim per email, account and network, and daily issuance is capped.

## Quickstart

```bash
git clone https://github.com/Ltao02347-alt/aitokendepot-starter.git
cd aitokendepot-starter
cp .env.example .env
# put your key in .env, then:
export $(grep -v '^#' .env | xargs)

./scripts/test-key.sh
```

`test-key.sh` calls `/v1/models` and sends one short chat completion. It reads the key from `$OPENAI_API_KEY` and never stores it.

### Python

```bash
pip install openai
python3 examples/python_openai.py
```

Prints the reply plus prompt and completion token counts.

### Node.js

```bash
npm install openai
node examples/node_openai.mjs
```

Streams the reply to stdout.

### curl

```bash
curl https://api.aitokendepot.com/v1/chat/completions \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek/deepseek-chat",
    "messages": [{"role": "user", "content": "Say hello in one line."}]
  }'
```

## Models

Model IDs use the `provider/model` form. The list your key can use comes from `/v1/models`:

```bash
curl -s https://api.aitokendepot.com/v1/models \
  -H "Authorization: Bearer $OPENAI_API_KEY" | jq -r '.data[].id'
```

Examples:

| Provider | Model ID |
| --- | --- |
| Anthropic | `anthropic/claude-sonnet-4.5` |
| Anthropic | `anthropic/claude-haiku-4.5` |
| OpenAI | `openai/gpt-4.1` |
| OpenAI | `openai/gpt-4o-mini` |
| Google | `google/gemini-2.5-flash-lite` |
| DeepSeek | `deepseek/deepseek-chat` |

Availability changes over time, so trust `/v1/models` over this table. Some keys are limited to certain models; the Claude Coding key, for example, is Claude only.

## Coding tools

Most tools that accept an OpenAI-compatible provider work with three fields:

- Base URL: `https://api.aitokendepot.com/v1`
- API key: your prepaid key
- Model ID: one from `/v1/models`

For Cline, Roo Code or Kilo Code, see [`configs/cline-settings.example.json`](configs/cline-settings.example.json). Enter the values in the extension's settings panel. The file is a reference, not something the extension loads by itself.

## When a key runs out

Once the prepaid balance on a key is used up, further requests fail with an error. Nothing is billed beyond what was paid for the key. Your delivered key is on the order lookup page ([Find order](https://aitokendepot.com/en/orders/lookup)), using your order email and lookup password.

## Links

- Store: https://aitokendepot.com
- Free trial key: https://aitokendepot.com/en/trial
- Cost calculator: https://aitokendepot.com/en/calculator
- Terms, refunds and acceptable use: https://aitokendepot.com/en/terms

AI Token Depot is an independent store. It is not affiliated with Anthropic, OpenAI, Google or DeepSeek.

## License

MIT. See [LICENSE](LICENSE).
