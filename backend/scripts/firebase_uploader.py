import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore
import json
import os

def upload_to_firestore(json_file):
    # Check if service account key exists
    key_path = 'serviceAccountKey.json'
    if not os.path.exists(key_path):
        print("ERROR: 'serviceAccountKey.json' not found!")
        print("Please download it from Firebase Console -> Project Settings -> Service Accounts")
        return

    # Initialize Firebase
    cred = credentials.Certificate(key_path)
    firebase_admin.initialize_app(cred)
    db = firestore.client()

    # Read the seed data
    with open(json_file, 'r') as f:
        providers = json.load(f)

    print(f"Starting upload of {len(providers)} providers to Firestore...")

    # Upload each provider to the 'providers' collection
    for provider in providers:
        doc_ref = db.collection('providers').document(provider['id'])
        doc_ref.set(provider)
        print(f"Uploaded: {provider['name']} ({provider['category']})")

    print("\nSUCCESS: Database seeding complete!")

if __name__ == "__main__":
    upload_to_firestore('providers_seed.json')
