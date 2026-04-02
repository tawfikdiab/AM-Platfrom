from fastapi import APIRouter, Query
from typing import Optional

from app.services.market_data import get_asset_price, search_symbols

router = APIRouter(prefix="/market", tags=["market"])


@router.get("/price/{symbol}")
async def price(symbol: str, asset_type: str = Query("stock")):
    data = await get_asset_price(symbol, asset_type)
    if not data:
        return {"symbol": symbol, "price": 0.0, "change_24h": 0.0, "error": "Price unavailable"}
    return data


@router.get("/search")
async def search(q: str = Query(..., min_length=1)):
    return await search_symbols(q)
