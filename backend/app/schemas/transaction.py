from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class TransactionCreate(BaseModel):
    symbol: str
    name: Optional[str] = None
    asset_type: str  # stock | crypto | etf | bond
    transaction_type: str  # buy | sell
    quantity: float
    price: float
    timestamp: Optional[datetime] = None
    notes: Optional[str] = None


class TransactionOut(BaseModel):
    id: int
    symbol: str
    name: Optional[str]
    asset_type: str
    transaction_type: str
    quantity: float
    price: float
    total_value: float
    timestamp: datetime
    notes: Optional[str]

    class Config:
        from_attributes = True
