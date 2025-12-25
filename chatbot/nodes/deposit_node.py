import json
import logging
import os
import re
from decimal import Decimal, InvalidOperation

import httpx
from langchain_core.messages import AIMessage
from langchain_core.runnables import RunnableConfig
from langgraph.graph import END
from langgraph.types import Command

from graph.graph import GraphState
from utils.logtime.log_time import log_time

logger = logging.getLogger(__name__)

NODE_BACKEND_BASE_URL = os.getenv("NODE_BACKEND_BASE_URL", "http://localhost:5000")
DEPOSIT_CREATE_PATH = "/api/mobile/payment/zalopay/create"

DEPOSIT_HINT_KEYWORDS = ["nạp", "nap", "ví", "vi", "tiền", "tien", "deposit"]


def _to_decimal(num_str: str) -> Decimal:
    return Decimal(num_str.replace(",", "."))


def _extract_amount_vnd(text: str) -> int:
    """Extract VND amount from Vietnamese natural text.

    Rules:
    - 50k = 50.000
    - 10 nghin / 10 ngan = 10.000
    - 1 tram nghin = 100.000
    - 2 trieu = 2.000.000
    - If only a short number is provided in deposit context (e.g. "nap 50"),
      interpret as thousand => 50.000.
    """
    normalized = (
        text.lower()
        .replace("₫", "")
        .replace("đ", "")
        .replace("vnd", "")
        .strip()
    )

    in_deposit_context = any(keyword in normalized for keyword in DEPOSIT_HINT_KEYWORDS)

    # 1) "1 trăm nghìn", "2 tram ngan" -> 100000, 200000
    hundred_thousand_match = re.search(
        r"(\d+(?:[\.,]\d+)?)\s*(trăm|tram)\s*(nghìn|nghin|ngàn|ngan)\b",
        normalized,
    )
    if hundred_thousand_match:
        try:
            value = _to_decimal(hundred_thousand_match.group(1))
            return int(value * 100000)
        except InvalidOperation:
            return 0

    # 2) "2 triệu", "2 trieu" -> 2000000
    million_match = re.search(r"(\d+(?:[\.,]\d+)?)\s*(triệu|trieu)\b", normalized)
    if million_match:
        try:
            value = _to_decimal(million_match.group(1))
            return int(value * 1000000)
        except InvalidOperation:
            return 0

    # 3) "20k", "1.5k" -> 20000, 1500
    k_match = re.search(r"(\d+(?:[\.,]\d+)?)\s*k\b", normalized)
    if k_match:
        try:
            value = _to_decimal(k_match.group(1))
            return int(value * 1000)
        except InvalidOperation:
            return 0

    # 4) "10 nghìn", "10 ngan" -> 10000
    thousand_word_match = re.search(r"(\d+(?:[\.,]\d+)?)\s*(nghìn|nghin|ngàn|ngan)\b", normalized)
    if thousand_word_match:
        try:
            value = _to_decimal(thousand_word_match.group(1))
            return int(value * 1000)
        except InvalidOperation:
            return 0

    # 5) Raw number: 20.000, 20,000, 20000
    num_match = re.search(r"(\d[\d\.,]*)", normalized)
    if not num_match:
        return 0

    raw = num_match.group(1)
    cleaned = raw.replace(".", "").replace(",", "")

    if not cleaned.isdigit():
        return 0

    amount = int(cleaned)

    # 6) Deposit shorthand rule: "nạp 50" => 50.000
    if in_deposit_context and amount < 1000:
        return amount * 1000

    return amount


@log_time("deposit_node")
async def deposit_node(state: GraphState, config: RunnableConfig | None = None) -> Command:
    user_text = state["messages"][-1].content
    amount = _extract_amount_vnd(user_text)

    if amount <= 0:
        response = {
            "type": "error",
            "message": "Mình chưa đọc được số tiền cần nạp. Bạn vui lòng nhập lại theo dạng: 'Nạp tiền 20000'."
        }
        return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})

    if amount < 1000:
        response = {
            "type": "error",
            "message": "Số tiền nạp tối thiểu là 1.000 VND. Bạn vui lòng thử lại nhé."
        }
        return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})

    auth_token = state.get("authToken", "")
    if not auth_token:
        response = {
            "type": "error",
            "message": "Không tìm thấy thông tin đăng nhập để tạo giao dịch nạp tiền. Bạn vui lòng đăng nhập lại nhé."
        }
        return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})

    thread_id = ""
    if config and "configurable" in config and isinstance(config["configurable"], dict):
        thread_id = str(config["configurable"].get("thread_id", ""))

    payload = {
        "amount": amount,
        "type": "DEPOSIT",
        "chatRoomId": thread_id
    }

    headers = {
        "Authorization": auth_token if auth_token.startswith("Bearer ") else f"Bearer {auth_token}"
    }

    try:
        async with httpx.AsyncClient(timeout=20.0) as client:
            api_resp = await client.post(
                f"{NODE_BACKEND_BASE_URL}{DEPOSIT_CREATE_PATH}",
                json=payload,
                headers=headers,
            )

        data = api_resp.json()

        if api_resp.status_code >= 400 or not data.get("success"):
            message = data.get("message", "Không thể tạo giao dịch nạp tiền lúc này, bạn thử lại sau nhé.")
            response = {
                "type": "error",
                "message": message
            }
            return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})

        response = {
            "type": "deposit_qr",
            "message": f"Mình đã tạo QR nạp {amount:,} VND. Trong app của bạn, nạp {amount:,} VND sẽ được cộng tương đương +{amount:,} xu vào tài khoản (quy đổi 1 VND = 1 xu). Bạn quét mã bên dưới để thanh toán nhé.",
            "payment": {
                "paymentMethod": data.get("paymentMethod", "zalopayapp"),
                "order_url": data.get("order_url", ""),
                "zp_trans_token": data.get("zp_trans_token", ""),
                "transactionCode": data.get("transactionCode", ""),
                "amount": amount
            }
        }

        return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})
    except Exception as exc:
        logger.error(f"[Deposit Node] Error: {exc}")
        response = {
            "type": "error",
            "message": "Có lỗi khi tạo thanh toán ZaloPay. Bạn thử lại sau giúp mình nhé."
        }
        return Command(goto=END, update={"messages": [AIMessage(content=json.dumps(response))]})
