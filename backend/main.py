from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import Base, engine
import app.models  # noqa: F401 — ensure models are registered

from app.routes import auth, portfolios, transactions, holdings, market

Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="AM Platform — Portfolio Management API",
    version="1.0.0",
    description="Investment portfolio management with real-time market data",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(portfolios.router)
app.include_router(transactions.router)
app.include_router(holdings.router)
app.include_router(market.router)


@app.get("/")
def root():
    return {"message": "AM Platform Portfolio API", "docs": "/docs"}


@app.get("/health")
def health():
    return {"status": "ok"}
