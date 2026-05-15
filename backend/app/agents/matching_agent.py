from firebase_admin import firestore

class MatchingAgent:
    def __init__(self, db):
        self.db = db

    async def find_matches(self, category: str, neighborhood: str = None):
        try:
            providers_ref = self.db.collection('providers')
            
            # If category is "General" or empty, just return all
            if not category or category == "General":
                docs = providers_ref.limit(10).stream()
            else:
                query = providers_ref.where('category', '==', category)
                docs = query.stream()
            
            results = []
            for doc in docs:
                p = doc.to_dict()
                p['id'] = doc.id
                results.append(p)
                
            # Rank by rating
            results.sort(key=lambda x: x.get('rating', 0), reverse=True)
            return results
        except Exception as e:
            print(f"Firestore Matching Error: {e}")
            return []
