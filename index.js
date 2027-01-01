import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import dotenv from "dotenv";

dotenv.config();

const app = express();
const port = Number(process.env.PORT || 3000);

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: "1mb" }));
app.use("/api/", rateLimit({ windowMs: 60_000, limit: 30 }));

app.get("/health", (_req, res) => {
  res.json({ ok: true, app: "BEE AI API" });
});

app.post("/api/chat", async (req, res) => {
  try {
    const { messages } = req.body ?? {};
    if (!Array.isArray(messages) || messages.length === 0) {
      return res.status(400).json({ error: "messages must be a non-empty array" });
    }
    if (!process.env.AI_API_KEY) {
      return res.status(503).json({ error: "AI API key is not configured on the server" });
    }

    const safeMessages = messages.slice(-30).map((message) => {
      const role = message?.role === "assistant" ? "assistant" : "user";
      const content = String(message?.content ?? "").slice(0, 8000);
      return { role, content };
    });

    const baseUrl = (process.env.AI_BASE_URL || "https://api.openai.com/v1").replace(/\/+$/, "");
    const response = await fetch(`${baseUrl}/chat/completions`, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${process.env.AI_API_KEY}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model: process.env.AI_MODEL || "gpt-4.1-mini",
        messages: [
          { role: "system", content: "You are BEE AI, a helpful, clear, and friendly AI assistant." },
          ...safeMessages
        ],
        temperature: 0.7
      })
    });

    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      const providerMessage = data?.error?.message || `AI provider returned ${response.status}`;
      return res.status(502).json({ error: providerMessage });
    }

    const reply = data?.choices?.[0]?.message?.content;
    if (typeof reply !== "string" || !reply.trim()) {
      return res.status(502).json({ error: "The AI provider returned an empty response" });
    }
    return res.json({ reply: reply.trim() });
  } catch (error) {
    console.error("Chat request failed:", error);
    return res.status(500).json({ error: "Something went wrong while contacting BEE AI" });
  }
});

app.listen(port, () => {
  console.log(`BEE AI API listening on http://localhost:${port}`);
});
