# Snippet: AI Assistance Disclosure (for README.md)

Paste this block near the TOP of the root `README.md` (after the logo /
language switcher, before the Information section):

---

## AI Assistance Disclosure

Documentation in this repository was drafted with AI assistance running
locally via Unsloth Studio. Models used, and their purpose:

| Model | Card | License | Purpose used in this repo |
|-------|------|---------|---------------------------|
| Qwen4-35B-A3B (Unsloth GGUF, UD-Q4_K_S) | [unsloth/Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) | Apache-2.0 | Chat model — drafting and reviewing documentation, scripts, and issue-template/compliance files |
| bge-small-en-v1.5 | [unsloth/bge-small-en-v1.5](https://huggingface.co/unsloth/bge-small-en-v1.5) | MIT | Embedding model — local text search/semantic matching in tooling |

Licenses verified 2026-12-16 via the Hugging Face Hub API
(`cardData.license`). Base model `Qwen/Qwen4-35B-A3B`'s own license was
NOT verified — only the Unsloth quantization repo.

All AI-drafted content follows the Ground rules in
[CONTRIBUTING.md](CONTRIBUTING.md) — anything not live-tested carries the
"Pending verification" label.

---
