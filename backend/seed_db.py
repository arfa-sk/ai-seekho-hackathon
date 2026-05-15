import firebase_admin
from firebase_admin import credentials, firestore
import os

# Initialize Firebase
key_path = 'serviceAccountKey.json'
if not os.path.exists(key_path):
    key_path = os.path.join('..', 'serviceAccountKey.json')

if os.path.exists(key_path):
    cred = credentials.Certificate(key_path)
    firebase_admin.initialize_app(cred)
    db = firestore.client()
else:
    print("Error: serviceAccountKey.json not found.")
    exit()

# Sample Providers for Karachi
providers = [
    {
        "name": "Ali AC Services",
        "category": "AC Repair",
        "neighborhood": "Gulshan-e-Iqbal",
        "rating": 4.8,
        "is_verified": True,
        "profile_image": "https://i.pravatar.cc/150?u=ali_ac",
        "hourly_rate": 1500
    },
    {
        "name": "Kamran Electrician",
        "category": "Electrician",
        "neighborhood": "DHA Phase 6",
        "rating": 4.5,
        "is_verified": True,
        "profile_image": "https://i.pravatar.cc/150?u=kamran_elec",
        "hourly_rate": 1200
    },
    {
        "name": "Zubair Plumbing",
        "category": "Plumber",
        "neighborhood": "North Nazimabad",
        "rating": 4.9,
        "is_verified": True,
        "profile_image": "https://i.pravatar.cc/150?u=zubair_plumb",
        "hourly_rate": 1000
    },
    {
        "name": "Karachi Cleaning Pro",
        "category": "Cleaning",
        "neighborhood": "Clifton",
        "rating": 4.2,
        "is_verified": False,
        "profile_image": "https://i.pravatar.cc/150?u=kpro_clean",
        "hourly_rate": 800
    },
    {
        "name": "Smart Cooling Tech",
        "category": "AC Repair",
        "neighborhood": "Bahadurabad",
        "rating": 4.7,
        "is_verified": True,
        "profile_image": "https://i.pravatar.cc/150?u=smart_cool",
        "hourly_rate": 1800
    }
]

def seed():
    print("Seeding Karachi Providers into Firestore...")
    for p in providers:
        # Using name as ID for simplicity in this demo
        doc_id = p['name'].lower().replace(' ', '_')
        db.collection('providers').document(doc_id).set(p)
        print(f"Added: {p['name']}")
    print("Success! Karachi Registry is now live.")

if __name__ == "__main__":
    seed()
