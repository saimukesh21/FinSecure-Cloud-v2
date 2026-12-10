import pytest
from fastapi.testclient import TestClient

from app.main import app, reset_state


@pytest.fixture
def client():
    reset_state()
    with TestClient(app) as test_client:
        yield test_client
    reset_state()


def create_customer(client):
    response = client.post(
        "/customers",
        json={
            "full_name": "Alex Morgan",
            "email": "alex.morgan@example.com",
        },
    )
    assert response.status_code == 201
    return response.json()["customer_id"]


def create_account(client, customer_id, balance="1000.00"):
    response = client.post(
        "/accounts",
        json={
            "customer_id": customer_id,
            "currency": "INR",
            "opening_balance": balance,
        },
    )
    assert response.status_code == 201
    return response.json()["account_id"]


def transfer_payload(source, destination, amount="100.00"):
    return {
        "source_account_id": source,
        "destination_account_id": destination,
        "amount": amount,
        "currency": "INR",
    }


def test_health_endpoints(client):
    assert client.get("/health").json()["status"] == "healthy"
    assert client.get("/health/ready").json()["status"] == "ready"


def test_create_and_get_customer(client):
    customer_id = create_customer(client)

    response = client.get(f"/customers/{customer_id}")

    assert response.status_code == 200
    assert response.json()["email"] == "alex.morgan@example.com"


def test_reject_invalid_customer_email(client):
    response = client.post(
        "/customers",
        json={"full_name": "Alex Morgan", "email": "not-an-email"},
    )

    assert response.status_code == 422


def test_create_account_requires_existing_customer(client):
    response = client.post(
        "/accounts",
        json={
            "customer_id": "missing-customer",
            "currency": "INR",
            "opening_balance": "500.00",
        },
    )

    assert response.status_code == 404


def test_successful_transfer_updates_balances(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id, "1000.00")
    destination = create_account(client, customer_id, "200.00")

    response = client.post(
        "/transfers",
        json=transfer_payload(source, destination, "125.00"),
        headers={"Idempotency-Key": "transfer-test-001"},
    )

    assert response.status_code == 201
    assert response.json()["status"] == "COMPLETED"

    source_balance = client.get(f"/accounts/{source}").json()["balance"]
    destination_balance = client.get(f"/accounts/{destination}").json()["balance"]

    assert source_balance == "875.00"
    assert destination_balance == "325.00"


def test_duplicate_idempotency_key_does_not_transfer_twice(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id, "1000.00")
    destination = create_account(client, customer_id, "200.00")

    payload = transfer_payload(source, destination, "125.00")
    headers = {"Idempotency-Key": "transfer-test-002"}

    first = client.post("/transfers", json=payload, headers=headers)
    second = client.post("/transfers", json=payload, headers=headers)

    assert first.status_code == 201
    assert second.status_code == 201
    assert first.json()["transfer_id"] == second.json()["transfer_id"]

    assert client.get(f"/accounts/{source}").json()["balance"] == "875.00"
    assert client.get(f"/accounts/{destination}").json()["balance"] == "325.00"


def test_reject_idempotency_key_reused_with_different_payload(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id, "1000.00")
    destination = create_account(client, customer_id, "200.00")

    headers = {"Idempotency-Key": "transfer-test-003"}

    first = client.post(
        "/transfers",
        json=transfer_payload(source, destination, "100.00"),
        headers=headers,
    )
    second = client.post(
        "/transfers",
        json=transfer_payload(source, destination, "150.00"),
        headers=headers,
    )

    assert first.status_code == 201
    assert second.status_code == 409


def test_reject_transfer_with_insufficient_balance(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id, "50.00")
    destination = create_account(client, customer_id, "100.00")

    response = client.post(
        "/transfers",
        json=transfer_payload(source, destination, "75.00"),
        headers={"Idempotency-Key": "transfer-test-004"},
    )

    assert response.status_code == 422
    assert response.json()["detail"] == "Insufficient account balance"


def test_reject_transfer_between_same_account(client):
    customer_id = create_customer(client)
    account = create_account(client, customer_id)

    response = client.post(
        "/transfers",
        json=transfer_payload(account, account, "10.00"),
        headers={"Idempotency-Key": "transfer-test-005"},
    )

    assert response.status_code == 400


def test_reject_transfer_currency_mismatch(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id, "1000.00")
    destination = create_account(client, customer_id, "1000.00")

    response = client.post(
        "/transfers",
        json={
            "source_account_id": source,
            "destination_account_id": destination,
            "amount": "10.00",
            "currency": "USD",
        },
        headers={"Idempotency-Key": "transfer-test-006"},
    )

    assert response.status_code == 400


def test_reject_transfer_without_idempotency_key(client):
    customer_id = create_customer(client)
    source = create_account(client, customer_id)
    destination = create_account(client, customer_id)

    response = client.post(
        "/transfers",
        json=transfer_payload(source, destination),
    )

    assert response.status_code == 422


def test_openapi_documentation_is_available(client):
    response = client.get("/openapi.json")

    assert response.status_code == 200
    assert "/customers" in response.json()["paths"]
    assert "/accounts" in response.json()["paths"]
    assert "/transfers" in response.json()["paths"]