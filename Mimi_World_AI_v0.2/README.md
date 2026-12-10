# Mimi's Little World — AI Prototype v0.2

This is a substantial rebuild of the earlier placeholder prototype. It is designed around the reference videos' small illustrated character, sparse hand-drawn world, physical object interactions, and an online AI decision loop.

## What is included in this prototype

- An original 12-pose illustrated Mimi character sheet, separated into transparent pose textures. The character is original artwork in a related broad visual direction; it does not copy the TikTok creator's exact asset.
- A sparse illustrated world with a floor line, bench and small environmental marks.
- Mimi moves toward an object, turns side-on, then takes an inspection pose before requesting an AI-generated reaction.
- Six object introductions: seashell, flower, letter, music box, little toy and smooth stone.
- A **Show a photo** file picker intended to let Mimi inspect a user-selected image using a vision-capable model. The selected image is resized before being sent to the configured server; it is not intended to be stored in Mimi's local memory.
- An AI backend flow intended to generate Mimi's dialogue, emotional expression, action, noticed details and candidate learning.
- Local memory for discoveries, preferences, experiences and recent dialogue. The app can send this context with later interactions so the model can use what Mimi has learned.
- The API key is intended to remain in the Node server's `.env` file, not in the Godot project or APK.

## Important prototype limits

- This is an early interaction prototype, **not** the final high-fidelity game. Mimi has discrete illustrated poses rather than continuous skeletal or frame-by-frame animation. Walking is tweened movement; object actions are not yet physics-based hand/arm manipulation.
- The reference creator's exact character and assets are not copied. This project uses original artwork in a broad chibi/hand-drawn direction.
- AI-generated responses do not mean the character is conscious. Memory is a limited local record of facts, preferences and experiences supplied back to the model; it does not guarantee perfect learning or recall.
- AI use requires a compatible API key and may incur API charges. A ChatGPT subscription does not automatically include API usage.
- Voice input/output, a generated voice identity, lip-sync, account sync, APK packaging and device validation are not included in this prototype.

## Run Mimi in Godot

1. Extract the project ZIP to a new folder.
2. Open Godot Project Manager and choose **Import**.
3. Select `project.godot` in the extracted folder, then choose **Import & Edit**.
4. Press F5 to run the project.
5. Without a working online server and compatible model configuration, the scene may open but AI-powered reactions will not work.

## Connect the online brain on Windows

1. Install Node.js 20 or newer.
2. Open a terminal in the project's `server` folder.
3. Run `npm install`.
4. Copy `.env.example` to `.env`.
5. Add your API key to `.env` using the variable name expected by the server (for example, `OPENAI_API_KEY=...`). Never paste the key into Godot, the app, a screenshot, GitHub, or this chat.
6. Set `OPENAI_MODEL` to a model identifier that is currently available to your API account and supports the input/output features used by this project. Do not rely on the placeholder/default model name without verifying it against the current API model documentation.
7. Run `npm start`.
8. In the running Mimi app, use `http://127.0.0.1:8080` as the server URL when Godot and Node.js are running on the same computer, then press **Connect**.
9. Introduce an object or choose **Show a photo...**. The app will attempt to send the interaction context and optional image to the AI server.

For Android, `127.0.0.1` points to the phone itself, not your laptop. When testing over the same Wi-Fi, use your laptop's local network IP, for example `http://192.168.1.20:8080`. This is suitable for local testing only; use HTTPS and proper authentication before public deployment.

## Model configuration

The backend's model identifier must match a model currently supported by your API account. Configure it through `OPENAI_MODEL` in the server's `.env` file, and verify that the selected model supports the image-input and structured-response features the backend requests. Model availability and API capabilities can change; do not assume a ChatGPT product model name is also a valid API model identifier.

## Data and privacy

- Discoveries and recent dialogue are intended to be saved under Godot's `user://` application data folder on the device running the app.
- The app may send memory context, recent conversation, the current interaction and an optional selected image to your configured server.
- The sample server is not intended to persist conversation or image data in a database. Processing by the API provider is still subject to that provider's terms and your account settings.
- Use **Clear memory** in the object toolbar to reset Mimi's local discoveries, preferences, experiences and recent conversation.

## Project files

- `scripts/main.gd` — scene, movement, object introductions, photo selection, chat UI and action playback.
- `scripts/mimi_memory.gd` — local learning context.
- `scripts/ai_client.gd` — HTTP request and response handling.
- `assets/character/*.png` — original character poses.
- `server/server.js` — backend and AI decision endpoint.

## Next milestone

Replace pose swapping with continuous 2D skeletal/frame animation and add actual pick-up, put-down and turn-over interactions for objects. Then add voice input, speech generation, mouth animation and Android testing. Do not describe the prototype as finished until these features are implemented and tested.

## System architecture

```mermaid
flowchart TD
    U[User Interaction] <--> G[Godot Character and World]
    G <--> B[AI Backend]
    B <--> L[Language Model]
    B <--> V[Vision and Object Understanding]
    B <--> M[Persistent Memory]
    B <--> S[Speech Recognition and Generation]
    L --> D[Decision and Action Planner]
    D --> G
    G --> A[Expressions, Movement and Object Interaction]
```

The diagram describes the intended architecture. Speech recognition and generation, continuous animation and advanced object interaction are roadmap items, not completed features.
