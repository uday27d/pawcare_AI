# 🐾 PawCare AI — Intelligent Pet Health Monitoring System

> **Final Year Project | BIT Bhilai**  
> AI-powered health monitoring, photo scanning, and veterinary assistant for **dogs and cats only**.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🗑️ **Delete Pet Profile** | Swipe-confirmable delete with full cascade removal of health records |
| 🩺 **Symptom Triage** | Rule-based + AI risk assessment with 30+ symptoms across 4 severity tiers |
| 📷 **AI Photo Scan** | Upload or capture a photo → Gemini AI analyses visible health signs |
| 🤖 **AI Assistant** | Chat with PawCare AI for dog/cat health questions with quick prompts |
| 💉 **Vaccination Tracker** | Log vaccines with due-date reminders + recommended schedule tab |
| 🏥 **Find Vets** | Nearby clinics with 24HR filter and search |
| 🔍 **Pet Search & Filter** | Filter by species, search by name or breed on Pets screen |
| 👤 **Profile Screen** | Stats overview, account info, and logout |
| 🌑 **Dark Theme** | Full dark UI optimised for mobile |
| 🐶🐱 **Dog & Cat Only** | Focused species-specific advice and scoring |

---

## 🏗️ Project Structure

```
pawcare/
├── backend/
│   ├── src/
│   │   ├── controllers/
│   │   │   ├── authController.js
│   │   │   ├── petController.js         ← includes deletePet
│   │   │   ├── assessmentController.js
│   │   │   ├── aiController.js
│   │   │   └── clinicController.js
│   │   ├── middleware/auth.js
│   │   ├── config/database.js
│   │   ├── routes/index.js
│   │   └── index.js
│   ├── database.sql
│   ├── .env
│   └── package.json
│
└── frontend/
    └── lib/
        ├── main.dart
        ├── core/constants.dart
        ├── data/api_service.dart
        └── presentation/
            ├── router/app_router.dart       ← 5-tab nav bar
            └── screens/
                ├── auth/        login, register
                ├── home/        dashboard with daily tips
                ├── pets/        list (search+filter), add, detail (delete)
                ├── assessment/  symptoms, result
                ├── scan/        AI camera scan
                ├── ai_chat/     AI assistant (long-press to copy)
                ├── clinics/     search + 24HR filter
                ├── vaccinations/ add + schedule tab
                └── profile/     stats + logout  ← NEW
```

---

## 🚀 Setup & Run

### Prerequisites
- Node.js v18+
- MySQL 8+
- Flutter SDK 3.0+
- Android Studio / VS Code

---

### 1. Backend Setup

```bash
cd pawcare/backend
npm install
```

Edit `.env`:
```env
PORT=3000
JWT_SECRET=pawcare_secret_change_this
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=pawcare_db
GEMINI_API_KEY=your_gemini_api_key_here
NODE_ENV=development
```

Setup MySQL:
```bash
mysql -u root -p < database.sql
```

Start server:
```bash
npm run dev       # development (nodemon)
npm start         # production
```

Backend: `http://localhost:3000`  
Health check: `http://localhost:3000/health`

---

### 2. Flutter Frontend Setup

```bash
cd pawcare/frontend
flutter pub get
```

Configure API URL in `lib/core/constants.dart`:

```dart
// Android Emulator:
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Physical device (use your PC's IP):
static const String baseUrl = 'http://192.168.x.x:3000/api';

// iOS Simulator:
static const String baseUrl = 'http://127.0.0.1:3000/api';
```

Run:
```bash
flutter run
```

---

## 🔑 Gemini API Key (for AI features)

1. Go to [aistudio.google.com](https://aistudio.google.com)
2. Create API key
3. Add to backend `.env`: `GEMINI_API_KEY=your_key_here`

**Without API key:** App still works — triage, vaccinations, clinics all function. Only AI diagnosis, photo scan, and AI chat require the key.

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/auth/register` | Register user |
| POST | `/api/auth/login` | Login |
| GET | `/api/pets` | Get all pets |
| POST | `/api/pets` | Add pet (dog/cat only) |
| GET | `/api/pets/:id` | Pet detail + history |
| PUT | `/api/pets/:id` | Update pet |
| DELETE | `/api/pets/:id` | **Delete pet + all records** |
| POST | `/api/assessments` | Create symptom assessment |
| POST | `/api/assessments/scan` | AI photo scan |
| GET | `/api/assessments` | Get assessment history |
| POST | `/api/ai/chat` | AI assistant chat |
| GET | `/api/clinics` | Get vet clinics |
| POST | `/api/vaccinations` | Add vaccination record |

---

## 🎨 Tech Stack

**Backend:** Node.js · Express · MySQL · JWT · Gemini AI

**Frontend:** Flutter · Dart · go_router · dio · image_picker

**AI:** Gemini 2.0 Flash (vision + text) via Google AI Studio

---

## 🐛 Troubleshooting

| Problem | Solution |
|---|---|
| `MySQL connection failed` | Check DB credentials in `.env`, ensure MySQL is running |
| `Cannot connect to server` | Check `baseUrl` in `constants.dart` matches your machine's IP |
| `AI features not working` | Add `GEMINI_API_KEY` to `.env` |
| `Camera not working on emulator` | Use Gallery option, or test on physical device |
| `Delete not working` | Ensure MySQL foreign keys are enabled (they are in `database.sql`) |

---

## 📜 Disclaimer

PawCare AI provides AI-assisted health assessments for **educational purposes only**. It does not replace professional veterinary diagnosis or treatment. Always consult a licensed veterinarian for medical decisions.

---

*PawCare AI — Built with ❤️ for pets everywhere 🐾*
