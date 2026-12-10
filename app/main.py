import hashlib
import json
import logging
import re
import threading
import time
from datetime import UTC, datetime
from decimal import Decimal
from typing import Annotated
from uuid import uuid4

from fastapi import FastAPI, Header, HTTPException, Request, status
from pydantic import BaseModel, ConfigDict, Field, field_validator

# ---------------------------------------------------------------------------
# Structured JSON logging
# ---------------------------------------------------------------------------

class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        return json.dumps(
            {
                "timestamp": datetime.now(UTC).isoformat(),
                "level": record.levelname,
                "logger": record.name,
                "message": record.getMessage(),
            }
        )


logger = logging.getLogger("finsecure.api")
logger.setLevel(logging.INFO)
logger.handlers.clear()

_handler = logging.StreamHandler()
_handler.setFormatter(JsonFormatter())
logger.addHandler(_handler)
# Allow records to reach the OpenTelemetry handler installed on the root logger.
logger.propagate = True


# ---------------------------------------------------------------------------
# In-memory development data store
# ---------------------------------------------------------------------------

customers: dict[str, dict] = {}
accounts: dict[str, dict] = {}
transfers: dict[str, dict] = {}

# Idempotency key -> (request fingerprint, transfer response)
idempotency_records: dict[str, tuple[str, dict]] = {}

store_lock = threading.RLock()


def reset_state() -> None:
    """Reset in-memory data. Used by automated tests."""
    with store_lock:
        customers.clear()
        accounts.clear()
        transfers.clear()
        idempotency_records.clear()


# ---------------------------------------------------------------------------
# Request and response models
# ---------------------------------------------------------------------------

class CustomerCreate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    full_name: str = Field(min_length=2, max_length=100)
    email: str = Field(min_length=6, max_length=254)

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str) -> str:
        if not re.fullmatch(r"[^@\\s]+@[^@\\s]+\\.[^@\\s]+", value):
            raise ValueError("A valid email address is required")
        return value.lower()


class CustomerResponse(BaseModel):
    customer_id: str
    full_name: str
    email: str
    created_at: datetime


class AccountCreate(BaseModel):
    customer_id: str
    currency: str = Field(default="INR", pattern=r"^[A-Z]{3}$")
    opening_balance: Decimal = Field(
        default=Decimal("0.00"),
        ge=0,
        max_digits=12,
        decimal_places=2,
    )


class AccountResponse(BaseModel):
    account_id: str
    customer_id: str
    currency: str
    balance: Decimal
    created_at: datetime


class TransferCreate(BaseModel):
    source_account_id: str
    destination_account_id: str
    amount: Decimal = Field(
        gt=0,
        max_digits=12,
        decimal_places=2,
    )
    currency: str = Field(default="INR", pattern=r"^[A-Z]{3}$")


class TransferResponse(BaseModel):
    transfer_id: str
    source_account_id: str
    destination_account_id: str
    amount: Decimal
    currency: str
    status: str
    created_at: datetime


# ---------------------------------------------------------------------------
# FastAPI application
# ---------------------------------------------------------------------------

app = FastAPI(
    title="FinSecure Banking API",
    description=(
        "Day 5 development API for customers, accounts and transfers. "
        "Uses in-memory storage for local development and testing."
    ),
    version="1.0.0",
)


@app.middleware("http")
async def request_logging(request: Request, call_next):
    started = time.perf_counter()
    response = await call_next(request)
    duration_ms = round((time.perf_counter() - started) * 1000, 2)

    logger.info(
        json.dumps(
            {
                "event": "http_request",
                "method": request.method,
                "path": request.url.path,
                "status_code": response.status_code,
                "duration_ms": duration_ms,
            }
        )
    )
    return response


# ---------------------------------------------------------------------------
# Health endpoints
# ---------------------------------------------------------------------------

@app.get("/health", tags=["Health"])
def health():
    return {"status": "healthy", "service": "finsecure-banking-api"}


@app.get("/health/ready", tags=["Health"])
def readiness():
    return {
        "status": "ready",
        "storage": "in-memory",
        "service": "finsecure-banking-api",
    }


# ---------------------------------------------------------------------------
# Customer endpoints
# ---------------------------------------------------------------------------

@app.post(
    "/customers",
    response_model=CustomerResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["Customers"],
)
def create_customer(payload: CustomerCreate):
    with store_lock:
        customer_id = str(uuid4())
        record = {
            "customer_id": customer_id,
            "full_name": payload.full_name,
            "email": payload.email,
            "created_at": datetime.now(UTC),
        }
        customers[customer_id] = record

    logger.info(json.dumps({"event": "customer_created", "customer_id": customer_id}))
    return record


@app.get(
    "/customers/{customer_id}",
    response_model=CustomerResponse,
    tags=["Customers"],
)
def get_customer(customer_id: str):
    with store_lock:
        record = customers.get(customer_id)

    if record is None:
        raise HTTPException(status_code=404, detail="Customer not found")

    return record


# ---------------------------------------------------------------------------
# Account endpoints
# ---------------------------------------------------------------------------

@app.post(
    "/accounts",
    response_model=AccountResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["Accounts"],
)
def create_account(payload: AccountCreate):
    with store_lock:
        if payload.customer_id not in customers:
            raise HTTPException(status_code=404, detail="Customer not found")

        account_id = str(uuid4())
        record = {
            "account_id": account_id,
            "customer_id": payload.customer_id,
            "currency": payload.currency,
            "balance": payload.opening_balance,
            "created_at": datetime.now(UTC),
        }
        accounts[account_id] = record

    logger.info(json.dumps({"event": "account_created", "account_id": account_id}))
    return record


@app.get(
    "/accounts/{account_id}",
    response_model=AccountResponse,
    tags=["Accounts"],
)
def get_account(account_id: str):
    with store_lock:
        record = accounts.get(account_id)

    if record is None:
        raise HTTPException(status_code=404, detail="Account not found")

    return record


# ---------------------------------------------------------------------------
# Transfer endpoint with idempotency
# ---------------------------------------------------------------------------

@app.post(
    "/transfers",
    response_model=TransferResponse,
    status_code=status.HTTP_201_CREATED,
    tags=["Transfers"],
)
def create_transfer(
    payload: TransferCreate,
    idempotency_key: Annotated[
        str,
        Header(
            alias="Idempotency-Key",
            min_length=8,
            max_length=128,
        ),
    ],
):
    request_data = {
        "source_account_id": payload.source_account_id,
        "destination_account_id": payload.destination_account_id,
        "amount": str(payload.amount),
        "currency": payload.currency,
    }
    fingerprint = hashlib.sha256(
        json.dumps(request_data, sort_keys=True).encode("utf-8")
    ).hexdigest()

    with store_lock:
        previous = idempotency_records.get(idempotency_key)

        if previous is not None:
            previous_fingerprint, previous_response = previous

            if previous_fingerprint != fingerprint:
                raise HTTPException(
                    status_code=409,
                    detail="Idempotency key was already used with a different request",
                )

            logger.info(
                json.dumps(
                    {
                        "event": "transfer_idempotency_replay",
                        "transfer_id": previous_response["transfer_id"],
                    }
                )
            )
            return previous_response

        source = accounts.get(payload.source_account_id)
        destination = accounts.get(payload.destination_account_id)

        if source is None:
            raise HTTPException(status_code=404, detail="Source account not found")

        if destination is None:
            raise HTTPException(status_code=404, detail="Destination account not found")

        if payload.source_account_id == payload.destination_account_id:
            raise HTTPException(
                status_code=400,
                detail="Source and destination accounts must be different",
            )

        if source["currency"] != payload.currency:
            raise HTTPException(
                status_code=400,
                detail="Transfer currency does not match source account",
            )

        if destination["currency"] != payload.currency:
            raise HTTPException(
                status_code=400,
                detail="Transfer currency does not match destination account",
            )

        if source["balance"] < payload.amount:
            raise HTTPException(
                status_code=422,
                detail="Insufficient account balance",
            )

        # Both balance changes and idempotency record are protected by the lock.
        source["balance"] -= payload.amount
        destination["balance"] += payload.amount

        transfer_id = str(uuid4())
        response = {
            "transfer_id": transfer_id,
            "source_account_id": payload.source_account_id,
            "destination_account_id": payload.destination_account_id,
            "amount": payload.amount,
            "currency": payload.currency,
            "status": "COMPLETED",
            "created_at": datetime.now(UTC),
        }

        transfers[transfer_id] = response
        idempotency_records[idempotency_key] = (fingerprint, response)

    logger.info(
        json.dumps(
            {
                "event": "transfer_completed",
                "transfer_id": transfer_id,
                "amount": str(payload.amount),
                "currency": payload.currency,
            }
        )
    )
    return response


@app.get(
    "/transfers/{transfer_id}",
    response_model=TransferResponse,
    tags=["Transfers"],
)
def get_transfer(transfer_id: str):
    with store_lock:
        record = transfers.get(transfer_id)

    if record is None:
        raise HTTPException(status_code=404, detail="Transfer not found")

    return record
