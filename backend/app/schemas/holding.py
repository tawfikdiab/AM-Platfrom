from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class HoldingOut(BaseModel):
    id: int
    symbol: str
    name: Optional[str]
    asset_type: str
    quantity: float
    avg_buy_price: float
    updated_at: datetime

    class Config:
        from_attributes = True


class HoldingWithPrice(HoldingOut):
    current_price: float = 0.0
    current_value: float = 0.0
    cost_basis: float = 0.0
    gain_loss: float = 0.0
    gain_loss_pct: float = 0.0
    day_change_pct: float = 0.0
