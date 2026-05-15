import random
import json

NEIGHBORHOODS = [
    "Gulshan-e-Iqbal", "DHA Phase 6", "Clifton Block 5", "North Nazimabad", 
    "PECHS Block 2", "Federal B Area", "Korangi", "Malir", "Bahria Town", "DHA Phase 8"
]

CATEGORIES = {
    "Electrician": ["Fan Repair", "Wiring", "UPS Setup", "General Electric Work"],
    "Plumber": ["Leakage Fix", "Pipe Installation", "Motor Repair", "Tank Cleaning"],
    "AC Repair": ["Gas Charging", "General Service", "Inverter Repair", "Installation"],
    "Mechanic": ["Engine Tuning", "Brake Service", "Suspension", "Oil Change"],
    "Cleaning": ["Full House", "Sofa Cleaning", "Carpet Wash", "Deep Kitchen Clean"],
    "Painter": ["Full Room", "Wall Putty", "Textured Paint", "Touch-ups"],
    "Pest Control": ["Termite", "Cockroach", "General Spray", "Bedbugs"]
}

NAMES = [
    "Ali", "Ahmed", "Bilal", "Hamza", "Zeeshan", "Waqas", "Usman", "Saad", "Fahad", "Arsalan",
    "Imran", "Kamran", "Mustafa", "Siddiq", "Umar", "Hassan", "Hussain", "Raza", "Salman", "Tariq"
]

SURNAMES = [
    "Khan", "Sheikh", "Siddiqui", "Mughal", "Qureshi", "Ansari", "Malik", "Raza", "Ahmed", "Abidi"
]

def generate_providers(count=50):
    providers = []
    for i in range(count):
        first_name = random.choice(NAMES)
        last_name = random.choice(SURNAMES)
        category = random.choice(list(CATEGORIES.keys()))
        specialty = random.choice(CATEGORIES[category])
        
        provider = {
            "id": f"prov_{i+1:03d}",
            "name": f"{first_name} {last_name}",
            "category": category,
            "specialization": specialty,
            "neighborhood": random.choice(NEIGHBORHOODS),
            "rating": round(random.uniform(4.2, 5.0), 1),
            "total_jobs": random.randint(20, 500),
            "base_fee": random.choice([1000, 1200, 1500, 2000, 2500]),
            "is_verified": random.random() > 0.2,
            "reliability_score": round(random.uniform(0.85, 0.99), 2),
            "phone": f"+92 3{random.randint(0, 4)}{random.randint(0, 9)} {random.randint(1000000, 9999999)}",
            "profile_image": f"https://i.pravatar.cc/150?u=prov_{i+1}"
        }
        providers.append(provider)
    return providers

if __name__ == "__main__":
    data = generate_providers(50)
    with open("providers_seed.json", "w") as f:
        json.dump(data, f, indent=4)
    print(f"Successfully generated {len(data)} providers in providers_seed.json")
