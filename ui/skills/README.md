# PocketLLM Skills

Drop JavaScript files here to extend the chat UI.

## How it works

1. Create a `.js` file in this directory
2. Register it in `manifest.json`
3. Your script runs after the UI loads and has access to the Ollama API

## manifest.json format

```json
{
  "skills": [
    {
      "name": "my-skill",
      "description": "What it does",
      "entry": "my-skill.js"
    }
  ]
}
```

## Available globals

- `API` — Ollama API base URL (e.g. `http://127.0.0.1:11434`)
- `modelSelect.value` — currently selected model
- `chats` — array of all chat sessions
- `activeChatId` — current chat ID

## Example skill

```javascript
// skills/summarize.js
// Adds a "Summarize" button that condenses the current conversation

const btn = document.createElement("button");
btn.textContent = "Summarize";
btn.style.cssText = "position:fixed;bottom:80px;right:20px;padding:8px 16px;background:#8b5cf6;color:#fff;border:none;border-radius:8px;cursor:pointer;font-size:13px;";
btn.onclick = async () => {
  const chat = chats.find(c => c.id === activeChatId);
  if (!chat) return;
  const text = chat.messages.map(m => m.role + ": " + m.content).join("\n");
  const res = await fetch(`${API}/api/generate`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ model: modelSelect.value, prompt: "Summarize this conversation in 3 bullet points:\n\n" + text, stream: false })
  });
  const data = await res.json();
  alert(data.response);
};
document.body.appendChild(btn);
```
