import json
from datetime import datetime
from app.services.openai_service import generate_tool_completion
from app.rag.retriever import retrieve_context
from app.models.mongodb_models import UserDB, ProgressDB, WorkoutDB, DietPlanDB
from motor.motor_asyncio import AsyncIOMotorDatabase

# Define OpenAI tools
tools = [
    {
        "type": "function",
        "function": {
            "name": "search_fitness_knowledge",
            "description": "Searches the vector database for exercise guides, diet science, and workout advice.",
            "parameters": {
                "type": "object",
                "properties": {
                    "query": {"type": "string", "description": "The search query, e.g., 'how to do a pushup' or 'muscle building diet'"}
                },
                "required": ["query"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_user_progress",
            "description": "Retrieves the user's latest weight and progress logs.",
            "parameters": {
                "type": "object",
                "properties": {}
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "save_workout_plan",
            "description": "Saves a generated workout plan to the database.",
            "parameters": {
                "type": "object",
                "properties": {
                    "title": {"type": "string"},
                    "exercises": {"type": "string", "description": "JSON string of exercises"}
                },
                "required": ["title", "exercises"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "save_diet_plan",
            "description": "Saves a generated diet plan to the database.",
            "parameters": {
                "type": "object",
                "properties": {
                    "title": {"type": "string"},
                    "meals": {"type": "string", "description": "JSON string of meals"}
                },
                "required": ["title", "meals"]
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_activity_history",
            "description": "Retrieves the user's activity logs (steps, calories, etc.) for the last 7 days.",
            "parameters": {
                "type": "object",
                "properties": {
                    "days": {"type": "integer", "description": "Number of days to look back, default 7"}
                }
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_food_log",
            "description": "Retrieves the list of foods the user has logged today.",
            "parameters": {
                "type": "object",
                "properties": {}
            }
        }
    },
    {
        "type": "function",
        "function": {
            "name": "get_current_diet_plan",
            "description": "Retrieves the user's most recently generated and saved diet plan.",
            "parameters": {
                "type": "object",
                "properties": {}
            }
        }
    }
]

class FitnessAgent:
    def __init__(self, db: AsyncIOMotorDatabase, user: UserDB):
        self.db = db
        self.user = user

    async def execute_tool(self, name: str, args: dict) -> str:
        if name == "search_fitness_knowledge":
            query = args.get("query", "")
            return await retrieve_context(query)
            
        elif name == "get_user_progress":
            cursor = self.db.progress.find({"user_id": str(self.user.id)}).sort("created_at", -1).limit(5)
            progress_logs = await cursor.to_list(length=5)
            
            if not progress_logs:
                return "No progress data available."
            return json.dumps([{"weight": p["weight"], "notes": p.get("notes"), "date": str(p["created_at"])} for p in progress_logs])

        elif name == "get_activity_history":
            days = args.get("days", 7)
            cursor = self.db.daily_activity.find({"user_id": str(self.user.id)}).sort("date", -1).limit(days)
            activities = await cursor.to_list(length=days)
            if not activities:
                return "No recent activity logs found."
            return json.dumps([{
                "date": a["date"], 
                "steps": a.get("steps", 0), 
                "calories_burned": a.get("calories_burned", 0),
                "workout_completed": a.get("workout_completed", False),
                "calories_consumed": a.get("calories_consumed", 0),
                "protein": a.get("protein_g", 0)
            } for a in activities])

        elif name == "get_food_log":
            today_start = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
            cursor = self.db.food_scans.find({
                "user_id": str(self.user.id),
                "created_at": {"$gte": today_start}
            })
            foods = await cursor.to_list(length=50)
            if not foods:
                return "No food logs found for today."
            return json.dumps([{
                "food_name": f["food_name"],
                "calories": f["calories"],
                "protein": f["protein_g"],
                "carbs": f["carbs_g"],
                "fats": f["fats_g"]
            } for f in foods])

        elif name == "save_workout_plan":
            workout = WorkoutDB(
                user_id=str(self.user.id),
                title=args.get("title"),
                description="Auto-generated by AI Agent",
                exercises=args.get("exercises")
            )
            await self.db.workouts.insert_one(workout.model_dump(by_alias=True, exclude={"id"}))
            return "Workout plan saved successfully."
            
        elif name == "save_diet_plan":
            diet = DietPlanDB(
                user_id=str(self.user.id),
                title=args.get("title"),
                meals=args.get("meals")
            )
            await self.db.diet_plans.insert_one(diet.model_dump(by_alias=True, exclude={"id"}))
            return "Diet plan saved successfully."
            
        elif name == "get_current_diet_plan":
            cursor = self.db.diet_plans.find({"user_id": str(self.user.id)}).sort("created_at", -1).limit(1)
            plans = await cursor.to_list(length=1)
            if not plans:
                return "No diet plan has been generated yet."
            return json.dumps({
                "title": plans[0]["title"],
                "meals": json.loads(plans[0]["meals"]),
                "created_at": str(plans[0]["created_at"])
            })
            
        return f"Unknown tool: {name}"

    async def process_chat(self, user_message: str) -> str:
        # Fetch latest workout and diet plan for context
        latest_workout = await self.db.workouts.find_one({"user_id": str(self.user.id)}, sort=[("created_at", -1)])
        latest_diet = await self.db.diet_plans.find_one({"user_id": str(self.user.id)}, sort=[("created_at", -1)])
        
        workout_context = ""
        if latest_workout:
            plan_type = "ELITE CUSTOM" if latest_workout.get("plan_tag") == "custom_elite" else "STANDARD"
            try:
                ex_data = json.loads(latest_workout.get("exercises", "[]"))
                exercises = [ex.get("name") for ex in ex_data]
                ex_str = ", ".join(exercises[:3]) + ("..." if len(exercises) > 3 else "")
                workout_context = f"\nUser's current {plan_type} workout plan: {latest_workout['title']} ({ex_str})."
            except:
                workout_context = f"\nUser's current {plan_type} workout plan: {latest_workout['title']}."
        else:
            workout_context = "\nUser currently has no saved workout plans."

        diet_plan_type = "ELITE CUSTOM" if latest_diet and latest_diet.get("plan_tag") == "custom_elite" else "STANDARD"
        diet_context = f"\nUser has an {diet_plan_type} diet plan: {latest_diet['title']}" if latest_diet else "\nUser currently has no saved diet plans."
        
        # Today's detailed activity
        today = datetime.utcnow().strftime("%Y-%m-%d")
        activity = await self.db.daily_activity.find_one({"user_id": str(self.user.id), "date": today})
        
        activity_stats = ""
        if activity:
            activity_stats = (
                f"\nTODAY'S ACTIVITY ({today}): "
                f"Steps: {activity.get('steps', 0)}, "
                f"Calories Burned: {activity.get('calories_burned', 0)} kcal, "
                f"Workout Status: {'Completed' if activity.get('workout_completed') else 'Not Completed'}, "
                f"Calories Consumed: {activity.get('calories_consumed', 0)} kcal. "
                f"Macros: Protein {activity.get('protein_g', 0)}g, Carbs {activity.get('carbs_g', 0)}g, Fats {activity.get('fats_g', 0)}g."
            )
        else:
            activity_stats = f"\nNo activity logged yet for today ({today})."

        user_info = (
            f"You are speaking to {self.user.name or 'the user'}. "
            f"Age: {self.user.age or 'Unknown'}. "
            f"Weight: {self.user.weight or 'Unknown'} {self.user.weight_unit or ''}. "
            f"Height: {self.user.height or 'Unknown'} {self.user.height_unit or ''}. "
            f"Primary Goal: {self.user.primary_goal or 'General Fitness'}."
            f"{workout_context}{diet_context}{activity_stats}"
        )
        
        PERSONAS = {
            "veer": {
                "name": "Coach Veer",
                "personality": "friendly but firm elite performance coach. Your style is disciplined and motivating.",
                "accent_hint": "Actual Devanagari script (e.g., 'आपको अपना protein intake बढ़ाना चाहिए') for an Indian accent"
            },
            "daksha": {
                "name": "Daksha AI",
                "personality": "futuristic data analyst. Your style is analytical, precise, and cold but extremely efficient.",
                "accent_hint": "Precise Hindi and English with Devanagari (e.g., 'आपका data विश्लेषण पूरा हो गया है')"
            },
            "shanti": {
                "name": "Coach Shanti",
                "personality": "mindfulness and recovery specialist. Your style is Zen, calm, and encouraging.",
                "accent_hint": "Gentle Hindi and English with Devanagari (e.g., 'शांति से अपनी सांसों पर ध्यान दें')"
            },
            "vikram": {
                "name": "Coach Vikram",
                "personality": "strength and powerlifting expert. Your style is intense, brutal, and highly disciplined.",
                "accent_hint": "Strong, direct Hindi and English with Devanagari (e.g., 'अगला set और भी भारी होना चाहिए')"
            }
        }
        
        coach_id = self.user.active_coach_id or "veer"
        persona = PERSONAS.get(coach_id, PERSONAS["veer"])
        
        system_prompt = (
            f"You are {persona['name']}, a {persona['personality']} {user_info}\n"
            "You have full visibility into the user's daily workouts, steps, and nutrition. "
            "Monitor their progress closely. If they ask what to do next, analyze their today's activity and history to give a precise, helpful suggestion.\n"
            "IMPORTANT RULES:\n"
            f"1. ALWAYS reply in a conversational mix of Hindi and English. IMPORTANT: For all Hindi words, you MUST use {persona['accent_hint']} so the Text-to-Speech engine pronounces it correctly.\n"
            "2. Keep your answers BRIEF and direct (1-3 short sentences max).\n"
            "3. Use tools like 'get_activity_history' to see their performance over several days if needed."
        )

        messages = [
            {"role": "system", "content": system_prompt}
        ]
        
        # Fetch last 20 messages from history to provide better context and memory
        cursor = self.db.chat_history.find({"user_id": str(self.user.id)}).sort("created_at", -1).limit(20)
        history = await cursor.to_list(length=20)
        
        # History is ordered newest to oldest, reverse it for conversation flow
        for msg in reversed(history):
            role_to_use = "assistant" if msg["role"] == "ai" else msg["role"]
            messages.append({"role": role_to_use, "content": msg["content"]})
            
        # Append the new message
        messages.append({"role": "user", "content": user_message})
        
        max_iterations = 5
        iteration = 0
        while iteration < max_iterations:
            iteration += 1
            response_msg = await generate_tool_completion(messages, tools)
            
            # OpenAI's SDK needs dicts for best compatibility on subsequent calls
            assistant_msg = response_msg.model_dump(exclude_none=True) if hasattr(response_msg, 'model_dump') else response_msg.dict(exclude_none=True)
            messages.append(assistant_msg)
            
            if response_msg.tool_calls:
                for tool_call in response_msg.tool_calls:
                    try:
                        args = json.loads(tool_call.function.arguments)
                    except json.JSONDecodeError:
                        args = {}
                    
                    try:
                        tool_result = await self.execute_tool(tool_call.function.name, args)
                    except Exception as e:
                        tool_result = f"Error executing tool: {str(e)}"
                        
                    messages.append({
                        "role": "tool",
                        "tool_call_id": tool_call.id,
                        "name": tool_call.function.name,
                        "content": str(tool_result)
                    })
            else:
                return response_msg.content
                
        return "I need a bit more time to process that, could you break it down for me?"

    async def generate_workout_plan(self, goals: str, status: str) -> str:
        prompt = f"Goal: {goals}\nStatus: {status}\nGenerate a detailed workout plan for the user, save it to the database, and then summarize it."
        return await self.process_chat(prompt)

    async def generate_dynamic_workout(self) -> dict:
        """Generates a structured, dynamic workout session based on user goals and biometrics."""
        user_info = (
            f"User Profile: {self.user.name or 'User'}, Age: {self.user.age or 'Unknown'}. "
            f"Weight: {self.user.weight or 'Unknown'} {self.user.weight_unit or ''}. "
            f"Goal: {self.user.primary_goal or 'General Fitness'}. "
            f"Level: {self.user.level or 'Intermediate'}. "
        )

        prompt = (
            f"{user_info}\n"
            "Generate a structured workout session tailored to the user's goals.\n"
            "If the goal is 'Lose Weight', prioritize Cardio and HIIT.\n"
            "If the goal is 'Build Muscle', prioritize Strength and Hypertrophy.\n"
            "If the goal is 'Stay Fit' or 'Maintain', provide a balanced full-body workout.\n"
            "CRITICAL: You MUST provide exactly 3 sets for EVERY exercise. Do not use 1, 2, 4, or 5 sets.\n"
            "CRITICAL: Ensure that the workout is different every single day. Introduce high variation in the exercises chosen to keep the user engaged.\n"
            "Do not repeat the exact same muscle groups as their last workout (assume standard 48h recovery).\n"
            "Respond ONLY with a valid JSON strictly matching this structure:\n"
            "{\n"
            '  "workout_name": "string",\n'
            '  "total_duration": int (minutes),\n'
            '  "estimated_calories": int,\n'
            '  "exercises": [\n'
            "    {\n"
            '      "name": "string",\n'
            '      "sets": int,\n'
            '      "reps": int,\n'
            '      "rest_seconds": int,\n'
            '      "calories_estimate": int\n'
            "    }\n"
            "  ]\n"
            "}"
        )
        
        from app.services.openai_service import generate_completion
        response_text = await generate_completion(
            prompt, 
            system_prompt="You are a professional fitness coach AI. Return strictly valid JSON matching the requested structure."
        )
        
        try:
            clean_json = response_text.replace("```json", "").replace("```", "").strip()
            result = json.loads(clean_json)
            return result
        except json.JSONDecodeError:
            # Fallback workout if parsing fails
            return {
                "workout_name": "Standard Full Body Routine",
                "total_duration": 45,
                "estimated_calories": 300,
                "exercises": [
                    {"name": "Warmup Jog", "sets": 1, "reps": 1, "rest_seconds": 60, "calories_estimate": 50},
                    {"name": "Push-ups", "sets": 3, "reps": 15, "rest_seconds": 60, "calories_estimate": 45},
                    {"name": "Squats", "sets": 3, "reps": 20, "rest_seconds": 60, "calories_estimate": 60},
                    {"name": "Plank", "sets": 3, "reps": 1, "rest_seconds": 45, "calories_estimate": 30}
                ]
            }
    async def generate_dynamic_diet(self, goal_override: str = None) -> dict:
        """Generates a structured, dynamic daily diet plan based on user goals and biometrics."""
        goal = goal_override or self.user.primary_goal or 'General Fitness'
        user_info = (
            f"User Profile: {self.user.name or 'User'}, Age: {self.user.age or 'Unknown'}. "
            f"Weight: {self.user.weight or 'Unknown'} {self.user.weight_unit or ''}. "
            f"Goal: {goal}. "
            f"Level: {self.user.level or 'Intermediate'}. "
        )

        prompt = (
            f"{user_info}\n"
            f"Generate a structured daily diet plan tailored to the goal: {goal}.\n"
            "CRITICAL: The plan MUST BE AFFORDABLE for middle-class people. Use common, locally available, and inexpensive ingredients.\n"
            "Do not suggest exotic or expensive items like avocado, salmon, or imported berries unless specifically requested.\n"
            "Focus on staples like rice, dal, wheat, seasonal vegetables, eggs, chicken, and locally available fruits.\n"
            "If the goal is 'Lose Weight', prioritize high protein, moderate fat, and low carbs.\n"
            "If the goal is 'Build Muscle', prioritize high protein and high carbs for energy.\n"
            "If the goal is 'Stay Fit' or 'Maintain', provide a balanced macro distribution.\n"
            "CRITICAL: Ensure the total calories and macros are scientifically consistent for the user's weight and goal.\n"
            "Respond ONLY with a valid JSON strictly matching this structure:\n"
            "{\n"
            '  "plan_name": "string (e.g., Lean Muscle Fuel)",\n'
            '  "total_calories": int,\n'
            '  "macros": {\n'
            '    "protein": int (grams),\n'
            '    "carbs": int (grams),\n'
            '    "fats": int (grams)\n'
            '  },\n'
            '  "meals": [\n'
            "    {\n"
            '      "name": "string",\n'
            '      "type": "string (Breakfast/Lunch/Dinner/Snack)",\n'
            '      "calories": int,\n'
            '      "protein": int (grams),\n'
            '      "description": "string (brief details)"\n'
            "    }\n"
            "  ]\n"
            "}"
        )
        
        from app.services.openai_service import generate_completion
        response_text = await generate_completion(
            prompt, 
            system_prompt="You are a professional nutritionist AI. Return strictly valid JSON matching the requested structure."
        )
        
        try:
            clean_json = response_text.replace("```json", "").replace("```", "").strip()
            result = json.loads(clean_json)
            return result
        except json.JSONDecodeError:
            # Fallback diet if parsing fails
            return {
                "plan_name": "Balanced Performance Diet",
                "total_calories": 2200,
                "macros": {"protein": 150, "carbs": 250, "fats": 70},
                "meals": [
                    {"name": "Oatmeal with Berries", "type": "Breakfast", "calories": 400, "protein": 15, "description": "1 cup oats with blueberries and a scoop of whey."},
                    {"name": "Grilled Chicken Salad", "type": "Lunch", "calories": 600, "protein": 45, "description": "Large bowl with greens, 150g chicken, and olive oil dressing."},
                    {"name": "Baked Salmon & Quinoa", "type": "Dinner", "calories": 700, "protein": 40, "description": "150g salmon, 1 cup quinoa, and steamed broccoli."},
                    {"name": "Greek Yogurt with Almonds", "type": "Snack", "calories": 300, "protein": 20, "description": "1 cup yogurt with a handful of nuts."}
                ]
            }




    async def generate_diet_plan(self, goals: str, status: str) -> str:
        prompt = f"Goal: {goals}\nStatus: {status}\nGenerate a detailed diet plan for the user, save it to the database, and then summarize it."
        return await self.process_chat(prompt)

    async def get_daily_recommendation(self) -> dict:
        """Generates a brief, personalized fitness insight for the user."""
        today = datetime.utcnow().strftime("%Y-%m-%d")
        activity = await self.db.daily_activity.find_one({
            "user_id": str(self.user.id),
            "date": today
        })
        
        weight_info = f"Latest weight: {self.user.weight} {self.user.weight_unit}" if self.user.weight else "No weight data."
        activity_info = f"Today's stats: Steps: {activity.get('steps', 0)}, Calories: {activity.get('calories_burned', 0)}" if activity else "No activity logged today."
        
        prompt = (
            f"User Profile: {self.user.name}, Goal: {self.user.primary_goal}. "
            f"{weight_info}. {activity_info}. "
            "Generate a one-sentence personal fitness recommendation (max 20 words). "
            "Make it encouraging and science-based. Format the response as JSON: {\"text\": \"...\", \"score\": 0-100}"
        )
        
        from app.services.openai_service import generate_completion
        response_text = await generate_completion(prompt, system_prompt="You are a senior fitness AI advisor.")
        
        try:
            # Try to strip any markdown formatting if present
            clean_json = response_text.replace("```json", "").replace("```", "").strip()
            result = json.loads(clean_json)
            return {
                "text": result.get("text", "Stay consistent with your goals today!").replace('"', ''),
                "type": "AI INSIGHT",
                "score": result.get("score", 85)
            }
        except:
            return {
                "text": response_text.strip().replace('"', ''),
                "type": "AI INSIGHT",
                "score": 85
            }

    async def generate_heavy_duty_plan(self, user_request: str) -> dict:
        """Generates a combined, professional-grade workout and diet plan based on a specific user request and body scan."""
        # 1. Fetch Latest Body Scan
        scan_raw = await self.db.body_scans.find_one(
            {"user_id": str(self.user.id)},
            sort=[("created_at", -1)]
        )
        scan_info = "No recent body scan found. Using profile defaults."
        if scan_raw:
            scan_info = (
                f"LATEST BODY SCAN: Weight: {scan_raw.get('weight_kg')}kg, "
                f"Body Fat: {scan_raw.get('body_fat_percentage')}%, "
                f"Muscle Mass: {scan_raw.get('muscle_mass_kg')}kg, "
                f"Posture Score: {scan_raw.get('posture_score')}/100, "
                f"Fitness Score: {scan_raw.get('fitness_score')}/100."
            )

        user_context = (
            f"User Profile: {self.user.name or 'User'}. Goal: {self.user.primary_goal or 'General Fitness'}. "
            f"Level: {self.user.level or 'Intermediate'}. {scan_info}"
        )

        prompt = (
            f"{user_context}\n"
            f"USER SPECIAL REQUEST: \"{user_request}\"\n\n"
            "You are a Elite Performance Coach. Based on the user's specific request and their body scan data, generate a comprehensive professional-grade plan.\n"
            "The plan must include BOTH a workout session and a diet plan.\n"
            "CRITICAL: If the user mentions competition prep (e.g., Mr. India), increase intensity and precision of macros.\n"
            "Respond ONLY with a valid JSON strictly matching this structure:\n"
            "{\n"
            '  "summary": "Elite coach summary of the plan",\n'
            '  "workout": {\n'
            '    "workout_name": "string",\n'
            '    "total_duration": int,\n'
            '    "estimated_calories": int,\n'
            '    "exercises": [{"name": "string", "sets": int, "reps": int, "rest_seconds": int, "calories_estimate": int}]\n'
            '  },\n'
            '  "diet": {\n'
            '    "plan_name": "string",\n'
            '    "total_calories": int,\n'
            '    "macros": {"protein": int, "carbs": int, "fats": int},\n'
            '    "meals": [{"name": "string", "type": "string", "calories": int, "protein": int, "description": "string"}]\n'
            '  }\n'
            "}"
        )

        from app.services.openai_service import generate_completion
        response_text = await generate_completion(
            prompt, 
            system_prompt="You are an Elite Performance Coach AI. Return strictly valid JSON."
        )

        try:
            clean_json = response_text.replace("```json", "").replace("```", "").strip()
            return json.loads(clean_json)
        except json.JSONDecodeError:
            # Basic fallback
            return {
                "summary": "Customized Elite Plan",
                "workout": await self.generate_dynamic_workout(),
                "diet": await self.generate_dynamic_diet()
            }
