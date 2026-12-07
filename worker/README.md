# PRO AI secure backend

Cloudflare Worker backend for the Android app. The OpenAI key is read only from the Worker secret `OPENAI_API_KEY`; never place it in the app, HTML, or GitHub.

## One-time setup (account owner / parent or guardian)
1. Create a Cloudflare account and a Worker named `pro-ai-api`.
2. In the Worker settings, add a secret named `OPENAI_API_KEY` with an API key from an OpenAI API project. Never paste the key into chat, source code, or a public repository.
3. Optionally add a plain-text Worker variable named `OPENAI_MODEL`. The default in this code is `gpt-6.2-astra`; the chosen model must be enabled for that API project.
4. Add rate limiting and usage limits before making the endpoint public. The current endpoint is a prototype and does not include user sign-in or per-user quotas.
5. In GitHub repository Settings → Secrets and variables → Actions, add:
   - `CLOUDFLARE_API_TOKEN` (secret with permission to deploy Workers)
   - `CLOUDFLARE_ACCOUNT_ID` (secret)
6. Open GitHub Actions → Deploy PRO AI API → Run workflow. This deploys the code in this folder.
7. Copy the deployed Worker URL and append `/chat`.
8. Replace the placeholder `API_URL` in `app/src/main/assets/index.html` with that full URL and commit the change. The Android workflow will build a new APK.

API usage may have separate charges and account eligibility requirements. A parent/guardian should handle any account, verification, or billing setup. Do not enable paid billing without their approval.

## API
POST `/chat` with JSON: `{ "message": "Hello", "history": [] }`.
Returns JSON: `{ "reply": "..." }`.
