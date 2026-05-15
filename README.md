flutter run -d chrome


cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000


flutter pub cache clean
flutter pub get

flutter run -d chrome --web-port 5000
