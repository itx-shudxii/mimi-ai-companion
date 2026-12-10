# Mimi's Little World — AI Prototype v0.2

This is a substantial rebuild of the earlier placeholder prototype. It is designed around the reference videos' small illustrated character, sparse hand-drawn world, physical object interactions, and a real online AI decision loop.

## What is actually included

- An original 12-pose illustrated Mimi character sheet, separated into transparent pose textures. The character is original artwork in a related broad visual direction; it does not copy the TikTok creator's exact asset.
- A sparse illustrated world with a floor line, bench and small environmental marks.
- Mimi moves toward an object, turns side-on, then takes an inspection pose before asking the online AI to decide her reaction.
- Six object introductions: seashell, flower, letter, music box, little toy and smooth stone.
- A **Show a photo** file picker. Mimi's AI can inspect a user-selected image using a vision-capable model. Only the resized image is sent to the configured server; it is not saved into Mimi's local memory.
- A genuine backend request to an OpenAI model. The model chooses Mimi's dialogue, emotional expression, animation/action, noticed details and candidate learning.
- Persistent local memory for discoveries, preferences, experiences and recent dialogue. The app sends this context with future interactions so Mimi can recognize what she has learned.
- The server API key remains in the Node server `.env` file and is not bundled into the Godot project or APK.

## Important limits of this prototype

- This is a working architecture and interaction prototype, **not** the final high-fidelity game. Mimi has a set of discrete illustrated poses rather than continuous skeletal/frame-by-frame animation. Walking is tweened movement; the object actions are not yet physics-based hand/arm manipulation.
- The reference's exact creator character and assets are not copied. This project uses original artwork in a broad chibi/hand-drawn direction.
- The model's response is AI-generated, but it is not consciousness. Memory is a limited local record of facts/preferences/experiences supplied back to the model. It does not guarantee perfect learning or recall.
- AI requires an OpenAI API key and API billing. A ChatGPT subscription does not automatically include API usage.
- No voice input/output, generated voice identity, lip-sync, account sync, APK or device validation are included yet.

## Run Mimi in Godot 4.7.2

1. Extract this ZIP to a new folder.
2. Open Godot Project Manager → Import.
3. Select `project.godot` in this folder, then Import & Edit.
4. Press F5.
5. Without an online server, the scene and character run, but Mimi will tell you the AI brain is not connected. She will **not** fake AI thinking with pre-written object responses.

## Connect Mimi's online brain on Windows

1. Install Node.js 20 or newer.
2. Open a terminal in this project's `server` folder.
3. Run `npm install`.
4. Copy `.env.example` to `.env`.
5. Put your API key in `.env` as `OPENAI_API_KEY=...`. Do not paste it into Godot, the app, a screenshot, or this chat.
6. Run `npm start`.
7. In the running Mimi app, leave the server URL as `http://127.0.0.1:8080` and press **Connect**.
8. Introduce an object or choose **Show a photo...**. Mimi will approach it and then send the object context/photo and memory to the AI server.

For Android, `127.0.0.1` points to the phone itself, not your laptop. When testing over the same Wi-Fi, replace the server URL with your laptop's local network IP, for example `http://192.168.1.20:8080`. This is suitable for local testing only; use HTTPS and proper authentication before any public deployment.

## Model configuration

The default is `gpt-6-luna`, which supports image input and Structured Outputs in the Responses API. The response is constrained to a fixed JSON schema so the game can safely map model choices to supported character expressions and actions. You can change `OPENAI_MODEL` in `.env` to another model that your API account supports. The backend uses the Responses API and the `input_image` image content type.

## Data and privacy

- Discoveries and recent dialogue are saved under Godot's `user://` application data folder on the device running the app.
- The app sends only the memory context, recent conversation, current interaction and optional selected image to your configured server.
- The sample server does not write the conversation or image to a database. Server/provider processing is still subject to the API provider's terms and account settings.
- Use **Clear memory** in the object toolbar to reset Mimi’s local discoveries, preferences, experiences and recent conversation.

## Project files

- `scripts/main.gd` — scene, movement, object introductions, photo selection, chat UI and action playback.
- `scripts/mimi_memory.gd` — persistent local learning context.
- `scripts/ai_client.gd` — HTTP request and response handling.
- `assets/character/*.png` — original character poses.
- `server/server.js` — secure backend and AI decision endpoint.

## Next milestone

Replace pose swapping with continuous 2D skeletal/frame animation and add actual pick-up/put-down/turn-over interactions for objects. Then add voice input, speech generation, mouth animation and Android testing. Do not call the prototype finished until these are implemented and tested.

System Architecture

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

The AI backend is responsible for interpreting interactions, reasoning about unfamiliar objects, retrieving relevant memories and selecting character actions. Godot executes the selected actions through the animation and interaction systems.

Architecture represents the intended system design; not all components are implemented yet.
