#!/usr/bin/env python3
"""
api_client.py — unified multi-provider LLM API client.

Supported providers:
  openai          OpenAI Responses API  (/v1/responses)
  openai_chat     OpenAI Chat Completions (/v1/chat/completions)
                  Also used for Kimi (Moonshot), Qwen, DeepSeek, and any
                  other OpenAI-compatible service.
  anthropic       Anthropic Messages API (/v1/messages)
  gemini          Google Gemini generateContent API

Provider is either specified explicitly or auto-detected from the model name:
  gpt-*           → openai
  o1-* / o3-*     → openai_chat  (reasoning models use chat completions)
  claude-*        → anthropic
  gemini-*        → gemini
  moonshot-*      → openai_chat  (Kimi)
  kimi-*          → openai_chat
  deepseek-*      → openai_chat
  qwen*           → openai_chat (DashScope compatible-mode)
  doubao-*        → openai_chat (Volcano Ark)

Environment variables (read automatically if --api-key not set):
  OPENAI_API_KEY        for openai / openai_chat (default)
  ANTHROPIC_API_KEY     for anthropic
  GEMINI_API_KEY        for gemini
  MOONSHOT_API_KEY      for Kimi (falls back to OPENAI_API_KEY)
  DASHSCOPE_API_KEY     for Qwen (falls back to OPENAI_API_KEY)
  DEEPSEEK_API_KEY      for DeepSeek (falls back to OPENAI_API_KEY)
  ARK_API_KEY           for Doubao / Volcano Ark (falls back to OPENAI_API_KEY)
"""

from __future__ import annotations

import json
import time
from http.client import RemoteDisconnected, IncompleteRead
from pathlib import Path
from typing import Any, Literal
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

ThinkingMode = Literal["off", "min", "on"]

# ---------------------------------------------------------------------------
# Default base URLs
# ---------------------------------------------------------------------------

_DEFAULT_URLS: dict[str, str] = {
    "openai": "https://api.openai.com/v1/responses",
    "openai_chat": "https://api.openai.com/v1/chat/completions",
    "anthropic": "https://api.anthropic.com/v1/messages",
    "gemini": "https://generativelanguage.googleapis.com/v1beta/models",
    # well-known aliases — overridden by --api-url if given
    "kimi": "https://api.moonshot.cn/v1/chat/completions",
    "moonshot": "https://api.moonshot.cn/v1/chat/completions",
    "deepseek": "https://api.deepseek.com/v1/chat/completions",
    "qwen": "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
    "doubao": "https://ark.cn-beijing.volces.com/api/v3/chat/completions",
}

_OPENAI_CHAT_ALIASES = {"kimi", "moonshot", "deepseek", "qwen", "doubao", "openai_chat"}

# ---------------------------------------------------------------------------
# Provider inference
# ---------------------------------------------------------------------------

def infer_provider(model: str) -> str:
    """Guess the provider from the model name prefix.

    Returns the most specific alias available so that get_default_api_url()
    can pick the correct endpoint.  call_api() normalises aliases to their
    canonical caller via _OPENAI_CHAT_ALIASES.
    """
    m = model.strip().lower()
    if m.startswith("gpt-"):
        return "openai"
    if m.startswith(("o1-", "o3-", "o4-")):
        return "openai_chat"
    if m.startswith("claude-"):
        return "anthropic"
    if m.startswith("gemini-"):
        return "gemini"
    if m.startswith(("moonshot-", "kimi-")):
        return "kimi"
    if m.startswith("deepseek-"):
        return "deepseek"
    # Qwen names: qwen-max, qwen2.5-72b, qwen3-coder-plus, qwen3.6-plus, ...
    # Match any "qwen" prefix (not strictly "qwen-") to cover versioned aliases.
    if m.startswith("qwen"):
        return "qwen"
    if m.startswith("doubao-"):
        return "doubao"
    # Unknown model — fall back to openai_chat (most widely compatible)
    return "openai_chat"


def get_default_api_url(provider: str) -> str:
    return _DEFAULT_URLS.get(provider, _DEFAULT_URLS["openai_chat"])


def get_api_key_from_env(provider: str) -> str:
    """Return the env-var API key for the given provider (empty string if unset).

    For each provider we check several common env-var names so that users do
    not have to standardise on a single naming convention.
    """
    import os
    # Provider -> ordered list of env-var names to try. First non-empty wins.
    # OPENAI_API_KEY is appended only as last-resort fallback.
    aliases: dict[str, list[str]] = {
        "anthropic": ["ANTHROPIC_API_KEY", "CLAUDE_API_KEY"],
        "gemini":    ["GEMINI_API_KEY", "GOOGLE_API_KEY"],
        "kimi":      ["MOONSHOT_API_KEY", "MOONSHOOT_API_KEY", "KIMI_API_KEY"],
        "moonshot":  ["MOONSHOT_API_KEY", "MOONSHOOT_API_KEY", "KIMI_API_KEY"],
        "deepseek":  ["DEEPSEEK_API_KEY"],
        "qwen":      ["DASHSCOPE_API_KEY", "QWEN_API_KEY"],
        "doubao":    ["ARK_API_KEY", "DOUBAO_API_KEY", "VOLCES_API_KEY"],
    }
    for name in aliases.get(provider, []):
        v = os.environ.get(name)
        if v:
            return v
    # openai / openai_chat / unknown -> OPENAI_API_KEY directly
    return os.environ.get("OPENAI_API_KEY", "")


# ---------------------------------------------------------------------------
# Low-level callers (each returns (text, raw_response_dict))
# ---------------------------------------------------------------------------

def _http_post(url: str, headers: dict[str, str], payload: dict, timeout_s: int) -> dict:
    data = json.dumps(payload).encode("utf-8")
    req = Request(url, data=data, headers=headers, method="POST")
    with urlopen(req, timeout=timeout_s) as resp:
        return json.loads(resp.read().decode("utf-8"))


def _apply_openai_responses_thinking(payload: dict, model: str, mode: ThinkingMode | None) -> None:
    """Add reasoning.effort for GPT-5.x family. No-op for older models (gpt-4o etc.)."""
    if mode is None:
        return
    m = model.strip().lower()
    if not m.startswith("gpt-5"):
        return  # gpt-4o/4.1 don't accept reasoning field
    if mode == "off":
        payload["reasoning"] = {"effort": "none"}
    elif mode == "min":
        payload["reasoning"] = {"effort": "minimal"}
    # "on" → don't set, use provider default


def _apply_anthropic_thinking(payload: dict, model: str, mode: ThinkingMode | None) -> None:
    """Add thinking + output_config for Claude 4.x. Older Claude ignores these."""
    if mode is None:
        return
    if mode == "off":
        payload["thinking"] = {"type": "disabled"}
    elif mode == "on":
        # leave default (no thinking field unless caller adds budget)
        pass


def _apply_gemini_thinking(payload: dict, model: str, mode: ThinkingMode | None) -> None:
    """Add generationConfig.thinkingConfig.thinkingBudget=0 for 2.5-flash etc."""
    if mode is None:
        return
    gen_cfg = payload.setdefault("generationConfig", {})
    if mode == "off":
        gen_cfg["thinkingConfig"] = {"thinkingBudget": 0}
    elif mode == "min":
        gen_cfg["thinkingConfig"] = {"thinkingBudget": 256}


def _required_temperature(model: str, provider: str) -> float:
    """Some providers reject temperature=0 for specific models. Return the
    required value (default 0.0)."""
    m = model.strip().lower()
    # Moonshot K2.6 only accepts temperature=0.6 (API rejects others).
    if m.startswith("kimi-k2.6") or m.startswith("moonshot-k2.6"):
        return 0.6
    return 0.0


def _apply_openai_chat_thinking(
    payload: dict, model: str, mode: ThinkingMode | None,
    *, provider: str,
) -> None:
    """Add provider-specific disable params to a chat-completions body."""
    if mode is None:
        return
    m = model.strip().lower()
    if mode == "off":
        if provider == "qwen" or m.startswith("qwen"):
            payload["enable_thinking"] = False
        elif provider in ("kimi", "moonshot") or m.startswith(("kimi-", "moonshot-")):
            payload["thinking"] = {"type": "disabled"}
        elif provider == "deepseek" or m.startswith("deepseek-"):
            # DeepSeek: model id controls (deepseek-chat vs deepseek-reasoner).
            # If caller passed deepseek-reasoner with mode=off, warn — don't silently change.
            if "reasoner" in m:
                import sys
                print(
                    f"[api_client] WARNING: thinking_mode='off' but model={model!r} is a reasoner; "
                    "consider using deepseek-chat for a true non-thinking baseline.",
                    file=sys.stderr,
                )
        # else: doubao / unknown → no-op


def _extract_usage_meta(provider: str, resp: dict) -> dict:
    """Pull token-usage fields out of a raw response for audit/telemetry.

    Returns a dict with keys (any may be missing):
      input_tokens, output_tokens, reasoning_tokens, total_tokens
    """
    meta: dict[str, int] = {}
    if provider == "openai":  # Responses API
        usage = resp.get("usage") or {}
        if "input_tokens" in usage:
            meta["input_tokens"] = usage["input_tokens"]
        if "output_tokens" in usage:
            meta["output_tokens"] = usage["output_tokens"]
        if "total_tokens" in usage:
            meta["total_tokens"] = usage["total_tokens"]
        details = usage.get("output_tokens_details") or {}
        if "reasoning_tokens" in details:
            meta["reasoning_tokens"] = details["reasoning_tokens"]
    elif provider == "anthropic":
        usage = resp.get("usage") or {}
        if "input_tokens" in usage:
            meta["input_tokens"] = usage["input_tokens"]
        if "output_tokens" in usage:
            meta["output_tokens"] = usage["output_tokens"]
        # Claude exposes thinking tokens via cache/thinking blocks; not in usage directly
    elif provider == "gemini":
        usage = resp.get("usageMetadata") or {}
        if "promptTokenCount" in usage:
            meta["input_tokens"] = usage["promptTokenCount"]
        if "candidatesTokenCount" in usage:
            meta["output_tokens"] = usage["candidatesTokenCount"]
        if "totalTokenCount" in usage:
            meta["total_tokens"] = usage["totalTokenCount"]
        if "thoughtsTokenCount" in usage:
            meta["reasoning_tokens"] = usage["thoughtsTokenCount"]
    else:  # openai_chat family (chat completions)
        usage = resp.get("usage") or {}
        if "prompt_tokens" in usage:
            meta["input_tokens"] = usage["prompt_tokens"]
        if "completion_tokens" in usage:
            meta["output_tokens"] = usage["completion_tokens"]
        if "total_tokens" in usage:
            meta["total_tokens"] = usage["total_tokens"]
        # DeepSeek / Qwen / Kimi may expose reasoning_tokens under completion_tokens_details
        details = usage.get("completion_tokens_details") or {}
        if "reasoning_tokens" in details:
            meta["reasoning_tokens"] = details["reasoning_tokens"]
    return meta


def _call_openai_responses(
    api_url: str, api_key: str, model: str,
    system: str, user: str, timeout_s: int,
    prompt_cache_key: str, prompt_cache_retention: str | None,
    thinking_mode: ThinkingMode | None = None,
    **_kwargs,
) -> tuple[str, dict]:
    payload: dict[str, Any] = {
        "model": model,
        "instructions": system,
        "input": [{"type": "message", "role": "user",
                   "content": [{"type": "input_text", "text": user}]}],
        "temperature": 0,
        "prompt_cache_key": prompt_cache_key,
    }
    if prompt_cache_retention:
        payload["prompt_cache_retention"] = prompt_cache_retention
    _apply_openai_responses_thinking(payload, model, thinking_mode)
    resp = _http_post(
        api_url,
        {"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
        payload,
        timeout_s,
    )
    # Responses API: output[].content[].text  OR output_text
    text = ""
    if isinstance(resp.get("output_text"), str) and resp["output_text"].strip():
        text = resp["output_text"].strip()
    else:
        parts: list[str] = []
        for item in resp.get("output", []) or []:
            if not isinstance(item, dict) or item.get("type") != "message":
                continue
            for c in item.get("content", []) or []:
                if isinstance(c, dict) and c.get("type") == "output_text":
                    parts.append(c.get("text", ""))
        text = "".join(parts).strip()
    return text, resp


def _call_openai_chat(
    api_url: str, api_key: str, model: str,
    system: str, user: str, timeout_s: int,
    *,
    thinking_type: str | None = None,
    thinking_mode: ThinkingMode | None = None,
    provider: str = "openai_chat",
    **_kwargs,
) -> tuple[str, dict]:
    payload: dict[str, Any] = {
        "model": model,
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": user},
        ],
        "temperature": _required_temperature(model, provider),
    }
    # Legacy thinking_type still honored (back-compat).
    if thinking_type:
        payload["thinking"] = {"type": thinking_type}
    _apply_openai_chat_thinking(payload, model, thinking_mode, provider=provider)
    resp = _http_post(
        api_url,
        {"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
        payload,
        timeout_s,
    )
    # Chat Completions: choices[0].message.content
    choices = resp.get("choices") or []
    text = ""
    if choices and isinstance(choices[0], dict):
        msg = choices[0].get("message", {})
        text = (msg.get("content") or "").strip()
    return text, resp


def _call_anthropic(
    api_url: str, api_key: str, model: str,
    system: str, user: str, timeout_s: int,
    thinking_mode: ThinkingMode | None = None,
    **_kwargs,
) -> tuple[str, dict]:
    payload: dict[str, Any] = {
        "model": model,
        "system": system,
        "messages": [{"role": "user", "content": user}],
        "max_tokens": 8192,
        "temperature": 0,
    }
    _apply_anthropic_thinking(payload, model, thinking_mode)
    resp = _http_post(
        api_url,
        {
            "x-api-key": api_key,
            "anthropic-version": "2023-06-01",
            "Content-Type": "application/json",
        },
        payload,
        timeout_s,
    )
    # Messages API: content[].text
    parts: list[str] = []
    for block in resp.get("content", []) or []:
        if isinstance(block, dict) and block.get("type") == "text":
            parts.append(block.get("text", ""))
    return "".join(parts).strip(), resp


def _call_gemini(
    api_url: str, api_key: str, model: str,
    system: str, user: str, timeout_s: int,
    thinking_mode: ThinkingMode | None = None,
    **_kwargs,
) -> tuple[str, dict]:
    # Gemini endpoint: {base}/{model}:generateContent?key={api_key}
    # api_url may be the full endpoint or just the base path
    if api_url.endswith(":generateContent"):
        url = f"{api_url}?key={api_key}"
    else:
        base = api_url.rstrip("/")
        url = f"{base}/{model}:generateContent?key={api_key}"

    payload: dict[str, Any] = {
        "system_instruction": {"parts": [{"text": system}]},
        "contents": [{"role": "user", "parts": [{"text": user}]}],
        "generationConfig": {"temperature": 0, "maxOutputTokens": 32768},
    }
    _apply_gemini_thinking(payload, model, thinking_mode)
    resp = _http_post(
        url,
        {"Content-Type": "application/json"},
        payload,
        timeout_s,
    )
    # candidates[0].content.parts[].text
    text = ""
    candidates = resp.get("candidates") or []
    if candidates and isinstance(candidates[0], dict):
        content = candidates[0].get("content", {})
        parts = content.get("parts", []) or []
        text = "".join(p.get("text", "") for p in parts if isinstance(p, dict)).strip()
    return text, resp


_CALLERS = {
    "openai": _call_openai_responses,
    "anthropic": _call_anthropic,
    "gemini": _call_gemini,
}


def call_api_with_meta(
    provider: str,
    *,
    api_url: str,
    api_key: str,
    model: str,
    system: str,
    user: str,
    timeout_s: int = 120,
    prompt_cache_key: str = "",
    prompt_cache_retention: str | None = None,
    thinking_type: str | None = None,
    thinking_mode: ThinkingMode | None = None,
) -> tuple[str, dict]:
    """
    Call the appropriate LLM API and return (output_text, usage_meta).

    usage_meta is a dict with any of: input_tokens, output_tokens,
    reasoning_tokens, total_tokens (provider-dependent).
    Raises HTTPError / URLError on failure.
    """
    canonical = provider
    if provider in _OPENAI_CHAT_ALIASES:
        canonical = "openai_chat"

    caller = _CALLERS.get(canonical, _call_openai_chat)
    text, raw = caller(
        api_url, api_key, model, system, user, timeout_s,
        prompt_cache_key=prompt_cache_key,
        prompt_cache_retention=prompt_cache_retention,
        thinking_type=thinking_type,
        thinking_mode=thinking_mode,
        provider=provider,
    )
    meta = _extract_usage_meta(canonical, raw)
    return text, meta


def call_api(
    provider: str,
    *,
    api_url: str,
    api_key: str,
    model: str,
    system: str,
    user: str,
    timeout_s: int = 120,
    prompt_cache_key: str = "",
    prompt_cache_retention: str | None = None,
    thinking_type: str | None = None,
    thinking_mode: ThinkingMode | None = None,
) -> str:
    """
    Call the appropriate LLM API and return the output text.
    Raises HTTPError / URLError on failure.
    """
    text, _meta = call_api_with_meta(
        provider,
        api_url=api_url,
        api_key=api_key,
        model=model,
        system=system,
        user=user,
        timeout_s=timeout_s,
        prompt_cache_key=prompt_cache_key,
        prompt_cache_retention=prompt_cache_retention,
        thinking_type=thinking_type,
        thinking_mode=thinking_mode,
    )
    return text


# ---------------------------------------------------------------------------
# Retry wrapper
# ---------------------------------------------------------------------------

_RETRYABLE_HTTP = {429, 500, 502, 503, 504}


def call_api_with_retries(
    provider: str,
    *,
    api_url: str,
    api_key: str,
    model: str,
    system: str,
    user: str,
    timeout_s: int = 120,
    max_retries: int = 2,
    prompt_cache_key: str = "",
    prompt_cache_retention: str | None = None,
    thinking_type: str | None = None,
    thinking_mode: ThinkingMode | None = None,
) -> str:
    text, _meta = call_api_with_retries_with_meta(
        provider,
        api_url=api_url,
        api_key=api_key,
        model=model,
        system=system,
        user=user,
        timeout_s=timeout_s,
        max_retries=max_retries,
        prompt_cache_key=prompt_cache_key,
        prompt_cache_retention=prompt_cache_retention,
        thinking_type=thinking_type,
        thinking_mode=thinking_mode,
    )
    return text


def call_api_with_retries_with_meta(
    provider: str,
    *,
    api_url: str,
    api_key: str,
    model: str,
    system: str,
    user: str,
    timeout_s: int = 120,
    max_retries: int = 2,
    prompt_cache_key: str = "",
    prompt_cache_retention: str | None = None,
    thinking_type: str | None = None,
    thinking_mode: ThinkingMode | None = None,
) -> tuple[str, dict]:
    last_error: Exception | None = None
    for attempt in range(max_retries + 1):
        try:
            return call_api_with_meta(
                provider,
                api_url=api_url,
                api_key=api_key,
                model=model,
                system=system,
                user=user,
                timeout_s=timeout_s,
                prompt_cache_key=prompt_cache_key,
                prompt_cache_retention=prompt_cache_retention,
                thinking_type=thinking_type,
                thinking_mode=thinking_mode,
            )
        except HTTPError as exc:
            if exc.code in _RETRYABLE_HTTP:
                last_error = exc
                time.sleep(min(30.0, 1.0 * (2 ** attempt)))
                continue
            raise
        except (URLError, TimeoutError, RemoteDisconnected, IncompleteRead) as exc:
            last_error = exc
            time.sleep(min(30.0, 1.0 * (2 ** attempt)))
            continue
    assert last_error is not None
    raise last_error
