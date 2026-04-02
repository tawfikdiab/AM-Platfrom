from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import List, Optional

from app.database import get_db
from app.models.user import User
from app.models.portfolio import Portfolio
from app.models.transaction import Transaction
from app.models.holding import Holding
from app.schemas.transaction import TransactionCreate, TransactionOut
from app.core.dependencies import get_current_user

router = APIRouter(prefix="/portfolios", tags=["transactions"])


def _get_portfolio_or_404(portfolio_id: int, user: User, db: Session) -> Portfolio:
    p = db.query(Portfolio).filter(
        Portfolio.id == portfolio_id,
        Portfolio.user_id == user.id,
    ).first()
    if not p:
        raise HTTPException(status_code=404, detail="Portfolio not found")
    return p


def _update_holding(portfolio_id: int, tx: Transaction, db: Session):
    holding = db.query(Holding).filter(
        Holding.portfolio_id == portfolio_id,
        Holding.symbol == tx.symbol,
    ).first()

    if tx.transaction_type == "buy":
        if holding:
            total_qty = holding.quantity + tx.quantity
            holding.avg_buy_price = (
                (holding.avg_buy_price * holding.quantity) + (tx.price * tx.quantity)
            ) / total_qty
            holding.quantity = total_qty
        else:
            holding = Holding(
                portfolio_id=portfolio_id,
                symbol=tx.symbol,
                name=tx.name,
                asset_type=tx.asset_type,
                quantity=tx.quantity,
                avg_buy_price=tx.price,
            )
            db.add(holding)

    elif tx.transaction_type == "sell":
        if not holding or holding.quantity < tx.quantity:
            raise HTTPException(
                status_code=400,
                detail=f"Insufficient holdings: have {holding.quantity if holding else 0}, selling {tx.quantity}",
            )
        holding.quantity -= tx.quantity
        if holding.quantity <= 0:
            db.delete(holding)

    db.flush()


@router.post(
    "/{portfolio_id}/transactions",
    response_model=TransactionOut,
    status_code=status.HTTP_201_CREATED,
)
def create_transaction(
    portfolio_id: int,
    tx_in: TransactionCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_portfolio_or_404(portfolio_id, current_user, db)

    tx = Transaction(
        portfolio_id=portfolio_id,
        symbol=tx_in.symbol.upper(),
        name=tx_in.name,
        asset_type=tx_in.asset_type,
        transaction_type=tx_in.transaction_type,
        quantity=tx_in.quantity,
        price=tx_in.price,
        total_value=tx_in.quantity * tx_in.price,
        timestamp=tx_in.timestamp or datetime.utcnow(),
        notes=tx_in.notes,
    )
    db.add(tx)
    _update_holding(portfolio_id, tx, db)
    db.commit()
    db.refresh(tx)
    return tx


@router.get("/{portfolio_id}/transactions", response_model=List[TransactionOut])
def list_transactions(
    portfolio_id: int,
    symbol: Optional[str] = Query(None),
    asset_type: Optional[str] = Query(None),
    transaction_type: Optional[str] = Query(None),
    limit: int = Query(50, le=200),
    offset: int = Query(0),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_portfolio_or_404(portfolio_id, current_user, db)

    query = db.query(Transaction).filter(Transaction.portfolio_id == portfolio_id)
    if symbol:
        query = query.filter(Transaction.symbol == symbol.upper())
    if asset_type:
        query = query.filter(Transaction.asset_type == asset_type)
    if transaction_type:
        query = query.filter(Transaction.transaction_type == transaction_type)

    return (
        query.order_by(Transaction.timestamp.desc())
        .offset(offset)
        .limit(limit)
        .all()
    )
