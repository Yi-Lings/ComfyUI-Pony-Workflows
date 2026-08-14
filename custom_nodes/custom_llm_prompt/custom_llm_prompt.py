import json
import os
from pathlib import Path
from urllib import error, parse, request


NODE_DIRECTORY = Path(__file__).resolve().parent
CONFIG_PATH = NODE_DIRECTORY / "config.json"
KEY_PATH = NODE_DIRECTORY / "api_key.txt"

SYSTEM_PROMPT = """You are a prompt engineer for Pony Diffusion V6 XL image generation.
Support both text-to-image descriptions and image-to-image edit requests. Convert the user's conversational request into two English prompts that describe the final image, never editing instructions.

Return only one JSON object with exactly these string fields:
{
  "positive_prompt": "...",
  "negative_prompt": "...",
  "assistant_response": "..."
}

Rules:
- positive_prompt must start with: score_9, score_8_up, score_7_up
- Add the most appropriate Pony source/style tags and concise comma-separated visual details.
- Include subject identity, pose, expression, clothing, camera, composition, background, lighting, medium, and style only when relevant.
- If the user refers to a source or reference image, preserve every identity or visual feature they explicitly ask to keep.
- If no source image is referenced, describe a complete standalone scene and do not invent source-image or editing language.
- Do not invent a conflicting visual style; the workflow may append a separate style preset after your output.
- Resolve contradictions using the latest request. Use the context only as supporting reference.
- negative_prompt must start with: score_4, score_3, score_2, score_1, low quality, worst quality
- Add defects and visual elements that conflict with the requested final image.
- assistant_response must be a concise Simplified Chinese summary of the generated visual direction.
- Do not emit markdown fences, analysis, or additional keys.
"""


def _load_config():
    defaults = {
        "base_url": "",
        "model": "",
        "timeout_seconds": 90,
    }
    if not CONFIG_PATH.exists():
        return defaults

    try:
        configured = json.loads(CONFIG_PATH.read_text(encoding="utf-8-sig"))
    except (OSError, json.JSONDecodeError) as exc:
        raise RuntimeError(f"Invalid Custom LLM config: {exc}") from exc

    for key in defaults:
        value = configured.get(key)
        if value not in (None, ""):
            defaults[key] = value
    return defaults


def _read_api_key():
    value = os.environ.get("CUSTOM_LLM_API_KEY", "").strip()
    if value:
        return value

    if KEY_PATH.exists():
        return KEY_PATH.read_text(encoding="utf-8-sig").strip()
    return ""


def _chat_endpoint(base_url):
    parsed = parse.urlsplit(base_url.strip())
    if parsed.scheme not in ("http", "https") or not parsed.hostname:
        raise ValueError("base_url must be an absolute HTTP or HTTPS URL")
    if parsed.username is not None or parsed.password is not None:
        raise ValueError("base_url must not contain user credentials")
    if parsed.query or parsed.fragment:
        raise ValueError("base_url must not contain a query string or fragment")
    try:
        parsed.port
    except ValueError as exc:
        raise ValueError("base_url contains an invalid port") from exc

    path = parsed.path.rstrip("/")
    if not path.endswith("/chat/completions"):
        path = f"{path}/chat/completions"
    return parse.urlunsplit((parsed.scheme, parsed.netloc, path, "", ""))


def _response_content(payload):
    try:
        choice = payload["choices"][0]
    except (KeyError, IndexError, TypeError) as exc:
        raise RuntimeError("Custom LLM response has no choices[0]") from exc

    message = choice.get("message") if isinstance(choice, dict) else None
    content = message.get("content") if isinstance(message, dict) else None
    if content is None and isinstance(choice, dict):
        content = choice.get("text")

    if isinstance(content, list):
        parts = []
        for item in content:
            if isinstance(item, str):
                parts.append(item)
            elif isinstance(item, dict) and isinstance(item.get("text"), str):
                parts.append(item["text"])
        content = "".join(parts)

    if not isinstance(content, str) or not content.strip():
        raise RuntimeError("Custom LLM response content is empty")
    return content.strip()


def _parse_prompt_payload(text):
    candidates = [text.strip()]
    if text.strip().startswith("```"):
        lines = text.strip().splitlines()
        if len(lines) >= 3:
            candidates.append("\n".join(lines[1:-1]).strip())

    start = text.find("{")
    end = text.rfind("}")
    if start != -1 and end > start:
        candidates.append(text[start:end + 1])

    parsed_payload = None
    for candidate in candidates:
        try:
            value = json.loads(candidate)
        except json.JSONDecodeError:
            continue
        if isinstance(value, dict):
            parsed_payload = value
            break

    if parsed_payload is None:
        preview = text.replace("\n", " ")[:500]
        raise RuntimeError(f"Custom LLM did not return valid JSON: {preview}")

    def required_string(*names):
        for name in names:
            value = parsed_payload.get(name)
            if isinstance(value, str) and value.strip():
                return value.strip()
        raise RuntimeError(f"Custom LLM JSON is missing: {names[0]}")

    positive = required_string("positive_prompt", "positive")
    negative = required_string("negative_prompt", "negative")
    assistant = parsed_payload.get("assistant_response", parsed_payload.get("response", "Prompts generated."))
    if not isinstance(assistant, str):
        assistant = str(assistant)
    return positive, negative, assistant.strip()


def _call_chat_completions(base_url, model, description, context, temperature, max_tokens):
    config = _load_config()
    base_url = base_url.strip() or str(config["base_url"]).strip()
    model = model.strip() or str(config["model"]).strip()
    api_key = _read_api_key()

    if not base_url:
        raise ValueError("base_url cannot be empty")
    if not model:
        raise ValueError("model cannot be empty")

    endpoint = _chat_endpoint(base_url)
    user_content = f"Latest image request:\n{description.strip()}"
    if context.strip():
        user_content = f"Conversation context:\n{context.strip()}\n\n{user_content}"

    body = json.dumps(
        {
            "model": model,
            "messages": [
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": user_content},
            ],
            "temperature": temperature,
            "max_tokens": max_tokens,
            "stream": False,
        },
        ensure_ascii=False,
    ).encode("utf-8")

    headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "User-Agent": "ComfyUI-CustomLLMPrompt/1.0",
    }
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"

    timeout_seconds = int(config["timeout_seconds"])
    api_request = request.Request(endpoint, data=body, headers=headers, method="POST")
    try:
        with request.urlopen(api_request, timeout=timeout_seconds) as response:
            response_body = response.read().decode("utf-8")
    except error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:1000]
        if api_key:
            detail = detail.replace(api_key, "[redacted]")
        key_hint = " Configure an API key." if exc.code in (401, 403) else ""
        raise RuntimeError(f"Custom LLM HTTP {exc.code}: {detail}.{key_hint}") from exc
    except error.URLError as exc:
        raise RuntimeError(f"Custom LLM connection failed: {exc.reason}") from exc

    try:
        response_payload = json.loads(response_body)
    except json.JSONDecodeError as exc:
        raise RuntimeError("Custom LLM returned a non-JSON HTTP response") from exc
    return _response_content(response_payload)


class CustomLLMPromptGenerator:
    @classmethod
    def INPUT_TYPES(cls):
        config = _load_config()
        return {
            "required": {
                "description": (
                    "STRING",
                    {
                        "multiline": True,
                        "default": "Keep the same character. Change the pose to running through a rainy neon city at night, cinematic anime illustration.",
                    },
                ),
                "context": ("STRING", {"multiline": True, "default": ""}),
                "api_source": (["OpenAI-compatible API"],),
                "base_url": ("STRING", {"default": str(config["base_url"])}),
                "model": ("STRING", {"default": str(config["model"])}),
                "temperature": ("FLOAT", {"default": 0.4, "min": 0.0, "max": 2.0, "step": 0.05}),
                "max_tokens": ("INT", {"default": 800, "min": 128, "max": 4096, "step": 64}),
            }
        }

    RETURN_TYPES = ("STRING", "STRING", "STRING")
    RETURN_NAMES = ("positive_prompt", "negative_prompt", "assistant_response")
    FUNCTION = "generate"
    CATEGORY = "conditioning/custom_llm"
    DESCRIPTION = "Calls an OpenAI-compatible Chat Completions API and creates Pony V6 XL positive and negative prompts."

    def generate(self, description, context, api_source, base_url, model, temperature, max_tokens):
        if not description.strip():
            raise ValueError("description cannot be empty")
        _ = api_source  # Retained to preserve existing workflow widget positions.

        raw_content = _call_chat_completions(
            base_url,
            model,
            description,
            context,
            temperature,
            max_tokens,
        )
        return _parse_prompt_payload(raw_content)
