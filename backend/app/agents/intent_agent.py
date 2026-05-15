import os
from google import genai
from pydantic import BaseModel
from typing import Optional

class IntentResult(BaseModel):
    category: str
    urgency: int
    detected_problem: str
    suggested_price_range: str

class IntentAgent:
    def __init__(self):
        self.client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
        # Switched to 2.0 Flash - Newer and more compatible with the 0.7.0 library
        self.model_id = "gemini-2.0-flash"

    async def analyze(self, text: str) -> IntentResult:
        prompt = f"""
        You are the Xidmat AI Dispatcher for Karachi. 
        Analyze this user request: "{text}"
        
        Categorize it into ONE of these: 
        ['AC Repair', 'Electrician', 'Plumber', 'Cleaning']
        
        Return a JSON object with:
        - category: (Exact name from the list above)
        - urgency: (1-5, where 5 is emergency)
        - detected_problem: (Short summary)
        - suggested_price_range: (e.g. "1200-2000")
        """
        
        try:
            # We use the generate_content method which is standard for google-genai
            response = self.client.models.generate_content(
                model=self.model_id,
                contents=prompt,
                config={
                    'response_mime_type': 'application/json',
                    'response_schema': IntentResult,
                }
            )
            return response.parsed
        except Exception as e:
            print(f"GenAI Error: {e}")
            # If 2.0 is not available in your region, fallback to 1.5-flash with 'models/' prefix
            if "404" in str(e):
                print("Attempting fallback to gemini-1.5-flash...")
                response = self.client.models.generate_content(
                    model="gemini-1.5-flash",
                    contents=prompt,
                    config={
                        'response_mime_type': 'application/json',
                        'response_schema': IntentResult,
                    }
                )
                return response.parsed
            raise e
