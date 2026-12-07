# PRO AI secure backend

This Cloudflare Worker is the server-side bridge for the Android app. The OpenAI key is read only from the Worker secret `OPENAI_API_KEY`; never place it in the Android app, HTML, or GitHub.

## Deploy
1. Create a Cloudflare Worker named `pro-ai-api`.
2. Copy `src/index.js` into the Worker editor and deploy it.
3. In the Worker's Settings → Variables and Secrets, add a secret named `OPENAI_API_KEY`. Do not paste the key into GitHub or the app.
4. Optionally add a plain-text variable `OPENAI_MODEL` with a model enabled for your API project.
5. Add a Cloudflare rate-limiting rule for this Worker before sharing it publicly; the endpoint is not an authentication system.
6. Copy the Worker URL ending in `/chat` into `API_URL` in `app/src/main/assets/index.html`, replacing the placeholder.
7. Push the change to `main`; GitHub Actions builds a new APK.

The OpenAI API may have separate usage charges and account requirements. Do not add billing or create paid services without the account owner's approval. A parent/guardian should handle any account or billing setup where required.

## API
POST `/chat` with JSON: `{ "message": "Hello", "history": [] }`.
Returns JSON: `{ "reply": "..." }`.
