import asyncio
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List, Dict, Any

from app.database import get_db
from app.models.user import User
from app.models.portfolio import Portfolio
from app.models.holding import Holding
from app.schemas.holding import HoldingWithPrice
from app.core.dependencies import get_current_user
from app.services.market_data import get_asset_price

router = APIRouter(prefix="/portfolios", tags=["holdings"])


def _get_portfolio_or_404(portfolio_id: int, user: User, db: Session) -> Portfolio:
    p = db.query(Portfolio).filter(
        Portfolio.id == portfolio_id,
        Portfolio.user_id == user.id,
    ).first()
    if not p:
        raise HTTPException(status_code=404, detail="Portfolio not found")
    return p


@router.get("/{portfolio_id}/holdings", response_model=List[HoldingWithPrice])
async def get_holdings(
    portfolio_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_portfolio_or_404(portfolio_id, current_user, db)
    holdings = db.query(Holding).filter(Holding.portfolio_id == portfolio_id).all()

    async def enrich(h: Holding) -> HoldingWithPrice:
        price_data = await get_asset_price(h.symbol, h.asset_type)
        current_price = price_data["price"] if price_data else 0.0
        change_24h = price_data.get("change_24h", 0.0) if price_data else 0.0

        cost_basis = h.avg_buy_price * h.quantity
        current_value = current_price * h.quantity
        gain_loss = current_value - cost_basis
        gain_loss_pct = (gain_loss / cost_basis * 100) if cost_basis > 0 else 0.0

        return HoldingWithPrice(
            id=h.id,
            symbol=h.symbol,
            name=h.name,
            asset_type=h.asset_type,
            quantity=h.quantity,
            avg_buy_price=h.avg_buy_price,
            updated_at=h.updated_at,
            current_price=current_price,
            current_value=current_value,
            cost_basis=cost_basis,
            gain_loss=gain_loss,
            gain_loss_pct=gain_loss_pct,
            day_change_pct=change_24h,
        )

    results = await asyncio.gather(*[enrich(h) for h in holdings])
    return list(results)


@router.get("/{portfolio_id}/performance")
async def get_performance(
    portfolio_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Dict[str, Any]:
    _get_portfolio_or_404(portfolio_id, current_user, db)
    holdings = db.query(Holding).filter(Holding.portfolio_id == portfolio_id).all()

    async def fetch_price(h: Holding):
        price_data = await get_asset_price(h.symbol, h.asset_type)
        return h, price_data

    results = await asyncio.gather(*[fetch_price(h) for h in holdings])

    total_value = 0.0
    total_cost = 0.0
    allocation: Dict[str, float] = {}

    for h, price_data in results:
        current_price = price_data["price"] if price_data else 0.0
        current_value = current_price * h.quantity
        cost_basis = h.avg_buy_price * h.quantity
        total_value += current_value
        total_cost += cost_basis
        allocation[h.symbol] = current_value

    total_gain_loss = total_value - total_cost
    total_gain_loss_pct = (total_gain_loss / total_cost * 100) if total_cost > 0 else 0.0

    # Allocation by asset type
    type_allocation: Dict[str, float] = {}
    for h, price_data in results:
        current_price = price_data["price"] if price_data else 0.0
        val = current_price * h.quantity
        type_allocation[h.asset_type] = type_allocation.get(h.asset_type, 0.0) + val

    return {
        "total_value": total_value,
        "total_cost": total_cost,
        "total_gain_loss": total_gain_loss,
        "total_gain_loss_pct": total_gain_loss_pct,
        "holding_count": len(holdings),
        "allocation_by_symbol": allocation,
        "allocation_by_type": type_allocation,
    }
