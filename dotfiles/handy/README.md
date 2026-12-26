# Local English dictation

Handy transcribes speech locally; llama.cpp translates the transcript using
Qwen3 1.7B (Q4_K_M, about 1.1 GB). Nix downloads the GGUF from
Unsloth's Hugging Face repository at a pinned revision and verifies its SHA-256.
The `handy-translation` user service runs `llama-server` with the model directly
from the Nix store, without a separate model cache or import step.
After the initial Nix build, both stages work offline.

## Setup

Apply Home Manager:

```sh
home-manager switch --flake path:/home/chell/nix#chell
```

Activation applies the managed Handy preferences automatically, restarting Handy
only if those preferences changed and it was running. The translation service
starts automatically. On a fresh machine, launch Handy to complete speech-model
and microphone setup.

The setup preserves other Handy settings and makes a one-time backup at
`~/.local/share/com.pais.handy/settings_store.json.before-translation`.
Handy's settings store stays writable; unrelated preferences and API keys are
preserved. Preferences in `settings.json` are reapplied on every activation.
`handy-translation-setup` can also reapply them without rebuilding.

## Shortcuts

- **Super+Z** or the **microphone key** on MacBook F5: start/stop normal dictation.
- **Super+Shift+Z:** start/stop dictation translated into English.

On an Apple keyboard, Super is the Command key. Output is pasted into the
focused application after the second press.

The speech model must support the spoken language. Automatic language detection
is enabled; Handy's global Whisper translation setting is disabled because
translation is handled by the post-processing shortcut.

## Runtime

llama.cpp runs as a Home Manager user service at `127.0.0.1:11434`, using the CPU.
Handy connects to its OpenAI-compatible API at `http://127.0.0.1:11434/v1`.
The server memory-maps the weights without repacking and uses an 8-bit KV cache
to limit RAM use alongside Handy. It supports a 4096-token context and unloads the model
after ten idle minutes, waking on the next request.
`handy-english` is the served model alias, with temperature zero and reasoning
disabled for translation. The model's embedded chat template is used.

Inspect the service with `journalctl --user -u handy-translation` or
`systemctl --user status handy-translation`.
Model downloads are managed by Nix.
If translation fails, Handy can fall back to the original-language transcript;
check Handy's history/logs and the translation service.
