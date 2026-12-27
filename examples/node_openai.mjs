// Minimal streaming chat completion against AI Token Depot with the OpenAI Node SDK.
// Reads the key from OPENAI_API_KEY. Install the SDK first: npm install openai

import OpenAI from "openai";

const apiKey = process.env.OPENAI_API_KEY;
if (!apiKey) {
  console.error("Set OPENAI_API_KEY first (see .env.example).");
  process.exit(1);
}

const client = new OpenAI({
  apiKey,
  baseURL: process.env.OPENAI_BASE_URL || "https://api.aitokendepot.com/v1",
});

const stream = await client.chat.completions.create({
  model: process.env.OPENAI_MODEL || "deepseek/deepseek-chat",
  messages: [
    { role: "user", content: "Write a short haiku about a build that finally passes." },
  ],
  max_tokens: 100,
  stream: true,
});

let chunks = 0;
for await (const chunk of stream) {
  const text = chunk.choices[0]?.delta?.content;
  if (text) {
    process.stdout.write(text);
    chunks += 1;
  }
}
process.stdout.write("\n");
console.error(`received ${chunks} content chunks`);
