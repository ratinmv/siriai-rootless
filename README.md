# SiriAI (Rootless iOS 15 Tweak)

Standalone Apple Intelligence-style glowing border + floating AI prompt bar for **iPod touch 7 (iOS 15.8.8, Dopamine rootless)**.
**No Shortcuts. No API key required.**

## How to get the `.deb` file (no Mac required)
1. Create a new GitHub repository and upload all files from this folder (including `.github/workflows/build.yml`).
2. Go to the **Actions** tab on GitHub.
3. Click the latest **Build Rootless DEB** run and download the `SiriAI-rootless-deb` artifact.
4. Extract the `.deb`, send it to your iPod, and install it with **Sileo**.

## How to open it on your iPod
- **Double-tap the status bar** anywhere in iOS to toggle the glowing border and AI prompt bar.
- Type your question and press **Send**.

## Switching to local Ollama (Windows PC)
Open `Tweak.x` and change:
```objc
static NSString *const kAIEndpoint = @"http://YOUR_PC_IP:11434/v1/chat/completions";
static NSString *const kAIModel = @"llama3.2";
```
Then push to GitHub to auto-build the updated `.deb`.
