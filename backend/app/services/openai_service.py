from openai import AsyncOpenAI
from app.core.config import settings
import json

client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)

async def generate_completion(prompt: str, system_prompt: str = "You are a helpful AI fitness assistant.", model: str = "gpt-4o-mini") -> str:
    response = await client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": prompt}
        ],
        temperature=0.7
    )
    return response.choices[0].message.content

async def generate_tool_completion(messages: list, tools: list, model: str = "gpt-4o-mini") -> dict:
    response = await client.chat.completions.create(
        model=model,
        messages=messages,
        tools=tools,
        tool_choice="auto",
        temperature=0.7
    )
    return response.choices[0].message

async def generate_embedding(text: str, model: str = "text-embedding-3-small") -> list[float]:
    response = await client.embeddings.create(
        model=model,
        input=text
    )
    return response.data[0].embedding

async def analyze_food_image_with_vision(base64_image: str) -> dict:
    prompt = (
        "You are an expert nutritionist AI. The user has uploaded an image of their meal. "
        "Analyze ALL the food items visible on the plate. "
        "Calculate the estimated aggregated nutritional value for the ENTIRE meal. "
        "Return the result STRICTLY as a JSON object matching this schema exactly:\n"
        "{\n"
        '  "food_name": "Comma separated list of all detected main items (e.g. Grilled Chicken, Brown Rice, Broccoli)",\n'
        '  "calories": Total integer calories,\n'
        '  "protein_g": Total float protein in grams,\n'
        '  "carbs_g": Total float carbs in grams,\n'
        '  "fats_g": Total float fats in grams\n'
        "}\n\n"
        "Do NOT wrap the JSON in Markdown formatting like ```json ... ```. Output ONLY the raw JSON string."
    )

    response = await client.chat.completions.create(
        model="gpt-4o",
        messages=[
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": f"data:image/jpeg;base64,{base64_image}"
                        }
                    }
                ]
            }
        ],
        max_tokens=300
    )
    
    result_text = response.choices[0].message.content.strip()
    
    # Clean possible markdown
    if result_text.startswith("```json"):
        result_text = result_text[7:]
    if result_text.endswith("```"):
        result_text = result_text[:-3]
        
    return json.loads(result_text.strip())

async def search_food_nutrition(food_query: str) -> list[dict]:
    prompt = (
        f"You are a highly accurate nutritional database. The user is searching for: '{food_query}'. "
        "Provide 3 to 5 realistic variations or common portion sizes for this food. "
        "Strictly return a JSON array of objects matching this schema:\n"
        "[\n"
        "  {\n"
        '    "food_name": "Name (e.g., Chicken Breast - 100g, or Cooked White Rice - 1 cup)",\n'
        '    "calories": integer,\n'
        '    "protein_g": float,\n'
        '    "carbs_g": float,\n'
        '    "fats_g": float\n'
        "  }\n"
        "]\n\n"
        "Do NOT wrap the output in Markdown blocks. Return ONLY the raw JSON array."
    )

    response = await client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[
            {"role": "system", "content": "You are a factual nutrition calculator."},
            {"role": "user", "content": prompt}
        ],
        temperature=0.3,
        max_tokens=500
    )
    
    result_text = response.choices[0].message.content.strip()
    
    # Clean possible markdown
    if result_text.startswith("```json"):
        result_text = result_text[7:]
    if result_text.endswith("```"):
        result_text = result_text[:-3]
        
    return json.loads(result_text.strip())
