from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from typing import List, Optional
import firebase_admin
from firebase_admin import credentials, firestore
import os
import google.generativeai as genai

# Configure Gemini
genai.configure(api_key=os.environ.get("GEMINI_API_KEY", "YOUR_GEMINI_API_KEY"))
model = genai.GenerativeModel('gemini-1.5-flash')

app = FastAPI(title="Xidmat AI Backend")

# Add CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # For development, allow all. Change to your web URL in production.
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize Firebase Admin with robust path detection
key_path = 'serviceAccountKey.json'
# Also check one level up if we're running from inside 'app/'
if not os.path.exists(key_path):
    key_path = os.path.join('..', 'serviceAccountKey.json')

if os.path.exists(key_path):
    print(f"SUCCESS: Found Firebase key at {os.path.abspath(key_path)}")
    cred = credentials.Certificate(key_path)
    firebase_admin.initialize_app(cred)
    db = firestore.client()
else:
    print(f"ERROR: serviceAccountKey.json not found in {os.getcwd()} or its parent.")
    print("DB calls will fail until the key is added.")

@app.get("/")
def read_root():
    return {"message": "Welcome to Xidmat AI API", "status": "Running"}

@app.get("/providers")
def get_providers(category: Optional[str] = None):
    try:
        providers_ref = db.collection('providers')
        
        if category:
            query = providers_ref.where('category', '==', category)
            docs = query.stream()
        else:
            docs = providers_ref.stream()
            
        result = []
        for doc in docs:
            result.append(doc.to_dict())
            
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/providers/{provider_id}")
def get_provider(provider_id: str):
    try:
        doc_ref = db.collection('providers').document(provider_id)
        doc = doc_ref.get()
        if doc.exists:
            return doc.to_dict()
        else:
            raise HTTPException(status_code=404, detail="Provider not found")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/users")
async def create_user(user: dict):
    if 'db' not in globals():
        raise HTTPException(status_code=503, detail="Database connection not initialized. Please add serviceAccountKey.json")
    
    try:
        uid = user.get("uid")
        email = user.get("email")
        
        if not uid or not email:
            raise HTTPException(status_code=400, detail="UID and Email are required")
        
        # Check if user already exists by UID
        users_ref = db.collection('users')
        docs = users_ref.where("uid", "==", uid).limit(1).get()
        
        if docs:
            user_data = docs[0].to_dict()
            user_data['id'] = docs[0].id
            return {"user": user_data, "message": "User already exists"}
        
        # Create new user
        new_user_ref = users_ref.document()
        user['role'] = user.get('role', 'user')
        new_user_ref.set(user)
        user['id'] = new_user_ref.id
        return {"user": user, "message": "User created successfully"}
    except Exception as e:
        print(f"Backend Create User Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/users/{phone}")
async def get_user(phone: str):
    if 'db' not in globals():
        raise HTTPException(status_code=503, detail="Database not initialized")
    try:
        docs = db.collection('users').where("phone", "==", phone).limit(1).get()
        if not docs:
            raise HTTPException(status_code=404, detail="User not found")
        user_data = docs[0].to_dict()
        user_data['id'] = docs[0].id
        return user_data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/users/uid/{uid}")
async def get_user_by_uid(uid: str):
    if 'db' not in globals():
        raise HTTPException(status_code=503, detail="Database not initialized")
    try:
        docs = db.collection('users').where("uid", "==", uid).limit(1).get()
        if not docs:
            return None # Return None instead of 404 to help the frontend logic
        user_data = docs[0].to_dict()
        user_data['id'] = docs[0].id
        return user_data
    except Exception as e:
        print(f"Backend Get User Error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/analyze-intent")
async def analyze_intent(request: dict):
    prompt = f"""
    You are the Xidmat AI Dispatcher for Karachi. 
    Analyze the user's request and return a JSON object with:
    1. category: (e.g. 'AC Repair', 'Plumber', 'Electrician', 'Cleaner')
    2. urgency: (1-5, where 5 is critical)
    3. detected_problem: (brief summary)
    4. suggested_price_range: (e.g. '1500-2500')
    
    User Request: "{request.get('text', '')}"
    
    Return ONLY valid JSON.
    """
    try:
        response = model.generate_content(prompt)
        # Simple JSON extraction from response text
        import json
        text = response.text
        if "```json" in text:
            text = text.split("```json")[1].split("```")[0]
        elif "```" in text:
            text = text.split("```")[1].split("```")[0]
        
        return json.loads(text.strip())
    except Exception as e:
        return {
            "category": "General",
            "urgency": 3,
            "detected_problem": "Unable to analyze",
            "error": str(e)
        }
