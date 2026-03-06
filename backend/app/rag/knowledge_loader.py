import asyncio
from app.rag.vector_store import vector_store

FITNESS_KNOWLEDGE = [
    {
        "text": "For muscle hypertrophy, perform 3-4 sets of 8-12 repetitions per exercise with rest periods of 60-90 seconds. Focus on progressive overload and reaching near failure.",
        "source": "Workout Science"
    },
    {
        "text": "A standard PPL (Push, Pull, Legs) split involves training pushing muscles (chest, shoulders, triceps) on day 1, pulling muscles (back, biceps) on day 2, and legs (quads, hamstrings, calves) on day 3.",
        "source": "Workout Guides"
    },
    {
        "text": "To lose weight, you must be in a caloric deficit. A safe rate of weight loss is 0.5 to 1 kg per week, which typically requires a deficit of 500-1000 calories per day.",
        "source": "Diet Science"
    },
    {
        "text": "Protein intake should be high during a cut to preserve muscle mass. Aim for 1.6 to 2.2 grams of protein per kilogram of body weight.",
        "source": "Diet Nutrition"
    },
    {
        "text": "A proper pushup starts in a high plank position. Lower your body until your chest nearly touches the floor, keeping your elbows tucked at a 45-degree angle, then push back up. Keep your core tight to prevent your lower back from sagging.",
        "source": "Exercise Form"
    },
    {
        "text": "For a squat, stand with feet shoulder-width apart. Keep your chest up and back straight. Push your hips back and bend your knees as if sitting in a chair. Lower until your thighs are parallel to the floor, then push through your heels to return to the starting position.",
        "source": "Exercise Form"
    }
]

async def load_initial_knowledge():
    print("Loading initial fitness knowledge into vector store...")
    texts = [item["text"] for item in FITNESS_KNOWLEDGE]
    metadatas = [{"source": item["source"]} for item in FITNESS_KNOWLEDGE]
    
    await vector_store.add_texts(texts, metadatas)
    print(f"Successfully loaded {len(texts)} chunks of knowledge.")

if __name__ == "__main__":
    asyncio.run(load_initial_knowledge())
