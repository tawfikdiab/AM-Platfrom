# AM Platform — Investment Portfolio Management System

A full-stack cross-platform investment portfolio management app built with **Flutter** (iOS + Android) and **FastAPI** (Python backend).

---

## Features

- **User Authentication** — Register, login, JWT-based sessions
- **Multiple Portfolios** — Create and manage separate investment portfolios
- **Asset Tracking** — Stocks, Crypto, ETFs, and Bonds
- **Real-time Prices** — Live prices via CoinGecko (crypto) and Alpha Vantage (stocks/ETFs)
- **Transaction History** — Buy/sell records with automatic holding updates
- **Dashboard & Analytics** — Portfolio value, P&L, allocation pie charts
- **Dark Theme** — Clean, modern dark UI

---

## Project Structure

```
AM-Platfrom/
├── backend/          # FastAPI Python backend
│   ├── main.py
│   ├── requirements.txt
│   ├── Procfile      # Render deployment
│   └── app/
│       ├── core/     # Config, security, dependencies
│       ├── models/   # SQLAlchemy ORM models
│       ├── schemas/  # Pydantic schemas
│       ├── routes/   # API endpoints
│       └── services/ # Market data integration
└── mobile/           # Flutter cross-platform app
    ├── pubspec.yaml
    └── lib/
        ├── core/     # Theme, constants, router
        ├── models/   # Dart data classes
        ├── services/ # API, auth, market services
        ├── providers/ # Riverpod state management
        ├── screens/  # UI screens
        └── widgets/  # Reusable UI components
```

---

## Backend Setup

### Prerequisites
- Python 3.11+
- pip

### Run locally

```bash
cd backend
pip install -r requirements.txt
cp .env.example .env
# Edit .env and add your Alpha Vantage API key (get free key at alphavantage.co)
uvicorn main:app --reload
```

API docs available at: `http://localhost:8000/docs`

### Environment Variables

| Variable | Description | Default |
|---|---|---|
| `DATABASE_URL` | PostgreSQL or SQLite URL | `sqlite:///./portfolio.db` |
| `SECRET_KEY` | JWT signing key | (change in prod) |
| `ALPHA_VANTAGE_API_KEY` | Free key from alphavantage.co | `demo` |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Token lifetime | `10080` (7 days) |

### Deploy to Render

1. Create a new **Web Service** on [render.com](https://render.com)
2. Set **Build Command**: `pip install -r requirements.txt`
3. Set **Start Command**: `uvicorn main:app --host 0.0.0.0 --port $PORT`
4. Add environment variables in Render dashboard
5. Add a **PostgreSQL** database and set `DATABASE_URL`

---

## Mobile App Setup

### Prerequisites
- Flutter SDK 3.19+
- Android Studio or Xcode

### Run locally

```bash
cd mobile
flutter pub get
# For Android emulator (backend at 10.0.2.2:8000):
flutter run

# For real device / custom backend URL:
flutter run --dart-define=BASE_URL=https://your-backend.onrender.com
```

### Build for production

```bash
# Android APK
flutter build apk --dart-define=BASE_URL=https://your-backend.onrender.com

# iOS
flutter build ios --dart-define=BASE_URL=https://your-backend.onrender.com
```

---

## API Reference

| Method | Endpoint | Description |
|---|---|---|
| POST | `/auth/register` | Create account |
| POST | `/auth/login` | Login, get JWT |
| GET | `/auth/me` | Current user |
| GET | `/portfolios` | List portfolios |
| POST | `/portfolios` | Create portfolio |
| GET | `/portfolios/{id}/holdings` | Holdings with live prices |
| GET | `/portfolios/{id}/performance` | P&L and allocation |
| POST | `/portfolios/{id}/transactions` | Add buy/sell |
| GET | `/portfolios/{id}/transactions` | Transaction history |
| GET | `/market/price/{symbol}` | Live price lookup |
| GET | `/market/search?q=` | Symbol search |

---

## Market Data Sources

| Asset Type | Source | Notes |
|---|---|---|
| Crypto | CoinGecko | Free, no API key needed |
| Stocks & ETFs | Alpha Vantage | Free tier: 25 req/day |
| Bonds | Manual entry | No free real-time feed |

Get a free Alpha Vantage API key at: https://www.alphavantage.co/support/#api-key
