import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from prompt_templates import LINKEDIN_PROMPT_TEMPLATE
import os

# Model configuration
MODEL_ID = os.getenv("MODEL_ID", "TinyLlama/TinyLlama-1.1B-Chat-v1.0")


# Global variables for lazy loading
_tokenizer = None
_model = None

def get_model_and_tokenizer():
    global _tokenizer, _model
    
    if _model is None:
        print(f"🚀 Loading model: {MODEL_ID}...")

        _tokenizer = AutoTokenizer.from_pretrained(MODEL_ID)

        if _tokenizer.pad_token is None:
            _tokenizer.pad_token = _tokenizer.eos_token

        _model = AutoModelForCausalLM.from_pretrained(
            MODEL_ID,
            torch_dtype=torch.float32,
            device_map="cpu"
        )

        _model.eval()
        print("✅ Model loaded successfully!")

    return _tokenizer, _model


def translate_to_linkedin(text: str) -> str:
    tokenizer, model = get_model_and_tokenizer()

    prompt = LINKEDIN_PROMPT_TEMPLATE.format(input=text)

    device = next(model.parameters()).device
    inputs = tokenizer(prompt, return_tensors="pt").to(device)

    with torch.no_grad():
        outputs = model.generate(
            **inputs,
            max_new_tokens=200,
            temperature=0.7,
            top_p=0.9,
            do_sample=True,
            pad_token_id=tokenizer.eos_token_id
        )

    input_length = inputs["input_ids"].shape[1]
    generated_tokens = outputs[0][input_length:]

    result = tokenizer.decode(generated_tokens, skip_special_tokens=True)

    return result.strip()