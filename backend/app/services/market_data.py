import httpx
from typing import Optional, Dict, Any

from app.core.config import settings

COINGECKO_BASE = "https://api.coingecko.com/api/v3"
ALPHA_VANTAGE_BASE = "https://www.alphavantage.co/query"

# Common crypto symbol -> CoinGecko ID mapping
CRYPTO_ID_MAP = {
    "BTC": "bitcoin",
    "ETH": "ethereum",
    "BNB": "binancecoin",
    "SOL": "solana",
    "ADA": "cardano",
    "XRP": "ripple",
    "DOGE": "dogecoin",
    "DOT": "polkadot",
    "MATIC": "matic-network",
    "LTC": "litecoin",
    "AVAX": "avalanche-2",
    "LINK": "chainlink",
    "UNI": "uniswap",
    "ATOM": "cosmos",
    "TRX": "tron",
}


async def get_crypto_price(symbol: str) -> Optional[Dict[str, Any]]:
    coin_id = CRYPTO_ID_MAP.get(symbol.upper(), symbol.lower())
    url = f"{COINGECKO_BASE}/simple/price"
    params = {
        "ids": coin_id,
        "vs_currencies": "usd",
        "include_24hr_change": "true",
        "include_market_cap": "true",
    }
    async with httpx.AsyncClient(timeout=10) as client:
        try:
            resp = await client.get(url, params=params)
            data = resp.json()
            if coin_id in data:
                price_data = data[coin_id]
                return {
                    "symbol": symbol.upper(),
                    "price": price_data.get("usd", 0),
                    "change_24h": price_data.get("usd_24h_change", 0),
                    "market_cap": price_data.get("usd_market_cap", 0),
                    "source": "coingecko",
                }
        except Exception:
            pass
    return None


async def get_stock_price(symbol: str) -> Optional[Dict[str, Any]]:
    params = {
        "function": "GLOBAL_QUOTE",
        "symbol": symbol.upper(),
        "apikey": settings.ALPHA_VANTAGE_API_KEY,
    }
    async with httpx.AsyncClient(timeout=10) as client:
        try:
            resp = await client.get(ALPHA_VANTAGE_BASE, params=params)
            data = resp.json()
            quote = data.get("Global Quote", {})
            if quote and quote.get("05. price"):
                price = float(quote.get("05. price", 0))
                change_pct = float(quote.get("10. change percent", "0%").replace("%", ""))
                return {
                    "symbol": symbol.upper(),
                    "price": price,
                    "change_24h": change_pct,
                    "volume": quote.get("06. volume", "0"),
                    "source": "alphavantage",
                }
        except Exception:
            pass
    return None


async def get_asset_price(symbol: str, asset_type: str) -> Optional[Dict[str, Any]]:
    if asset_type == "crypto":
        return await get_crypto_price(symbol)
    elif asset_type in ("stock", "etf"):
        return await get_stock_price(symbol)
    elif asset_type == "bond":
        # Bonds: return manual/static data (no free reliable real-time feed)
        return {"symbol": symbol, "price": 0.0, "change_24h": 0.0, "source": "manual"}
    return None


async def search_symbols(query: str) -> list:
    params = {
        "function": "SYMBOL_SEARCH",
        "keywords": query,
        "apikey": settings.ALPHA_VANTAGE_API_KEY,
    }
    async with httpx.AsyncClient(timeout=10) as client:
        try:
            resp = await client.get(ALPHA_VANTAGE_BASE, params=params)
            data = resp.json()
            matches = data.get("bestMatches", [])
            return [
                {
                    "symbol": m.get("1. symbol"),
                    "name": m.get("2. name"),
                    "type": m.get("3. type", "").lower(),
                    "region": m.get("4. region"),
                }
                for m in matches[:10]
            ]
        except Exception:
            pass

    # Also search crypto
    results = []
    q = query.upper()
    for sym, cid in CRYPTO_ID_MAP.items():
        if q in sym or q in cid.upper():
            results.append({"symbol": sym, "name": cid.replace("-", " ").title(), "type": "crypto"})
    return results
