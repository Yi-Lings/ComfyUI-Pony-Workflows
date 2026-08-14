from .custom_llm_prompt import CustomLLMPromptGenerator


NODE_CLASS_MAPPINGS = {
    "CustomLLMPromptGenerator": CustomLLMPromptGenerator,
}

NODE_DISPLAY_NAME_MAPPINGS = {
    "CustomLLMPromptGenerator": "Custom LLM Prompt Generator",
}

__all__ = ["NODE_CLASS_MAPPINGS", "NODE_DISPLAY_NAME_MAPPINGS"]
