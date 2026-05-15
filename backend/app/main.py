from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from typing import List, Optional
import firebase_admin
from firebase_admin import credentials, firestore
import os
from dotenv import load_dotenv

# Import our new Agents
from app.agents.intent_agent import IntentAgent
from app.agents.matching_agent import MatchingAgent

# Load environment variables
load_dotenv()

app = FastAPI(title="Xidmat AI Agent System")

# Add CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize Firebase Admin
key_path = 'serviceAccountKey.json'
if not os.path.exists(key_path):
    key_path = os.path.join('..', 'serviceAccountKey.json')

if os.path.exists(key_path):
    cred = credentials.Certificate(key_path)
    if not firebase_admin._apps:
        firebase_admin.initialize_app(cred)
    db = firestore.client()
    # Initialize Agents
    intent_agent = IntentAgent()
    matching_agent = MatchingAgent(db)
else:
    print("ERROR: serviceAccountKey.json not found.")

@app.get("/")
def read_root():
    return {"message": "Xidmat AI Agent System", "status": "Online"}

@app.get("/providers")
async def get_providers(category: Optional[str] = None):
    try:
        return await matching_agent.find_matches(category)
    except Exception as e:
        print(f"Matching Error: {e}")
        return []

@app.post("/analyze-intent")
async def analyze_intent(request: dict):
    try:
        text = request.get('text', '')
        if not text:
            return {"category": "General", "urgency": 1, "detected_problem": "No text provided", "suggested_price_range": "N/A"}
            
        # Use our Intent Agent to understand the user
        result = await intent_agent.analyze(text)
        return result
    except Exception as e:
        print(f"AI Error: {e}")
        # Fallback to avoid crashing the frontend
        return {
            "category": "General",
            "urgency": 3,
            "detected_problem": "AI Analysis failed",
            "suggested_price_range": "500-1500"
        }

@app.post("/users")
async def create_user(user: dict):
    try:
        uid = user.get("uid")
        users_ref = db.collection('users')
        docs = users_ref.where("uid", "==", uid).limit(1).get()
        if docs:
            return {"user": docs[0].to_dict(), "message": "Welcome back"}
        
        new_user_ref = users_ref.document()
        new_user_ref.set(user)
        return {"user": user, "message": "Account created"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/users/uid/{uid}")
async def get_user_by_uid(uid: str):
    try:
        docs = db.collection('users').where("uid", "==", uid).limit(1).get()
        return docs[0].to_dict() if docs else None
    except:
        return None
